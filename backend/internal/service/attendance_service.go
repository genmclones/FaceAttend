package service

import (
	"bytes"
	"context"
	"encoding/csv"
	"errors"
	"fmt"
	"math"
	"net/http"
	"strconv"
	"strings"
	"time"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/model"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/faceutil"
	"face-attendance-backend/pkg/response"

	"github.com/xuri/excelize/v2"
	"gorm.io/gorm"
)

type AttendanceService struct {
	db             *gorm.DB
	userRepo       *repository.UserRepository
	faceRepo       *repository.FaceRepository
	attRepo        *repository.AttendanceRepository
	logRepo        *repository.ActivityLogRepository
	settingService *SettingService
	faceClient     FaceClient
	cipher         *faceutil.Cipher
}

func NewAttendanceService(
	db *gorm.DB,
	userRepo *repository.UserRepository,
	faceRepo *repository.FaceRepository,
	attRepo *repository.AttendanceRepository,
	logRepo *repository.ActivityLogRepository,
	settingService *SettingService,
	faceClient FaceClient,
	cipher *faceutil.Cipher,
) *AttendanceService {
	return &AttendanceService{
		db:             db,
		userRepo:       userRepo,
		faceRepo:       faceRepo,
		attRepo:        attRepo,
		logRepo:        logRepo,
		settingService: settingService,
		faceClient:     faceClient,
		cipher:         cipher,
	}
}

type faceMatchResult struct {
	user       model.User
	distance   float64
	confidence float64
	extract    *FaceExtractResponse
}

// identifyFace extracts a 128-d embedding via the internal Face Inference Service
// and runs Euclidean Distance matching natively in Go against encrypted MySQL encodings.
// It NEVER trusts any identity claim from the frontend.
func (s *AttendanceService) identifyFace(ctx context.Context, req dto.CheckInRequest, settings dto.SystemSettingsDTO) (*faceMatchResult, error) {
	extractRes, err := s.faceClient.Extract(ctx, FaceExtractRequest{
		Image:            req.Image,
		LivenessFrames:   req.LivenessFrames,
		QualityThreshold: math.Max(0.40, settings.ImageQualityThreshold-0.10),
		CheckLiveness:    settings.LivenessEnabled,
		LivenessThresh:   settings.LivenessThreshold,
	})
	if err != nil {
		return nil, response.NewAppError(http.StatusServiceUnavailable, "FACE_SERVICE_UNAVAILABLE", "Layanan pengenalan wajah tidak dapat dijangkau: "+err.Error())
	}

	if !extractRes.Success {
		code := extractRes.ErrorCode
		if code == "" {
			code = "FACE_EXTRACTION_FAILED"
		}
		return nil, response.NewAppError(http.StatusUnprocessableEntity, code, extractRes.Message, map[string]any{
			"quality":  extractRes.Quality,
			"liveness": extractRes.Liveness,
		})
	}

	if settings.LivenessEnabled && extractRes.Liveness != nil && !extractRes.Liveness.Passed {
		return nil, response.NewAppError(http.StatusUnprocessableEntity, "LIVENESS_FAILED",
			fmt.Sprintf("Verifikasi keaslian (anti-spoofing) gagal (skor %.0f%% < %.0f%%). Pastikan wajah asli menghadap langsung ke kamera dengan pencahayaan baik.", extractRes.Liveness.Score*100, settings.LivenessThreshold*100),
			extractRes.Liveness,
		)
	}

	encodings, err := s.faceRepo.ListAllActive(ctx)
	if err != nil {
		return nil, err
	}
	if len(encodings) == 0 {
		return nil, response.NewAppError(http.StatusUnprocessableEntity, "NO_REGISTERED_FACES", "Belum ada wajah terdaftar di dalam sistem")
	}

	bestDist := math.Inf(1)
	var bestUser *model.User

	for _, enc := range encodings {
		knownVec, decErr := s.cipher.DecryptEmbedding(enc.EmbeddingCipher)
		if decErr != nil {
			continue
		}
		dist, dErr := faceutil.EuclideanDistance(extractRes.Embedding, knownVec)
		if dErr != nil {
			continue
		}
		if dist < bestDist {
			bestDist = dist
			u := enc.User
			bestUser = &u
		}
	}

	if bestUser == nil || bestDist > settings.RecognitionTolerance {
		conf := faceutil.ConfidenceFromDistance(bestDist, settings.RecognitionTolerance)
		return nil, response.NewAppError(http.StatusUnauthorized, "FACE_NOT_RECOGNIZED",
			fmt.Sprintf("Wajah tidak dikenali (distance=%.4f melebihi threshold %.2f)", bestDist, settings.RecognitionTolerance),
			map[string]any{
				"best_distance": math.Round(bestDist*10000) / 10000,
				"tolerance":     settings.RecognitionTolerance,
				"confidence":    conf,
				"liveness":      extractRes.Liveness,
			},
		)
	}

	return &faceMatchResult{
		user:       *bestUser,
		distance:   math.Round(bestDist*10000) / 10000,
		confidence: faceutil.ConfidenceFromDistance(bestDist, settings.RecognitionTolerance),
		extract:    extractRes,
	}, nil
}

