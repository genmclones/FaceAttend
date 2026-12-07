package service

import (
	"context"
	"errors"
	"fmt"
	"math"
	"net/http"
	"strconv"
	"strings"
	"sync"
	"time"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/model"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/faceutil"
	"face-attendance-backend/pkg/jwt"
	"face-attendance-backend/pkg/password"
	"face-attendance-backend/pkg/response"

	"gorm.io/gorm"
)

type faceLoginAttempt struct {
	failures    int
	lockedUntil time.Time
}

type faceLoginGuard struct {
	mu       sync.Mutex
	attempts map[string]*faceLoginAttempt
}

func newFaceLoginGuard() *faceLoginGuard {
	return &faceLoginGuard{attempts: make(map[string]*faceLoginAttempt)}
}

func (g *faceLoginGuard) checkLocked(ip string) (bool, int) {
	g.mu.Lock()
	defer g.mu.Unlock()
	rec, ok := g.attempts[ip]
	if !ok {
		return false, 0
	}
	now := time.Now()
	if rec.lockedUntil.After(now) {
		rem := int(math.Ceil(rec.lockedUntil.Sub(now).Seconds()))
		if rem < 1 {
			rem = 1
		}
		return true, rem
	}
	if !rec.lockedUntil.IsZero() && !rec.lockedUntil.After(now) {
		delete(g.attempts, ip)
	}
	return false, 0
}

func (g *faceLoginGuard) recordFailure(ip string) (lockedNow bool) {
	g.mu.Lock()
	defer g.mu.Unlock()
	rec, ok := g.attempts[ip]
	if !ok {
		rec = &faceLoginAttempt{}
		g.attempts[ip] = rec
	}
	rec.failures++
	if rec.failures >= 5 {
		rec.lockedUntil = time.Now().Add(60 * time.Second)
		rec.failures = 0
		return true
	}
	return false
}

func (g *faceLoginGuard) reset(ip string) {
	g.mu.Lock()
	defer g.mu.Unlock()
	delete(g.attempts, ip)
}

type AuthService struct {
	userRepo       *repository.UserRepository
	faceRepo       *repository.FaceRepository
	tokenRepo      *repository.TokenRepository
	logRepo        *repository.ActivityLogRepository
	settingService *SettingService
	jwtManager     *jwt.Manager
	faceClient     FaceClient
	cipher         *faceutil.Cipher
	faceGuard      *faceLoginGuard
}

func NewAuthService(
	userRepo *repository.UserRepository,
	faceRepo *repository.FaceRepository,
	tokenRepo *repository.TokenRepository,
	logRepo *repository.ActivityLogRepository,
	settingService *SettingService,
	jwtManager *jwt.Manager,
	faceClient FaceClient,
	cipher *faceutil.Cipher,
) *AuthService {
	return &AuthService{
		userRepo:       userRepo,
		faceRepo:       faceRepo,
		tokenRepo:      tokenRepo,
		logRepo:        logRepo,
		settingService: settingService,
		jwtManager:     jwtManager,
		faceClient:     faceClient,
		cipher:         cipher,
		faceGuard:      newFaceLoginGuard(),
	}
}

func (s *AuthService) Login(ctx context.Context, req dto.LoginRequest, ip, ua string) (*dto.AuthResponse, error) {
	identifier := strings.TrimSpace(req.Username)
	user, err := s.userRepo.FindByUsernameOrEmail(ctx, identifier)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			_ = s.logRepo.Create(ctx, &model.ActivityLog{
				Action:    "auth.login",
				Details:   "Failed login attempt for unknown identifier: " + identifier,
				IPAddress: ip,
				UserAgent: ua,
				Status:    "failure",
			})
			return nil, response.NewAppError(http.StatusUnauthorized, "INVALID_CREDENTIALS", "Username atau password salah")
		}
		return nil, err
	}

	if !user.IsActive {
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			UserID:    &user.ID,
			Action:    "auth.login",
			Details:   "Blocked login attempt for inactive account",
			IPAddress: ip,
			UserAgent: ua,
			Status:    "warning",
		})
		return nil, response.NewAppError(http.StatusForbidden, "ACCOUNT_INACTIVE", "Akun Anda sedang dinonaktifkan. Hubungi administrator.")
	}

	ok, needsRehash := password.Verify(req.Password, user.PasswordHash)
	if !ok {
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			UserID:    &user.ID,
			Action:    "auth.login",
			Details:   "Invalid password",
			IPAddress: ip,
			UserAgent: ua,
			Status:    "failure",
		})
		return nil, response.NewAppError(http.StatusUnauthorized, "INVALID_CREDENTIALS", "Username atau password salah")
	}

	// Transparently upgrade legacy Werkzeug scrypt hashes to bcrypt upon successful login
	if needsRehash {
		if newHash, err := password.Hash(req.Password); err == nil {
			_ = s.userRepo.UpdatePasswordHash(ctx, user.ID, newHash)
		}
	}

	now := time.Now()
	_ = s.userRepo.UpdateLastLogin(ctx, user.ID, now)
	user.LastLoginAt = &now

	tokenStr, claims, err := s.jwtManager.Generate(user.ID, user.Username, user.Role.Name)
	if err != nil {
		return nil, err
	}

	faceCount, _ := s.faceRepo.CountByUserID(ctx, user.ID)

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &user.ID,
		Action:     "auth.login",
		EntityType: "user",
		Details:    "User logged in successfully",
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	return &dto.AuthResponse{
		Token:     tokenStr,
		ExpiresAt: claims.ExpiresAt.Time,
		User:      mapUserToDTO(*user, faceCount, 0),
	}, nil
}

