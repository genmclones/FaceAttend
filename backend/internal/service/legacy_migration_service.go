package service

import (
	"context"
	"encoding/csv"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"

	"face-attendance-backend/internal/model"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/faceutil"

	"gorm.io/gorm"
)

type LegacyUserRecord struct {
	Password          string `json:"password"`
	Role              string `json:"role"`
	NIM               string `json:"nim"`
	NamaLengkap       string `json:"nama_lengkap"`
	Email             string `json:"email"`
	CreatedAt         string `json:"created_at"`
	IsActive          bool   `json:"is_active"`
	HasRegisteredFace bool   `json:"has_registered_face"`
}

type LegacyMigrationReport struct {
	UsersImported       int      `json:"users_imported"`
	UsersSkipped        int      `json:"users_skipped"`
	EncodingsImported   int      `json:"encodings_imported"`
	EncodingsSkipped    int      `json:"encodings_skipped"`
	AttendancesImported int      `json:"attendances_imported"`
	AttendancesSkipped  int      `json:"attendances_skipped"`
	Notes               []string `json:"notes"`
}

type LegacyMigrationService struct {
	db       *gorm.DB
	userRepo *repository.UserRepository
	faceRepo *repository.FaceRepository
	attRepo  *repository.AttendanceRepository
	cipher   *faceutil.Cipher
}

func NewLegacyMigrationService(
	db *gorm.DB,
	userRepo *repository.UserRepository,
	faceRepo *repository.FaceRepository,
	attRepo *repository.AttendanceRepository,
	cipher *faceutil.Cipher,
) *LegacyMigrationService {
	return &LegacyMigrationService{
		db:       db,
		userRepo: userRepo,
		faceRepo: faceRepo,
		attRepo:  attRepo,
		cipher:   cipher,
	}
}

func (s *LegacyMigrationService) MigrateAll(ctx context.Context, usersFile, encodingsDir, attendanceCSV string) (*LegacyMigrationReport, error) {
	report := &LegacyMigrationReport{}

	// 1. Migrate users.json
	if usersFile != "" {
		if err := s.migrateUsers(ctx, usersFile, report); err != nil {
			return report, fmt.Errorf("migrate users: %w", err)
		}
	}

	// 2. Migrate encodings/*.pkl
	if encodingsDir != "" {
		if err := s.migrateEncodings(ctx, encodingsDir, report); err != nil {
			return report, fmt.Errorf("migrate encodings: %w", err)
		}
	}

	// 3. Migrate attendance/attendance.csv (if present)
	if attendanceCSV != "" {
		if err := s.migrateAttendances(ctx, attendanceCSV, report); err != nil {
			return report, fmt.Errorf("migrate attendances: %w", err)
		}
	}

	return report, nil
}

func (s *LegacyMigrationService) migrateUsers(ctx context.Context, usersFile string, report *LegacyMigrationReport) error {
	raw, err := os.ReadFile(usersFile)
	if err != nil {
		if os.IsNotExist(err) {
			report.Notes = append(report.Notes, "Legacy users file not found: "+usersFile)
			return nil
		}
		return err
	}

	var legacyMap map[string]LegacyUserRecord
	if err := json.Unmarshal(raw, &legacyMap); err != nil {
		return err
	}

	adminRole, err := s.userRepo.FindRoleByName(ctx, "admin")
	if err != nil {
		return err
	}
	studentRole, err := s.userRepo.FindRoleByName(ctx, "student")
	if err != nil {
		return err
	}

	for username, rec := range legacyMap {
		username = strings.TrimSpace(username)
		nim := strings.TrimSpace(rec.NIM)
		if username == "" || nim == "" {
			report.UsersSkipped++
			continue
		}

		if _, err := s.userRepo.FindByUsername(ctx, username); err == nil {
			report.UsersSkipped++
			continue
		}
		if _, err := s.userRepo.FindByNIM(ctx, nim); err == nil {
			report.UsersSkipped++
			continue
		}

		roleID := studentRole.ID
		if strings.EqualFold(rec.Role, "admin") {
			roleID = adminRole.ID
		}

		createdAt := time.Now()
		for _, layout := range []string{time.RFC3339, "2006-01-02T15:04:05.999999", "2006-01-02T15:04:05"} {
			if parsed, err := time.ParseInLocation(layout, rec.CreatedAt, time.Local); err == nil {
				createdAt = parsed
				break
			}
		}

		user := &model.User{
			RoleID:            roleID,
			Username:          username,
			NIM:               nim,
			FullName:          strings.TrimSpace(rec.NamaLengkap),
			Email:             strings.TrimSpace(rec.Email),
			PasswordHash:      rec.Password, // Preserve Werkzeug scrypt hash (auto-upgrades to bcrypt on login!)
			IsActive:          rec.IsActive,
			HasRegisteredFace: rec.HasRegisteredFace,
			CreatedAt:         createdAt,
		}

		if err := s.userRepo.Create(ctx, user); err != nil {
			return fmt.Errorf("create legacy user %s: %w", username, err)
		}
		report.UsersImported++
		report.Notes = append(report.Notes, fmt.Sprintf("Imported user %s (NIM %s, role %s)", username, nim, rec.Role))
	}
	return nil
}

