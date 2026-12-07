package main

import (
	"context"
	"fmt"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"syscall"
	"time"

	"face-attendance-backend/config"
	"face-attendance-backend/internal/database"
	"face-attendance-backend/internal/handler"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/internal/routes"
	"face-attendance-backend/internal/service"
	"face-attendance-backend/pkg/faceutil"
	"face-attendance-backend/pkg/jwt"
	"face-attendance-backend/pkg/logger"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "config error: %v\n", err)
		os.Exit(1)
	}
	log := logger.New(cfg.AppEnv)

	if err := database.EnsureDatabase(cfg); err != nil {
		log.Error("failed to ensure database exists", "error", err)
		os.Exit(1)
	}

	db, err := database.Connect(cfg)
	if err != nil {
		log.Error("failed to connect to MySQL", "error", err)
		os.Exit(1)
	}

	migrationsDir := findMigrationsDir()
	if err := database.RunSQLMigrations(db, migrationsDir); err != nil {
		log.Error("failed to run migrations", "error", err)
		os.Exit(1)
	}

	if err := database.SeedDefaultAdmin(db); err != nil {
		log.Error("failed to seed default admin", "error", err)
		os.Exit(1)
	}

	biometricCipher, err := faceutil.NewCipher(cfg.BiometricEncryptionKey)
	if err != nil {
		log.Error("failed to initialize biometric cipher", "error", err)
		os.Exit(1)
	}

	jwtMgr := jwt.NewManager(cfg.JWTSecret, cfg.JWTExpiryHours)
	faceClient := service.NewHTTPFaceClient(cfg.FaceServiceURL, cfg.FaceServiceAPIKey, cfg.FaceServiceTimeout)

	// Repositories
	userRepo := repository.NewUserRepository(db)
	faceRepo := repository.NewFaceRepository(db)
	attRepo := repository.NewAttendanceRepository(db)
	settingRepo := repository.NewSettingRepository(db)
	logRepo := repository.NewActivityLogRepository(db)
	tokenRepo := repository.NewTokenRepository(db)

	// Services
	settingService := service.NewSettingService(settingRepo, logRepo)
	authService := service.NewAuthService(userRepo, faceRepo, tokenRepo, logRepo, settingService, jwtMgr, faceClient, biometricCipher)
	userService := service.NewUserService(db, userRepo, faceRepo, attRepo, logRepo)
	faceService := service.NewFaceService(db, userRepo, faceRepo, logRepo, settingService, faceClient, biometricCipher)
	attService := service.NewAttendanceService(db, userRepo, faceRepo, attRepo, logRepo, settingService, faceClient, biometricCipher)

	// Handlers
	healthHandler := handler.NewHealthHandler(db, faceClient)
	authHandler := handler.NewAuthHandler(authService)
	userHandler := handler.NewUserHandler(userService, attService, faceService)
	faceHandler := handler.NewFaceHandler(faceService)
	attHandler := handler.NewAttendanceHandler(attService)
	settingHandler := handler.NewSettingHandler(settingService)

	engine := routes.Setup(routes.Dependencies{
		Config:            cfg,
		Logger:            log,
		JWTManager:        jwtMgr,
		TokenRepo:         tokenRepo,
		UserRepo:          userRepo,
		HealthHandler:     healthHandler,
		AuthHandler:       authHandler,
		UserHandler:       userHandler,
		FaceHandler:       faceHandler,
		AttendanceHandler: attHandler,
		SettingHandler:    settingHandler,
	})

	addr := fmt.Sprintf("%s:%s", cfg.ServerHost, cfg.ServerPort)
	srv := &http.Server{
		Addr:              addr,
		Handler:           engine,
		ReadHeaderTimeout: 15 * time.Second,
		ReadTimeout:       45 * time.Second,
		WriteTimeout:      60 * time.Second,
		IdleTimeout:       90 * time.Second,
	}

	go func() {
		log.Info("Face Attendance Go Backend starting",
			"addr", addr,
			"env", cfg.AppEnv,
			"face_service", cfg.FaceServiceURL,
		)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Error("http server error", "error", err)
			os.Exit(1)
		}
	}()

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit

	log.Info("shutting down server gracefully...")
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := srv.Shutdown(ctx); err != nil {
		log.Error("server forced shutdown", "error", err)
	}
	log.Info("server stopped cleanly")
}

func findMigrationsDir() string {
	candidates := []string{
		"migrations",
		filepath.Join("backend", "migrations"),
		filepath.Join("..", "migrations"),
	}
	for _, c := range candidates {
		if info, err := os.Stat(c); err == nil && info.IsDir() {
			return c
		}
	}
	return "migrations"
}
