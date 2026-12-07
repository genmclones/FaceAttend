package config

import (
	"fmt"
	"net/url"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

type Config struct {
	AppEnv         string
	ServerHost     string
	ServerPort     string
	AllowedOrigins []string

	DBHost     string
	DBPort     string
	DBUser     string
	DBPassword string
	DBName     string
	DBTimezone string

	JWTSecret      string
	JWTExpiryHours int

	BiometricEncryptionKey string

	FaceServiceURL     string
	FaceServiceAPIKey  string
	FaceServiceTimeout time.Duration

	RateLimitAuthPerMin       int
	RateLimitAttendancePerMin int
	RateLimitGeneralPerMin    int

	LegacyUsersFile     string
	LegacyEncodingsDir  string
	LegacyAttendanceCSV string
}

func Load() (*Config, error) {
	// Load .env if present (do not error if missing, e.g. in Docker/CI)
	_ = godotenv.Load()

	originsRaw := getEnv("ALLOWED_ORIGINS", "http://localhost:5173,http://127.0.0.1:5173")
	var origins []string
	for _, o := range strings.Split(originsRaw, ",") {
		trimmed := strings.TrimSpace(o)
		if trimmed != "" {
			origins = append(origins, trimmed)
		}
	}

	cfg := &Config{
		AppEnv:         getEnv("APP_ENV", "development"),
		ServerHost:     getEnv("SERVER_HOST", "0.0.0.0"),
		ServerPort:     getEnv("SERVER_PORT", "8080"),
		AllowedOrigins: origins,

		DBHost:     getEnv("DB_HOST", "127.0.0.1"),
		DBPort:     getEnv("DB_PORT", "3306"),
		DBUser:     getEnv("DB_USER", "root"),
		DBPassword: getEnv("DB_PASSWORD", ""),
		DBName:     getEnv("DB_NAME", "face_attendance"),
		DBTimezone: getEnv("DB_TIMEZONE", "Local"),

		JWTSecret:      getEnv("JWT_SECRET", "dev-jwt-secret-please-change-in-production-64-chars-minimum"),
		JWTExpiryHours: getEnvInt("JWT_EXPIRY_HOURS", 8),

		BiometricEncryptionKey: getEnv("BIOMETRIC_ENCRYPTION_KEY", "dev-biometric-key-please-change-in-production"),

		FaceServiceURL:     strings.TrimRight(getEnv("FACE_SERVICE_URL", "http://127.0.0.1:8001"), "/"),
		FaceServiceAPIKey:  getEnv("FACE_SERVICE_API_KEY", "dev-internal-face-key"),
		FaceServiceTimeout: time.Duration(getEnvInt("FACE_SERVICE_TIMEOUT_SECONDS", 30)) * time.Second,

		RateLimitAuthPerMin:       getEnvInt("RATE_LIMIT_AUTH_PER_MIN", 20),
		RateLimitAttendancePerMin: getEnvInt("RATE_LIMIT_ATTENDANCE_PER_MIN", 30),
		RateLimitGeneralPerMin:    getEnvInt("RATE_LIMIT_GENERAL_PER_MIN", 180),

		LegacyUsersFile:     getEnv("LEGACY_USERS_FILE", "../users/users.json"),
		LegacyEncodingsDir:  getEnv("LEGACY_ENCODINGS_DIR", "../encodings"),
		LegacyAttendanceCSV: getEnv("LEGACY_ATTENDANCE_CSV", "../attendance/attendance.csv"),
	}

	if cfg.AppEnv == "production" {
		if len(cfg.JWTSecret) < 32 || strings.Contains(cfg.JWTSecret, "change-this") {
			return nil, fmt.Errorf("JWT_SECRET must be set to a strong secret (>=32 chars) in production")
		}
		if strings.Contains(cfg.BiometricEncryptionKey, "change-this") {
			return nil, fmt.Errorf("BIOMETRIC_ENCRYPTION_KEY must be configured in production")
		}
	}

	return cfg, nil
}

func (c *Config) DSN() string {
	loc := url.QueryEscape(c.DBTimezone)
	return fmt.Sprintf(
		"%s:%s@tcp(%s:%s)/%s?charset=utf8mb4&parseTime=True&loc=%s&multiStatements=true",
		c.DBUser, c.DBPassword, c.DBHost, c.DBPort, c.DBName, loc,
	)
}

func (c *Config) ServerDSN() string {
	loc := url.QueryEscape(c.DBTimezone)
	return fmt.Sprintf(
		"%s:%s@tcp(%s:%s)/?charset=utf8mb4&parseTime=True&loc=%s&multiStatements=true",
		c.DBUser, c.DBPassword, c.DBHost, c.DBPort, loc,
	)
}

func getEnv(key, fallback string) string {
	if val, ok := os.LookupEnv(key); ok {
		return val
	}
	return fallback
}

func getEnvInt(key string, fallback int) int {
	val, ok := os.LookupEnv(key)
	if !ok || strings.TrimSpace(val) == "" {
		return fallback
	}
	parsed, err := strconv.Atoi(strings.TrimSpace(val))
	if err != nil {
		return fallback
	}
	return parsed
}
