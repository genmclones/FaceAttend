package main

import (
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"os"

	"face-attendance-backend/config"
	"face-attendance-backend/internal/database"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/internal/service"
	"face-attendance-backend/pkg/faceutil"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "config error: %v\n", err)
		os.Exit(1)
	}

	usersFile := flag.String("users", cfg.LegacyUsersFile, "Path to legacy users/users.json")
	encodingsDir := flag.String("encodings", cfg.LegacyEncodingsDir, "Path to legacy encodings directory")
	attendanceCSV := flag.String("attendance", cfg.LegacyAttendanceCSV, "Path to legacy attendance/attendance.csv")
	flag.Parse()

	if err := database.EnsureDatabase(cfg); err != nil {
		fmt.Fprintf(os.Stderr, "ensure database failed: %v\n", err)
		os.Exit(1)
	}
	db, err := database.Connect(cfg)
	if err != nil {
		fmt.Fprintf(os.Stderr, "db connect failed: %v\n", err)
		os.Exit(1)
	}
	if err := database.RunSQLMigrations(db, "migrations"); err != nil {
		fmt.Fprintf(os.Stderr, "migrations failed: %v\n", err)
		os.Exit(1)
	}

	cipher, err := faceutil.NewCipher(cfg.BiometricEncryptionKey)
	if err != nil {
		fmt.Fprintf(os.Stderr, "cipher error: %v\n", err)
		os.Exit(1)
	}

	migrator := service.NewLegacyMigrationService(
		db,
		repository.NewUserRepository(db),
		repository.NewFaceRepository(db),
		repository.NewAttendanceRepository(db),
		cipher,
	)

	report, err := migrator.MigrateAll(context.Background(), *usersFile, *encodingsDir, *attendanceCSV)
	if err != nil {
		fmt.Fprintf(os.Stderr, "legacy migration error: %v\n", err)
		os.Exit(1)
	}

	if err := database.SeedDefaultAdmin(db); err != nil {
		fmt.Fprintf(os.Stderr, "seed default admin warning: %v\n", err)
	}

	out, _ := json.MarshalIndent(report, "", "  ")
	fmt.Println("Legacy Data Migration Report:")
	fmt.Println(string(out))
}