// ComputeAttendanceStatus classifies check-in time against configured work_start_time + late_grace_minutes.
func ComputeAttendanceStatus(checkIn time.Time, workStartHHMM string, graceMinutes int) string {
	parsed, err := time.Parse("15:04", workStartHHMM)
	if err != nil {
		return "present"
	}
	deadline := time.Date(
		checkIn.Year(), checkIn.Month(), checkIn.Day(),
		parsed.Hour(), parsed.Minute(), 0, 0, checkIn.Location(),
	).Add(time.Duration(graceMinutes) * time.Minute)

	if checkIn.After(deadline) {
		return "late"
	}
	return "present"
}

func (s *AttendanceService) CheckIn(ctx context.Context, actorID uint64, actorRole string, req dto.CheckInRequest, ip, ua string) (*dto.CheckInResponse, error) {
	start := time.Now()
	settings, _ := s.settingService.Get(ctx)

	mode := req.Mode
	if mode == "" {
		if actorRole == "admin" && settings.AllowKioskMode {
			mode = "kiosk"
		} else {
			mode = "self"
		}
	}
	if mode == "kiosk" && (actorRole != "admin" || !settings.AllowKioskMode) {
		return nil, response.NewAppError(http.StatusForbidden, "KIOSK_FORBIDDEN", "Mode Kiosk hanya tersedia untuk administrator saat diaktifkan")
	}

	match, err := s.identifyFace(ctx, req, settings)
	if err != nil {
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			UserID:    &actorID,
			Action:    "attendance.check_in",
			Details:   "Face verification failed: " + err.Error(),
			IPAddress: ip,
			UserAgent: ua,
			Status:    "failure",
		})
		return nil, err
	}

	// Security guarantee: in self mode (all student users), matched biometric identity MUST match JWT authenticated user
	if mode == "self" && match.user.ID != actorID {
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			UserID:    &actorID,
			Action:    "attendance.identity_mismatch",
			Details:   fmt.Sprintf("Authenticated user_id=%d presented face matching user %s (id=%d, dist=%.4f)", actorID, match.user.Username, match.user.ID, match.distance),
			IPAddress: ip,
			UserAgent: ua,
			Status:    "warning",
		})
		return nil, response.NewAppError(http.StatusForbidden, "IDENTITY_MISMATCH",
			"Wajah yang terdeteksi tidak cocok dengan akun yang sedang login. Absensi ditolak demi keamanan.",
			map[string]any{
				"match_distance": match.distance,
				"confidence":     match.confidence,
			},
		)
	}

	now := time.Now()
	todayStr := now.Format("2006-01-02")

	// Check duplicate daily attendance first
	if existing, err := s.attRepo.FindByUserAndDate(ctx, match.user.ID, todayStr); err == nil && existing != nil {
		return nil, response.NewAppError(http.StatusConflict, "DUPLICATE_ATTENDANCE",
			fmt.Sprintf("%s sudah melakukan absensi hari ini pada pukul %s", match.user.FullName, existing.CheckInTime.Format("15:04:05")),
			map[string]any{
				"existing_attendance": mapAttendanceToDTO(*existing),
				"recognized_user":     mapUserToDTO(match.user, 0, 0),
				"match_distance":      match.distance,
				"confidence":          match.confidence,
			},
		)
	}

	// Also enforce cooldown window across latest check-in
	if latest, err := s.attRepo.FindLatestByUser(ctx, match.user.ID); err == nil && latest != nil {
		elapsed := now.Sub(latest.CheckInTime)
		cooldown := time.Duration(settings.AttendanceCooldownMinutes) * time.Minute
		if elapsed < cooldown {
			remaining := int(math.Ceil((cooldown - elapsed).Minutes()))
			return nil, response.NewAppError(http.StatusTooManyRequests, "ATTENDANCE_COOLDOWN",
				fmt.Sprintf("%s masih dalam masa cooldown absensi (%d menit tersisa)", match.user.FullName, remaining),
			)
		}
	}

	status := ComputeAttendanceStatus(now, settings.WorkStartTime, settings.LateGraceMinutes)
	livenessScore := 0.0
	livenessPassed := !settings.LivenessEnabled
	if match.extract.Liveness != nil {
		livenessScore = match.extract.Liveness.Score
		livenessPassed = match.extract.Liveness.Passed
	}

	attDate, _ := time.Parse("2006-01-02", todayStr)
	record := &model.Attendance{
		UserID:             match.user.ID,
		AttendanceDate:     attDate,
		CheckInTime:        now,
		Status:             status,
		MatchDistance:      match.distance,
		Confidence:         match.confidence,
		LivenessScore:      livenessScore,
		LivenessPassed:     livenessPassed,
		VerificationMethod: "face_recognition",
		Notes:              strings.TrimSpace(req.Notes),
		IPAddress:          ip,
	}

	err = s.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := s.attRepo.WithTx(tx).Create(ctx, record); err != nil {
			if strings.Contains(strings.ToLower(err.Error()), "duplicate") || strings.Contains(err.Error(), "1062") {
				return response.NewAppError(http.StatusConflict, "DUPLICATE_ATTENDANCE", "Absensi untuk hari ini sudah tercatat")
			}
			return err
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	record.User = match.user

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &match.user.ID,
		Action:     "attendance.check_in",
		EntityType: "attendance",
		EntityID:   strconv.FormatUint(record.ID, 10),
		Details:    fmt.Sprintf("Check-in %s (%s) status=%s dist=%.4f conf=%.1f%% mode=%s", match.user.FullName, match.user.NIM, status, match.distance, match.confidence, mode),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	faceCount, _ := s.faceRepo.CountByUserID(ctx, match.user.ID)
	return &dto.CheckInResponse{
		Attendance:       mapAttendanceToDTO(*record),
		RecognizedUser:   mapUserToDTO(match.user, faceCount, 0),
		MatchDistance:    match.distance,
		Tolerance:        settings.RecognitionTolerance,
		Confidence:       match.confidence,
		Quality:          match.extract.Quality,
		Liveness:         match.extract.Liveness,
		ProcessingTimeMs: time.Since(start).Milliseconds(),
	}, nil
}