func (s *LegacyMigrationService) migrateEncodings(ctx context.Context, encodingsDir string, report *LegacyMigrationReport) error {
	entries, err := os.ReadDir(encodingsDir)
	if err != nil {
		if os.IsNotExist(err) {
			report.Notes = append(report.Notes, "Legacy encodings dir not found: "+encodingsDir)
			return nil
		}
		return err
	}

	for _, entry := range entries {
		if entry.IsDir() || !strings.HasSuffix(strings.ToLower(entry.Name()), ".pkl") {
			continue
		}

		nim := strings.TrimSuffix(entry.Name(), filepath.Ext(entry.Name()))
		user, err := s.userRepo.FindByNIM(ctx, nim)
		if err != nil {
			if errors.Is(err, gorm.ErrRecordNotFound) {
				report.EncodingsSkipped++
				report.Notes = append(report.Notes, fmt.Sprintf("Skipped %s: no user with NIM %s", entry.Name(), nim))
				continue
			}
			return err
		}

		existingCnt, err := s.faceRepo.CountByUserID(ctx, user.ID)
		if err != nil {
			return err
		}
		if existingCnt > 0 {
			report.EncodingsSkipped++
			continue
		}

		rawBytes, err := os.ReadFile(filepath.Join(encodingsDir, entry.Name()))
		if err != nil {
			return err
		}
		vecs, err := faceutil.ExtractEmbeddingsFromLegacyPickle(rawBytes)
		if err != nil {
			report.EncodingsSkipped++
			report.Notes = append(report.Notes, fmt.Sprintf("Failed to parse %s: %v", entry.Name(), err))
			continue
		}

		records := make([]model.FaceEncoding, 0, len(vecs))
		for idx, vec := range vecs {
			cipherBytes, err := s.cipher.EncryptEmbedding(vec)
			if err != nil {
				return err
			}
			records = append(records, model.FaceEncoding{
				UserID:          user.ID,
				EmbeddingCipher: cipherBytes,
				EmbeddingDim:    faceutil.ExpectedEmbeddingDim,
				ModelVersion:    "dlib_resnet_v1",
				QualityScore:    0.85,
				SampleLabel:     fmt.Sprintf("legacy_pkl_%d", idx+1),
				IsActive:        true,
			})
		}

		err = s.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
			if err := s.faceRepo.WithTx(tx).CreateBatch(ctx, records); err != nil {
				return err
			}
			return s.userRepo.WithTx(tx).UpdateHasRegisteredFace(ctx, user.ID, true)
		})
		if err != nil {
			return err
		}

		report.EncodingsImported += len(records)
		report.Notes = append(report.Notes, fmt.Sprintf("Imported %d legacy 128-d embedding(s) for %s (NIM %s)", len(records), user.Username, nim))
	}
	return nil
}

func (s *LegacyMigrationService) migrateAttendances(ctx context.Context, csvPath string, report *LegacyMigrationReport) error {
	f, err := os.Open(csvPath)
	if err != nil {
		if os.IsNotExist(err) {
			report.Notes = append(report.Notes, "Legacy attendance CSV not found (none to import): "+csvPath)
			return nil
		}
		return err
	}
	defer f.Close()

	reader := csv.NewReader(f)
	rows, err := reader.ReadAll()
	if err != nil {
		return err
	}
	if len(rows) <= 1 {
		report.Notes = append(report.Notes, "Legacy attendance CSV has no data rows")
		return nil
	}

	for idx, row := range rows[1:] {
		if len(row) < 3 {
			report.AttendancesSkipped++
			continue
		}
		nim := strings.TrimSpace(row[0])
		dateStr := strings.TrimSpace(row[1])
		timeStr := strings.TrimSpace(row[2])

		user, err := s.userRepo.FindByNIM(ctx, nim)
		if err != nil {
			report.AttendancesSkipped++
			report.Notes = append(report.Notes, fmt.Sprintf("CSV row %d skipped: user NIM %s not found", idx+2, nim))
			continue
		}

		attDate, err := time.Parse("2006-01-02", dateStr)
		if err != nil {
			report.AttendancesSkipped++
			continue
		}
		checkIn, err := time.ParseInLocation("2006-01-02 15:04:05", dateStr+" "+timeStr, time.Local)
		if err != nil {
			report.AttendancesSkipped++
			continue
		}

		if existing, err := s.attRepo.FindByUserAndDate(ctx, user.ID, dateStr); err == nil && existing != nil {
			report.AttendancesSkipped++
			continue
		}

		status := ComputeAttendanceStatus(checkIn, "08:00", 15)
		rec := &model.Attendance{
			UserID:             user.ID,
			AttendanceDate:     attDate,
			CheckInTime:        checkIn,
			Status:             status,
			MatchDistance:      0.35,
			Confidence:         85.0,
			LivenessScore:      0,
			LivenessPassed:     false,
			VerificationMethod: "legacy_csv_import",
			Notes:              "Migrated from attendance.csv",
		}
		if err := s.attRepo.Create(ctx, rec); err != nil {
			report.AttendancesSkipped++
			continue
		}
		report.AttendancesImported++
	}
	return nil
}