// FaceDetect performs unauthenticated real-time face presence & quality checking for the login camera UI.
// Returns no user identities or biometric vectors.
func (s *AuthService) FaceDetect(ctx context.Context, imageBase64 string) (*dto.DetectFaceResponse, error) {
	if s.faceClient == nil {
		return nil, response.NewAppError(http.StatusServiceUnavailable, "FACE_SERVICE_UNAVAILABLE", "Layanan pengenalan wajah tidak tersedia")
	}
	settings, _ := s.settingService.Get(ctx)
	res, err := s.faceClient.Detect(ctx, imageBase64, settings.ImageQualityThreshold)
	if err != nil {
		return nil, response.NewAppError(http.StatusServiceUnavailable, "FACE_SERVICE_UNAVAILABLE", "Layanan pengenalan wajah sedang tidak tersedia: "+err.Error())
	}
	return res, nil
}

// FaceLogin authenticates an existing user solely via biometric face embedding matching + liveness checks.
// It never auto-registers unknown faces or leaks passwords.
func (s *AuthService) FaceLogin(ctx context.Context, req dto.FaceLoginRequest, ip, ua string) (*dto.FaceLoginResponse, error) {
	start := time.Now()
	if s.faceClient == nil || s.cipher == nil {
		return nil, response.NewAppError(http.StatusServiceUnavailable, "FACE_SERVICE_UNAVAILABLE", "Layanan pengenalan wajah tidak terkonfigurasi")
	}

	if locked, remSec := s.faceGuard.checkLocked(ip); locked {
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			Action:    "auth.face_login_locked",
			Details:   fmt.Sprintf("Blocked face login attempt during cooldown (%ds left)", remSec),
			IPAddress: ip,
			UserAgent: ua,
			Status:    "warning",
		})
		return nil, response.NewAppError(http.StatusTooManyRequests, "FACE_LOGIN_LOCKED",
			fmt.Sprintf("Terlalu banyak percobaan login wajah gagal. Coba lagi dalam %d detik atau gunakan login password.", remSec),
			map[string]any{"retry_after_seconds": remSec},
		)
	}

	settings, _ := s.settingService.Get(ctx)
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
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			Action:    "auth.face_login",
			Details:   "Face extraction rejected: " + extractRes.Message,
			IPAddress: ip,
			UserAgent: ua,
			Status:    "failure",
		})
		return nil, response.NewAppError(http.StatusUnprocessableEntity, code, extractRes.Message, map[string]any{
			"quality":  extractRes.Quality,
			"liveness": extractRes.Liveness,
		})
	}

	if settings.LivenessEnabled && extractRes.Liveness != nil && !extractRes.Liveness.Passed {
		s.faceGuard.recordFailure(ip)
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			Action:    "auth.face_login_spoof",
			Details:   fmt.Sprintf("Face login rejected by liveness anti-spoofing (score=%.2f)", extractRes.Liveness.Score),
			IPAddress: ip,
			UserAgent: ua,
			Status:    "warning",
		})
		return nil, response.NewAppError(http.StatusUnprocessableEntity, "LIVENESS_FAILED",
			fmt.Sprintf("Verifikasi keaslian (anti-spoofing) gagal (skor %.0f%% < %.0f%%). Pastikan wajah asli menghadap langsung ke kamera.", extractRes.Liveness.Score*100, settings.LivenessThreshold*100),
			extractRes.Liveness,
		)
	}

	encodings, err := s.faceRepo.ListAllActive(ctx)
	if err != nil {
		return nil, err
	}
	if len(encodings) == 0 {
		return nil, response.NewAppError(http.StatusUnauthorized, "NO_REGISTERED_FACES", "Belum ada data wajah terdaftar di sistem. Silakan login dengan password terlebih dahulu.")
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
		lockedNow := s.faceGuard.recordFailure(ip)
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			Action:    "auth.face_login",
			Details:   fmt.Sprintf("Unrecognized face login attempt (best_dist=%.4f, tol=%.2f, locked=%v)", bestDist, settings.RecognitionTolerance, lockedNow),
			IPAddress: ip,
			UserAgent: ua,
			Status:    "failure",
		})
		if lockedNow {
			return nil, response.NewAppError(http.StatusTooManyRequests, "FACE_LOGIN_LOCKED",
				"Terlalu banyak percobaan login wajah gagal. Coba lagi dalam 60 detik atau gunakan login password.",
				map[string]any{"retry_after_seconds": 60},
			)
		}
		return nil, response.NewAppError(http.StatusUnauthorized, "FACE_NOT_RECOGNIZED",
			"Wajah tidak ditemukan atau tidak cocok dengan akun terdaftar. Silakan coba kembali atau gunakan login biasa.",
			map[string]any{
				"best_distance": math.Round(bestDist*10000) / 10000,
				"tolerance":     settings.RecognitionTolerance,
			},
		)
	}

	if !bestUser.IsActive {
		_ = s.logRepo.Create(ctx, &model.ActivityLog{
			UserID:    &bestUser.ID,
			Action:    "auth.face_login",
			Details:   "Blocked face login for inactive account",
			IPAddress: ip,
			UserAgent: ua,
			Status:    "warning",
		})
		return nil, response.NewAppError(http.StatusForbidden, "ACCOUNT_INACTIVE", "Akun Anda sedang dinonaktifkan. Hubungi administrator.")
	}

	s.faceGuard.reset(ip)

	now := time.Now()
	_ = s.userRepo.UpdateLastLogin(ctx, bestUser.ID, now)
	bestUser.LastLoginAt = &now

	tokenStr, claims, err := s.jwtManager.Generate(bestUser.ID, bestUser.Username, bestUser.Role.Name)
	if err != nil {
		return nil, err
	}

	faceCount, _ := s.faceRepo.CountByUserID(ctx, bestUser.ID)
	conf := faceutil.ConfidenceFromDistance(bestDist, settings.RecognitionTolerance)
	roundedDist := math.Round(bestDist*10000) / 10000

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &bestUser.ID,
		Action:     "auth.face_login",
		EntityType: "user",
		EntityID:   strconv.FormatUint(bestUser.ID, 10),
		Details:    fmt.Sprintf("Face login succeeded for %s (dist=%.4f, conf=%.1f%%)", bestUser.Username, roundedDist, conf),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	return &dto.FaceLoginResponse{
		Token:            tokenStr,
		ExpiresAt:        claims.ExpiresAt.Time,
		User:             mapUserToDTO(*bestUser, faceCount, 0),
		MatchDistance:    roundedDist,
		Tolerance:        settings.RecognitionTolerance,
		Confidence:       conf,
		Liveness:         extractRes.Liveness,
		ProcessingTimeMs: time.Since(start).Milliseconds(),
	}, nil
}