func (s *AttendanceService) CheckOut(ctx context.Context, actorID uint64, actorRole string, req dto.CheckInRequest, ip, ua string) (*dto.CheckInResponse, error) {
	start := time.Now()
	settings, _ := s.settingService.Get(ctx)

	mode := req.Mode
	if mode == "" {
		if actorRole == "admin" && settings.AllowKioskMode {
			mode = "kiosk"
		} else {
			mode = "self"
		}
	}

	match, err := s.identifyFace(ctx, req, settings)
	if err != nil {
		return nil, err
	}
	if mode == "self" && match.user.ID != actorID {
		return nil, response.NewAppError(http.StatusForbidden, "IDENTITY_MISMATCH", "Wajah tidak cocok dengan akun yang sedang login")
	}

	now := time.Now()
	todayStr := now.Format("2006-01-02")
	existing, err := s.attRepo.FindByUserAndDate(ctx, match.user.ID, todayStr)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, response.NewAppError(http.StatusBadRequest, "NO_CHECK_IN_TODAY", "Anda belum melakukan absensi masuk hari ini")
		}
		return nil, err
	}
	if existing.CheckOutTime != nil {
		return nil, response.NewAppError(http.StatusConflict, "ALREADY_CHECKED_OUT",
			fmt.Sprintf("Anda sudah melakukan absensi pulang hari ini pada pukul %s", existing.CheckOutTime.Format("15:04:05")))
	}

	existing.CheckOutTime = &now
	if err := s.attRepo.Update(ctx, existing); err != nil {
		return nil, err
	}
	existing.User = match.user

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &match.user.ID,
		Action:     "attendance.check_out",
		EntityType: "attendance",
		EntityID:   strconv.FormatUint(existing.ID, 10),
		Details:    fmt.Sprintf("Check-out %s (%s) dist=%.4f", match.user.FullName, match.user.NIM, match.distance),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	faceCount, _ := s.faceRepo.CountByUserID(ctx, match.user.ID)
	return &dto.CheckInResponse{
		Attendance:       mapAttendanceToDTO(*existing),
		RecognizedUser:   mapUserToDTO(match.user, faceCount, 0),
		MatchDistance:    match.distance,
		Tolerance:        settings.RecognitionTolerance,
		Confidence:       match.confidence,
		Quality:          match.extract.Quality,
		Liveness:         match.extract.Liveness,
		ProcessingTimeMs: time.Since(start).Milliseconds(),
	}, nil
}

