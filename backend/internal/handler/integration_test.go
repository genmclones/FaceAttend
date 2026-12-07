package handler_test

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"strings"
	"testing"

	"face-attendance-backend/config"
	"face-attendance-backend/internal/database"
	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/handler"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/internal/routes"
	"face-attendance-backend/internal/service"
	"face-attendance-backend/pkg/faceutil"
	"face-attendance-backend/pkg/jwt"
	"face-attendance-backend/pkg/logger"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

// deterministicMockFaceClient returns predictable 128-d vectors based on image tag
// so integration tests deterministically verify exact Euclidean distance matching,
// quality rejection, liveness failure, identity mismatch, and duplicate prevention.
type deterministicMockFaceClient struct{}

func makeUnitVector(seed float64) []float64 {
	v := make([]float64, 128)
	for i := 0; i < 128; i++ {
		v[i] = seed * 0.08
	}
	return v
}

func (m *deterministicMockFaceClient) Health(_ context.Context) (*service.FaceHealthResponse, error) {
	return &service.FaceHealthResponse{Status: "ok", Model: "dlib_resnet_v1", EmbeddingDim: 128, Ready: true}, nil
}

func (m *deterministicMockFaceClient) Detect(_ context.Context, image string, _ float64) (*dto.DetectFaceResponse, error) {
	if image == "no_face" {
		return &dto.DetectFaceResponse{FaceCount: 0, FaceFound: false, SingleFace: false, Guidance: "No face"}, nil
	}
	return &dto.DetectFaceResponse{
		FaceCount: 1, FaceFound: true, SingleFace: true,
		ImageWidth: 640, ImageHeight: 480,
		Boxes:   []dto.BoundingBox{{Top: 80, Right: 420, Bottom: 380, Left: 220}},
		Quality: &dto.QualityMetrics{Score: 0.90, Sharpness: 0.88, Brightness: 0.55, FaceAreaRatio: 0.2, CenteredScore: 0.95, Passed: true},
		Liveness: &dto.LivenessMetrics{Score: 0.86, Passed: true, EyeAspectRatio: 0.28, TextureScore: 0.85, MotionScore: 0.88},
		Guidance: "OK",
	}, nil
}

func (m *deterministicMockFaceClient) Extract(_ context.Context, req service.FaceExtractRequest) (*service.FaceExtractResponse, error) {
	switch req.Image {
	case "low_quality":
		return &service.FaceExtractResponse{
			Success:      true,
			FaceCount:    1,
			Embedding:    makeUnitVector(1.0),
			EmbeddingDim: 128,
			ModelVersion: "dlib_resnet_v1",
			Quality:      &dto.QualityMetrics{Score: 0.25, Passed: false, Issues: []string{"Gambar terlalu blur"}},
			Liveness:     &dto.LivenessMetrics{Score: 0.80, Passed: true},
		}, nil
	case "spoof_face":
		return &service.FaceExtractResponse{
			Success:      true,
			FaceCount:    1,
			Embedding:    makeUnitVector(1.0),
			EmbeddingDim: 128,
			ModelVersion: "dlib_resnet_v1",
			Quality:      &dto.QualityMetrics{Score: 0.88, Passed: true},
			Liveness:     &dto.LivenessMetrics{Score: 0.15, Passed: false, Checks: []string{"Frame statis"}},
		}, nil
	case "student_a_reg", "student_a_checkin":
		vec := makeUnitVector(1.0)
		if req.Image == "student_a_checkin" {
			vec[0] += 0.12 // Distance = 0.12 (< 0.45 tolerance)
		}
		return &service.FaceExtractResponse{
			Success:      true,
			FaceCount:    1,
			Embedding:    vec,
			EmbeddingDim: 128,
			ModelVersion: "dlib_resnet_v1",
			Quality:      &dto.QualityMetrics{Score: 0.91, Passed: true},
			Liveness:     &dto.LivenessMetrics{Score: 0.88, Passed: true},
		}, nil
	case "student_b_reg", "student_b_checkin":
		return &service.FaceExtractResponse{
			Success:      true,
			FaceCount:    1,
			Embedding:    makeUnitVector(-1.5), // Very far from student A
			EmbeddingDim: 128,
			ModelVersion: "dlib_resnet_v1",
			Quality:      &dto.QualityMetrics{Score: 0.90, Passed: true},
			Liveness:     &dto.LivenessMetrics{Score: 0.87, Passed: true},
		}, nil
	case "unknown_stranger":
		return &service.FaceExtractResponse{
			Success:      true,
			FaceCount:    1,
			Embedding:    makeUnitVector(5.0), // Distance >> 0.45
			EmbeddingDim: 128,
			ModelVersion: "dlib_resnet_v1",
			Quality:      &dto.QualityMetrics{Score: 0.85, Passed: true},
			Liveness:     &dto.LivenessMetrics{Score: 0.82, Passed: true},
		}, nil
	default:
		return &service.FaceExtractResponse{
			Success:   false,
			ErrorCode: "NO_FACE_DETECTED",
			Message:   "Tidak ada wajah terdeteksi",
		}, nil
	}
}