func (s *AuthService) Register(ctx context.Context, req dto.RegisterRequest, ip, ua string) (*dto.UserResponse, error) {
	settings, err := s.settingService.Get(ctx)
	if err == nil && !settings.AllowSelfRegistration {
		return nil, response.NewAppError(http.StatusForbidden, "REGISTRATION_DISABLED", "Registrasi mandiri saat ini dinonaktifkan oleh administrator")
	}

	username := strings.TrimSpace(req.Username)
	nim := strings.TrimSpace(req.NIM)
	email := strings.TrimSpace(req.Email)
	fullName := strings.TrimSpace(req.FullName)

	exists, err := s.userRepo.ExistsByUsername(ctx, username, 0)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, response.NewAppError(http.StatusConflict, "USERNAME_TAKEN", "Username sudah digunakan")
	}

	exists, err = s.userRepo.ExistsByNIM(ctx, nim, 0)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, response.NewAppError(http.StatusConflict, "NIM_TAKEN", "NIM sudah terdaftar")
	}

	studentRole, err := s.userRepo.FindRoleByName(ctx, "student")
	if err != nil {
		return nil, err
	}

	hash, err := password.Hash(req.Password)
	if err != nil {
		return nil, response.NewAppError(http.StatusBadRequest, "INVALID_PASSWORD", err.Error())
	}

	user := &model.User{
		RoleID:            studentRole.ID,
		Username:          username,
		NIM:               nim,
		FullName:          fullName,
		Email:             email,
		Department:        strings.TrimSpace(req.Department),
		Phone:             strings.TrimSpace(req.Phone),
		PasswordHash:      hash,
		IsActive:          true,
		HasRegisteredFace: false,
	}

	if err := s.userRepo.Create(ctx, user); err != nil {
		return nil, err
	}
	user.Role = *studentRole

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &user.ID,
		Action:     "auth.register",
		EntityType: "user",
		Details:    "New student registered: " + user.Username,
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	res := mapUserToDTO(*user, 0, 0)
	return &res, nil
}