func (s *AttendanceService) List(ctx context.Context, filter dto.AttendanceFilter) ([]dto.AttendanceItem, dto.PaginationMeta, error) {
	rows, total, err := s.attRepo.List(ctx, filter)
	if err != nil {
		return nil, dto.PaginationMeta{}, err
	}
	items := make([]dto.AttendanceItem, 0, len(rows))
	for _, r := range rows {
		items = append(items, mapAttendanceToDTO(r))
	}
	page := filter.Page
	if page < 1 {
		page = 1
	}
	limit := filter.Limit
	if limit < 1 {
		limit = 20
	}
	totalPages := int((total + int64(limit) - 1) / int64(limit))
	return items, dto.PaginationMeta{Page: page, Limit: limit, Total: total, TotalPages: totalPages}, nil
}

func (s *AttendanceService) AdminDashboard(ctx context.Context) (*dto.AdminDashboardResponse, error) {
	totalUsers, totalStudents, registeredFaces, err := s.userRepo.CountStats(ctx)
	if err != nil {
		return nil, err
	}

	now := time.Now()
	todayStr := now.Format("2006-01-02")
	todayTotal, todayPresent, todayLate, err := s.attRepo.TodayStats(ctx, todayStr)
	if err != nil {
		return nil, err
	}

	notCheckedIn := totalStudents - todayTotal
	if notCheckedIn < 0 {
		notCheckedIn = 0
	}
	rate := 0.0
	if totalStudents > 0 {
		rate = math.Round((float64(todayTotal)/float64(totalStudents))*10000) / 100
		if rate > 100 {
			rate = 100
		}
	}

	startDate := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location()).AddDate(0, 0, -13)
	endDate := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location())
	series, err := s.attRepo.DailySeries(ctx, startDate, endDate, nil)
	if err != nil {
		return nil, err
	}

	recentRows, err := s.attRepo.Recent(ctx, 10, nil)
	if err != nil {
		return nil, err
	}
	recentItems := make([]dto.AttendanceItem, 0, len(recentRows))
	for _, r := range recentRows {
		recentItems = append(recentItems, mapAttendanceToDTO(r))
	}

	recentLogsRaw, _ := s.logRepo.Recent(ctx, 8)
	recentLogs := make([]dto.ActivityLogItem, 0, len(recentLogsRaw))
	for _, l := range recentLogsRaw {
		uname := "system"
		if l.User != nil {
			uname = l.User.Username
		}
		recentLogs = append(recentLogs, dto.ActivityLogItem{
			ID:         l.ID,
			UserID:     l.UserID,
			Username:   uname,
			Action:     l.Action,
			EntityType: l.EntityType,
			EntityID:   l.EntityID,
			Details:    l.Details,
			IPAddress:  l.IPAddress,
			Status:     l.Status,
			CreatedAt:  l.CreatedAt,
		})
	}

	return &dto.AdminDashboardResponse{
		TotalUsers:           totalUsers,
		TotalStudents:        totalStudents,
		RegisteredFacesCount: registeredFaces,
		TodayTotal:           todayTotal,
		TodayPresent:         todayPresent,
		TodayLate:            todayLate,
		TodayNotCheckedIn:    notCheckedIn,
		AttendanceRateToday:  rate,
		DailySeries:          series,
		RecentAttendances:    recentItems,
		RecentLogs:           recentLogs,
	}, nil
}

