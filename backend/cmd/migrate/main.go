package main

import (
	"fmt"
	"os"

	"face-attendance-backend/config"
	"face-attendance-backend/internal/database"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "config error: %v\n", err)
		os.Exit(1)
	}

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

	if err := database.SeedDefaultAdmin(db); err != nil {
		fmt.Fprintf(os.Stderr, "seed default admin failed: %v\n", err)
		os.Exit(1)
	}

	fmt.Println("Database migrations and seed completed successfully.")
}