func (s *AuthService) Logout(ctx context.Context, claims *jwt.Claims, ip, ua string) error {
	if claims == nil || claims.ID == "" {
		return nil
	}
	_ = s.tokenRepo.CleanupExpired(ctx)
	if err := s.tokenRepo.Revoke(ctx, &model.RevokedToken{
		JTI:       claims.ID,
		UserID:    claims.UserID,
		ExpiresAt: claims.ExpiresAt.Time,
	}); err != nil {
		return err
	}
	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:    &claims.UserID,
		Action:    "auth.logout",
		Details:   "User logged out and JWT revoked",
		IPAddress: ip,
		UserAgent: ua,
		Status:    "success",
	})
	return nil
}

func (s *AuthService) Me(ctx context.Context, userID uint64) (*dto.UserResponse, error) {
	user, err := s.userRepo.FindByID(ctx, userID)
	if err != nil {
		return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
	}
	faceCount, _ := s.faceRepo.CountByUserID(ctx, userID)
	res := mapUserToDTO(*user, faceCount, 0)
	return &res, nil
}

func (s *AuthService) UpdateProfile(ctx context.Context, userID uint64, req dto.UpdateProfileRequest, ip, ua string) (*dto.UserResponse, error) {
	user, err := s.userRepo.FindByID(ctx, userID)
	if err != nil {
		return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
	}
	user.FullName = strings.TrimSpace(req.FullName)
	user.Email = strings.TrimSpace(req.Email)
	user.Department = strings.TrimSpace(req.Department)
	user.Phone = strings.TrimSpace(req.Phone)

	if err := s.userRepo.Update(ctx, user); err != nil {
		return nil, err
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &user.ID,
		Action:     "profile.update",
		EntityType: "user",
		Details:    "Updated own profile",
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	faceCount, _ := s.faceRepo.CountByUserID(ctx, userID)
	res := mapUserToDTO(*user, faceCount, 0)
	return &res, nil
}

func (s *AuthService) ChangePassword(ctx context.Context, userID uint64, req dto.ChangePasswordRequest, ip, ua string) error {
	user, err := s.userRepo.FindByID(ctx, userID)
	if err != nil {
		return response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
	}

	ok, _ := password.Verify(req.CurrentPassword, user.PasswordHash)
	if !ok {
		return response.NewAppError(http.StatusBadRequest, "WRONG_PASSWORD", "Password saat ini tidak sesuai")
	}

	hash, err := password.Hash(req.NewPassword)
	if err != nil {
		return response.NewAppError(http.StatusBadRequest, "INVALID_PASSWORD", err.Error())
	}

	if err := s.userRepo.UpdatePasswordHash(ctx, user.ID, hash); err != nil {
		return err
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &user.ID,
		Action:     "profile.password_change",
		EntityType: "user",
		Details:    "User changed password",
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})
	return nil
}

func mapUserToDTO(u model.User, faceCount, attCount int64) dto.UserResponse {
	roleName := u.Role.Name
	if roleName == "" {
		roleName = "student"
	}
	return dto.UserResponse{
		ID:                u.ID,
		Username:          u.Username,
		NIM:               u.NIM,
		FullName:          u.FullName,
		Email:             u.Email,
		Role:              roleName,
		Department:        u.Department,
		Phone:             u.Phone,
		IsActive:          u.IsActive,
		HasRegisteredFace: u.HasRegisteredFace,
		FaceSampleCount:   faceCount,
		AttendanceCount:   attCount,
		LastLoginAt:       u.LastLoginAt,
		CreatedAt:         u.CreatedAt,
	}
}