func (s *AttendanceService) UserDashboard(ctx context.Context, userID uint64) (*dto.UserDashboardResponse, error) {
	user, err := s.userRepo.FindByID(ctx, userID)
	if err != nil {
		return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
	}
	faceCount, _ := s.faceRepo.CountByUserID(ctx, userID)

	now := time.Now()
	todayStr := now.Format("2006-01-02")
	var todayItem *dto.AttendanceItem
	if att, err := s.attRepo.FindByUserAndDate(ctx, userID, todayStr); err == nil && att != nil {
		mapped := mapAttendanceToDTO(*att)
		todayItem = &mapped
	}

	monthStart := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, now.Location())
	monthEnd := monthStart.AddDate(0, 1, -1)
	mPresent, mLate, mTotal, allTime, err := s.attRepo.MonthlyStatsByUser(ctx, userID, monthStart.Format("2006-01-02"), monthEnd.Format("2006-01-02"))
	if err != nil {
		return nil, err
	}

	workDaysElapsed := countWeekdaysBetween(monthStart, now)
	if workDaysElapsed < 1 {
		workDaysElapsed = 1
	}
	rate := math.Round((float64(mTotal)/float64(workDaysElapsed))*10000) / 100
	if rate > 100 {
		rate = 100
	}

	seriesStart := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location()).AddDate(0, 0, -13)
	seriesEnd := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location())
	series, _ := s.attRepo.DailySeries(ctx, seriesStart, seriesEnd, &userID)

	recentRaw, _ := s.attRepo.Recent(ctx, 8, &userID)
	recent := make([]dto.AttendanceItem, 0, len(recentRaw))
	for _, r := range recentRaw {
		recent = append(recent, mapAttendanceToDTO(r))
	}

	return &dto.UserDashboardResponse{
		User:               mapUserToDTO(*user, faceCount, allTime),
		TodayAttendance:    todayItem,
		MonthlyPresent:     mPresent,
		MonthlyLate:        mLate,
		MonthlyTotal:       mTotal,
		TotalAllTime:       allTime,
		MonthlyRatePercent: rate,
		RecentAttendances:  recent,
		MonthlySeries:      series,
	}, nil
}