func setupTestApp(t *testing.T) (*gin.Engine, *gorm.DB, *service.LegacyMigrationService) {
	t.Helper()
	gin.SetMode(gin.TestMode)

	cfg := &config.Config{
		AppEnv:                    "test",
		ServerHost:                "127.0.0.1",
		ServerPort:                "0",
		AllowedOrigins:            []string{"http://localhost:5173"},
		DBHost:                    "127.0.0.1",
		DBPort:                    "3306",
		DBUser:                    "root",
		DBPassword:                "",
		DBName:                    "face_attendance_test",
		DBTimezone:                "Local",
		JWTSecret:                 "integration-test-jwt-secret-key-32chars-minimum",
		JWTExpiryHours:            4,
		BiometricEncryptionKey:    "integration-test-biometric-key-32bytes",
		RateLimitAuthPerMin:       500,
		RateLimitAttendancePerMin: 500,
		RateLimitGeneralPerMin:    1000,
	}

	if err := database.EnsureDatabase(cfg); err != nil {
		t.Skipf("MySQL not available for integration test: %v", err)
	}
	db, err := database.Connect(cfg)
	if err != nil {
		t.Fatalf("connect test db: %v", err)
	}

	// Clean slate for test DB
	sqlDB, _ := db.DB()
	_, _ = sqlDB.Exec("SET FOREIGN_KEY_CHECKS=0; DROP TABLE IF EXISTS revoked_tokens, activity_logs, settings, attendances, face_encodings, users, roles; SET FOREIGN_KEY_CHECKS=1;")

	migrationsDir := filepath.Join("..", "..", "migrations")
	if err := database.RunSQLMigrations(db, migrationsDir); err != nil {
		t.Fatalf("run migrations: %v", err)
	}
	if err := database.SeedDefaultAdmin(db); err != nil {
		t.Fatalf("seed admin: %v", err)
	}

	cipher, _ := faceutil.NewCipher(cfg.BiometricEncryptionKey)
	jwtMgr := jwt.NewManager(cfg.JWTSecret, cfg.JWTExpiryHours)
	faceClient := &deterministicMockFaceClient{}

	userRepo := repository.NewUserRepository(db)
	faceRepo := repository.NewFaceRepository(db)
	attRepo := repository.NewAttendanceRepository(db)
	settingRepo := repository.NewSettingRepository(db)
	logRepo := repository.NewActivityLogRepository(db)
	tokenRepo := repository.NewTokenRepository(db)

	settingSvc := service.NewSettingService(settingRepo, logRepo)
	authSvc := service.NewAuthService(userRepo, faceRepo, tokenRepo, logRepo, settingSvc, jwtMgr, faceClient, cipher)
	userSvc := service.NewUserService(db, userRepo, faceRepo, attRepo, logRepo)
	faceSvc := service.NewFaceService(db, userRepo, faceRepo, logRepo, settingSvc, faceClient, cipher)
	attSvc := service.NewAttendanceService(db, userRepo, faceRepo, attRepo, logRepo, settingSvc, faceClient, cipher)
	migrator := service.NewLegacyMigrationService(db, userRepo, faceRepo, attRepo, cipher)

	engine := routes.Setup(routes.Dependencies{
		Config:            cfg,
		Logger:            logger.New("production"),
		JWTManager:        jwtMgr,
		TokenRepo:         tokenRepo,
		UserRepo:          userRepo,
		HealthHandler:     handler.NewHealthHandler(db, faceClient),
		AuthHandler:       handler.NewAuthHandler(authSvc),
		UserHandler:       handler.NewUserHandler(userSvc, attSvc, faceSvc),
		FaceHandler:       handler.NewFaceHandler(faceSvc),
		AttendanceHandler: handler.NewAttendanceHandler(attSvc),
		SettingHandler:    handler.NewSettingHandler(settingSvc),
	})

	t.Cleanup(func() {
		_, _ = sqlDB.Exec("DROP DATABASE IF EXISTS face_attendance_test")
		_ = sqlDB.Close()
	})

	return engine, db, migrator
}