func (s *AttendanceService) MonthlyReport(ctx context.Context, year, month int) (*dto.MonthlyReportResponse, error) {
	now := time.Now()
	if year < 2000 || year > 2100 {
		year = now.Year()
	}
	if month < 1 || month > 12 {
		month = int(now.Month())
	}

	monthStart := time.Date(year, time.Month(month), 1, 0, 0, 0, 0, now.Location())
	monthEnd := monthStart.AddDate(0, 1, -1)

	effectiveEnd := monthEnd
	if year == now.Year() && month == int(now.Month()) && now.Before(monthEnd) {
		effectiveEnd = now
	}
	workingDays := countWeekdaysBetween(monthStart, effectiveEnd)
	if workingDays < 1 {
		workingDays = 1
	}

	students, err := s.userRepo.ListActiveStudents(ctx)
	if err != nil {
		return nil, err
	}

	aggs, err := s.attRepo.MonthlyAggregation(ctx, monthStart.Format("2006-01-02"), monthEnd.Format("2006-01-02"))
	if err != nil {
		return nil, err
	}
	aggMap := make(map[uint64]repository.MonthlyUserAgg, len(aggs))
	for _, a := range aggs {
		aggMap[a.UserID] = a
	}

	var totalCheckIns, totalPresent, totalLate int64
	var rateSum float64
	recaps := make([]dto.MonthlyUserRecap, 0, len(students))

	for _, st := range students {
		a := aggMap[st.ID]
		absent := workingDays - int(a.TotalAttended)
		if absent < 0 {
			absent = 0
		}
		rate := math.Round((float64(a.TotalAttended)/float64(workingDays))*10000) / 100
		if rate > 100 {
			rate = 100
		}
		totalCheckIns += a.TotalAttended
		totalPresent += a.PresentDays
		totalLate += a.LateDays
		rateSum += rate

		recaps = append(recaps, dto.MonthlyUserRecap{
			UserID:         st.ID,
			NIM:            st.NIM,
			FullName:       st.FullName,
			Department:     st.Department,
			PresentDays:    a.PresentDays,
			LateDays:       a.LateDays,
			TotalAttended:  a.TotalAttended,
			WorkingDays:    workingDays,
			AbsentDays:     absent,
			AttendanceRate: rate,
			AvgConfidence:  math.Round(a.AvgConfidence*100) / 100,
		})
	}

	avgRate := 0.0
	if len(students) > 0 {
		avgRate = math.Round((rateSum/float64(len(students)))*100) / 100
	}

	series, _ := s.attRepo.DailySeries(ctx, monthStart, monthEnd, nil)

	return &dto.MonthlyReportResponse{
		Year:           year,
		Month:          month,
		MonthLabel:     monthStart.Format("January 2006"),
		WorkingDays:    workingDays,
		TotalStudents:  len(students),
		TotalCheckIns:  totalCheckIns,
		TotalPresent:   totalPresent,
		TotalLate:      totalLate,
		AvgRatePercent: avgRate,
		DailySeries:    series,
		Users:          recaps,
	}, nil
}

func (s *AttendanceService) ExportCSV(ctx context.Context, filter dto.AttendanceFilter) ([]byte, error) {
	rows, err := s.attRepo.ListAllFiltered(ctx, filter)
	if err != nil {
		return nil, err
	}
	var buf bytes.Buffer
	// Write UTF-8 BOM for clean Excel opening on Windows
	buf.Write([]byte{0xEF, 0xBB, 0xBF})
	w := csv.NewWriter(&buf)
	_ = w.Write([]string{"No", "NIM", "Nama Lengkap", "Departemen", "Tanggal", "Waktu Masuk", "Waktu Pulang", "Status", "Distance", "Confidence (%)", "Liveness", "Metode"})
	for idx, r := range rows {
		checkOut := "-"
		if r.CheckOutTime != nil {
			checkOut = r.CheckOutTime.Format("15:04:05")
		}
		liveness := "Tidak"
		if r.LivenessPassed {
			liveness = fmt.Sprintf("Ya (%.0f%%)", r.LivenessScore*100)
		}
		_ = w.Write([]string{
			strconv.Itoa(idx + 1),
			r.User.NIM,
			r.User.FullName,
			r.User.Department,
			r.AttendanceDate.Format("2006-01-02"),
			r.CheckInTime.Format("15:04:05"),
			checkOut,
			r.Status,
			fmt.Sprintf("%.4f", r.MatchDistance),
			fmt.Sprintf("%.2f", r.Confidence),
			liveness,
			r.VerificationMethod,
		})
	}
	w.Flush()
	return buf.Bytes(), w.Error()
}