func doJSON(t *testing.T, r *gin.Engine, method, path, token string, body any) *httptest.ResponseRecorder {
	t.Helper()
	var buf bytes.Buffer
	if body != nil {
		if err := json.NewEncoder(&buf).Encode(body); err != nil {
			t.Fatalf("encode json: %v", err)
		}
	}
	req := httptest.NewRequest(method, path, &buf)
	req.Header.Set("Content-Type", "application/json")
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)
	return rec
}

func TestEndToEndAttendanceSystemIntegration(t *testing.T) {
	r, _, migrator := setupTestApp(t)

	// 1. Health check
	rec := doJSON(t, r, http.MethodGet, "/api/v1/health", "", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("health expected 200, got %d: %s", rec.Code, rec.Body.String())
	}

	// 2. Admin login
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/login", "", map[string]string{
		"username": "admin", "password": "admin123",
	})
	if rec.Code != http.StatusOK {
		t.Fatalf("admin login failed: %d %s", rec.Code, rec.Body.String())
	}
	var adminLogin struct {
		Data dto.AuthResponse `json:"data"`
	}
	_ = json.Unmarshal(rec.Body.Bytes(), &adminLogin)
	adminToken := adminLogin.Data.Token
	if adminToken == "" {
		t.Fatal("expected non-empty admin JWT token")
	}

	// 3. Register Student A and Student B
	for _, st := range []map[string]string{
		{"username": "studenta", "nim": "990001", "full_name": "Student Alpha", "email": "a@test.com", "password": "password123", "confirm_password": "password123"},
		{"username": "studentb", "nim": "990002", "full_name": "Student Beta", "email": "b@test.com", "password": "password123", "confirm_password": "password123"},
	} {
		rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/register", "", st)
		if rec.Code != http.StatusCreated {
			t.Fatalf("register %s failed: %d %s", st["username"], rec.Code, rec.Body.String())
		}
	}

	// Login Student A
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/login", "", map[string]string{
		"username": "studenta", "password": "password123",
	})
	var studentALogin struct {
		Data dto.AuthResponse `json:"data"`
	}
	_ = json.Unmarshal(rec.Body.Bytes(), &studentALogin)
	tokenA := studentALogin.Data.Token

	// Login Student B
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/login", "", map[string]string{
		"username": "studentb", "password": "password123",
	})
	var studentBLogin struct {
		Data dto.AuthResponse `json:"data"`
	}
	_ = json.Unmarshal(rec.Body.Bytes(), &studentBLogin)
	tokenB := studentBLogin.Data.Token

	// 4. RBAC check: student cannot access admin endpoints
	rec = doJSON(t, r, http.MethodGet, "/api/v1/users", tokenA, nil)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 for student accessing /users, got %d", rec.Code)
	}
	rec = doJSON(t, r, http.MethodGet, "/api/v1/dashboard/admin", tokenA, nil)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 for student accessing admin dashboard, got %d", rec.Code)
	}

	// 5. Face Registration: reject low quality image
	rec = doJSON(t, r, http.MethodPost, "/api/v1/faces/register", tokenA, map[string]any{
		"images": []string{"low_quality"},
	})
	if rec.Code != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 for low quality image, got %d: %s", rec.Code, rec.Body.String())
	}

	// Register valid faces for Student A and Student B
	rec = doJSON(t, r, http.MethodPost, "/api/v1/faces/register", tokenA, map[string]any{
		"images": []string{"student_a_reg", "student_a_reg"},
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("face register A failed: %d %s", rec.Code, rec.Body.String())
	}
	// Ensure raw embedding vector is NEVER leaked in response
	if strings.Contains(rec.Body.String(), "embedding_cipher") {
		t.Fatal("biometric ciphertext must never be exposed in JSON")
	}

	rec = doJSON(t, r, http.MethodPost, "/api/v1/faces/register", tokenB, map[string]any{
		"images": []string{"student_b_reg"},
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("face register B failed: %d %s", rec.Code, rec.Body.String())
	}

	// 6. Attendance Anti-Spoofing (liveness rejection)
	rec = doJSON(t, r, http.MethodPost, "/api/v1/attendances/check-in", tokenA, map[string]any{
		"image": "spoof_face",
	})
	if rec.Code != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 for failed liveness, got %d: %s", rec.Code, rec.Body.String())
	}

	// 7. Attendance Unrecognized Face (> 0.45 threshold)
	rec = doJSON(t, r, http.MethodPost, "/api/v1/attendances/check-in", tokenA, map[string]any{
		"image": "unknown_stranger",
	})
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("expected 401 for unrecognized face, got %d: %s", rec.Code, rec.Body.String())
	}

	// 8. Security Check: Student A trying to present Student B's face (buddy-punching) MUST be rejected with 403!
	rec = doJSON(t, r, http.MethodPost, "/api/v1/attendances/check-in", tokenA, map[string]any{
		"image": "student_b_checkin",
	})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 IDENTITY_MISMATCH when student A presents student B face, got %d: %s", rec.Code, rec.Body.String())
	}

	// 9. Valid Check-In for Student A (distance = 0.12 <= 0.45)
	rec = doJSON(t, r, http.MethodPost, "/api/v1/attendances/check-in", tokenA, map[string]any{
		"image": "student_a_checkin",
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("expected 201 for valid check-in, got %d: %s", rec.Code, rec.Body.String())
	}

	// 10. Duplicate Attendance Prevention (second check-in same day MUST return 409)
	rec = doJSON(t, r, http.MethodPost, "/api/v1/attendances/check-in", tokenA, map[string]any{
		"image": "student_a_checkin",
	})
	if rec.Code != http.StatusConflict {
		t.Fatalf("expected 409 duplicate attendance, got %d: %s", rec.Code, rec.Body.String())
	}

	// 11. Admin Kiosk Check-In for Student B
	rec = doJSON(t, r, http.MethodPost, "/api/v1/attendances/check-in", adminToken, map[string]any{
		"image": "student_b_checkin",
		"mode":  "kiosk",
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("expected 201 for admin kiosk check-in of student B, got %d: %s", rec.Code, rec.Body.String())
	}

	// 12. Attendance History, Monthly Report, CSV Export, Excel Export
	rec = doJSON(t, r, http.MethodGet, "/api/v1/attendances", adminToken, nil)
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), "Student Alpha") {
		t.Fatalf("expected attendance history with Student Alpha, got %d: %s", rec.Code, rec.Body.String())
	}

	rec = doJSON(t, r, http.MethodGet, "/api/v1/attendances/reports/monthly", adminToken, nil)
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), "Student Beta") {
		t.Fatalf("expected monthly report, got %d: %s", rec.Code, rec.Body.String())
	}

	rec = doJSON(t, r, http.MethodGet, "/api/v1/attendances/export/csv", adminToken, nil)
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), "990001") {
		t.Fatalf("expected valid CSV export, got %d", rec.Code)
	}

	rec = doJSON(t, r, http.MethodGet, "/api/v1/attendances/export/excel", adminToken, nil)
	if rec.Code != http.StatusOK || len(rec.Body.Bytes()) < 100 || string(rec.Body.Bytes()[:2]) != "PK" {
		t.Fatalf("expected valid XLSX zip payload, got status=%d len=%d", rec.Code, len(rec.Body.Bytes()))
	}

	// 13. Logout revokes JWT token immediately
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/logout", tokenA, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("logout failed: %d", rec.Code)
	}
	rec = doJSON(t, r, http.MethodGet, "/api/v1/auth/me", tokenA, nil)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("expected 401 for revoked JWT token, got %d", rec.Code)
	}

	// 14. Legacy Data Migration Idempotency Test
	usersPath := filepath.Join("..", "..", "..", "users", "users.json")
	encDir := filepath.Join("..", "..", "..", "encodings")
	rep1, err := migrator.MigrateAll(context.Background(), usersPath, encDir, "")
	if err != nil {
		t.Fatalf("legacy migration failed: %v", err)
	}
	if rep1.UsersImported != 3 || rep1.EncodingsImported != 3 {
		t.Fatalf("expected 3 legacy users & 3 legacy encodings imported, got %+v", rep1)
	}
	// Run a second time -> must be idempotent (0 newly imported)
	rep2, err := migrator.MigrateAll(context.Background(), usersPath, encDir, "")
	if err != nil {
		t.Fatalf("legacy migration 2nd run failed: %v", err)
	}
	if rep2.UsersImported != 0 || rep2.EncodingsImported != 0 {
		t.Fatalf("expected idempotent 0 imports on 2nd run, got %+v", rep2)
	}
	// 15. Face Recognition Login Integration Scenarios
	// 15a. Public face-detect (no JWT) works and reveals no PII
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/face-detect", "", map[string]string{
		"image": "student_a_checkin",
	})
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), `"single_face":true`) {
		t.Fatalf("expected 200 face-detect with single_face=true, got %d: %s", rec.Code, rec.Body.String())
	}

	// 15b. Valid Face Login for Student A returns JWT bound to studenta
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/face-login", "", map[string]any{
		"image": "student_a_checkin",
	})
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200 for valid face-login, got %d: %s", rec.Code, rec.Body.String())
	}
	var faceLoginRes struct {
		Data dto.FaceLoginResponse `json:"data"`
	}
	_ = json.Unmarshal(rec.Body.Bytes(), &faceLoginRes)
	if faceLoginRes.Data.Token == "" || faceLoginRes.Data.User.Username != "studenta" {
		t.Fatalf("expected JWT for studenta, got %+v", faceLoginRes.Data)
	}
	// Verify issued JWT authenticates /auth/me
	rec = doJSON(t, r, http.MethodGet, "/api/v1/auth/me", faceLoginRes.Data.Token, nil)
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), "studenta") {
		t.Fatalf("expected /auth/me 200 with face-login token, got %d: %s", rec.Code, rec.Body.String())
	}

	// 15c. Spoof / Liveness rejection on Face Login (422)
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/face-login", "", map[string]any{
		"image": "spoof_face",
	})
	if rec.Code != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 for spoof face-login, got %d: %s", rec.Code, rec.Body.String())
	}

	// 15d. Unrecognized face returns 401 and repeated failures trigger 429 lockout (1 failure already recorded by spoof above -> 4 more = 5 total)
	for i := 0; i < 3; i++ {
		rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/face-login", "", map[string]any{
			"image": "unknown_stranger",
		})
		if rec.Code != http.StatusUnauthorized {
			t.Fatalf("expected 401 for unrecognized face attempt #%d, got %d: %s", i+1, rec.Code, rec.Body.String())
		}
	}
	// 5th consecutive failure locks out with 429 FACE_LOGIN_LOCKED
	rec = doJSON(t, r, http.MethodPost, "/api/v1/auth/face-login", "", map[string]any{
		"image": "unknown_stranger",
	})
	if rec.Code != http.StatusTooManyRequests || !strings.Contains(rec.Body.String(), "FACE_LOGIN_LOCKED") {
		t.Fatalf("expected 429 FACE_LOGIN_LOCKED on 5th failed face-login, got %d: %s", rec.Code, rec.Body.String())
	}

	fmt.Println("All 15 end-to-end integration test scenarios (including Face Login) passed!")
}