func (s *AttendanceService) ExportExcel(ctx context.Context, filter dto.AttendanceFilter) ([]byte, error) {
	rows, err := s.attRepo.ListAllFiltered(ctx, filter)
	if err != nil {
		return nil, err
	}

	f := excelize.NewFile()
	defer f.Close()

	sheet := "Riwayat Absensi"
	f.SetSheetName("Sheet1", sheet)

	headerStyle, _ := f.NewStyle(&excelize.Style{
		Font:      &excelize.Font{Bold: true, Color: "#FFFFFF", Size: 11},
		Fill:      excelize.Fill{Type: "pattern", Color: []string{"#4F46E5"}, Pattern: 1},
		Alignment: &excelize.Alignment{Horizontal: "center", Vertical: "center"},
	})

	headers := []string{"No", "NIM", "Nama Lengkap", "Departemen", "Tanggal", "Waktu Masuk", "Waktu Pulang", "Status", "Distance", "Confidence (%)", "Liveness", "Metode"}
	for colIdx, h := range headers {
		cell, _ := excelize.CoordinatesToCellName(colIdx+1, 1)
		_ = f.SetCellValue(sheet, cell, h)
		_ = f.SetCellStyle(sheet, cell, cell, headerStyle)
	}
	_ = f.SetRowHeight(sheet, 1, 24)

	for i, r := range rows {
		rowNum := i + 2
		checkOut := "-"
		if r.CheckOutTime != nil {
			checkOut = r.CheckOutTime.Format("15:04:05")
		}
		liveness := "Tidak"
		if r.LivenessPassed {
			liveness = fmt.Sprintf("Ya (%.0f%%)", r.LivenessScore*100)
		}
		values := []any{
			i + 1,
			r.User.NIM,
			r.User.FullName,
			r.User.Department,
			r.AttendanceDate.Format("2006-01-02"),
			r.CheckInTime.Format("15:04:05"),
			checkOut,
			strings.ToUpper(r.Status),
			math.Round(r.MatchDistance*10000) / 10000,
			math.Round(r.Confidence*100) / 100,
			liveness,
			r.VerificationMethod,
		}
		for colIdx, val := range values {
			cell, _ := excelize.CoordinatesToCellName(colIdx+1, rowNum)
			_ = f.SetCellValue(sheet, cell, val)
		}
	}

	widths := map[string]float64{
		"A": 6, "B": 16, "C": 26, "D": 18, "E": 14,
		"F": 14, "G": 14, "H": 12, "I": 12, "J": 16, "K": 14, "L": 18,
	}
	for col, w := range widths {
		_ = f.SetColWidth(sheet, col, col, w)
	}

	var buf bytes.Buffer
	if err := f.Write(&buf); err != nil {
		return nil, err
	}
	return buf.Bytes(), nil
}

func mapAttendanceToDTO(a model.Attendance) dto.AttendanceItem {
	return dto.AttendanceItem{
		ID:                 a.ID,
		UserID:             a.UserID,
		Username:           a.User.Username,
		NIM:                a.User.NIM,
		FullName:           a.User.FullName,
		Department:         a.User.Department,
		AttendanceDate:     a.AttendanceDate.Format("2006-01-02"),
		CheckInTime:        a.CheckInTime,
		CheckOutTime:       a.CheckOutTime,
		Status:             a.Status,
		MatchDistance:      math.Round(a.MatchDistance*10000) / 10000,
		Confidence:         math.Round(a.Confidence*100) / 100,
		LivenessScore:      math.Round(a.LivenessScore*100) / 100,
		LivenessPassed:     a.LivenessPassed,
		VerificationMethod: a.VerificationMethod,
		Notes:              a.Notes,
	}
}

func countWeekdaysBetween(start, end time.Time) int {
	if end.Before(start) {
		return 0
	}
	s := time.Date(start.Year(), start.Month(), start.Day(), 0, 0, 0, 0, start.Location())
	e := time.Date(end.Year(), end.Month(), end.Day(), 0, 0, 0, 0, end.Location())
	count := 0
	for d := s; !d.After(e); d = d.AddDate(0, 0, 1) {
		wd := d.Weekday()
		if wd != time.Saturday && wd != time.Sunday {
			count++
		}
	}
	return count
}
