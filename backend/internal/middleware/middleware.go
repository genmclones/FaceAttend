package middleware

import (
	"errors"
	"log/slog"
	"net/http"
	"strings"
	"sync"
	"time"

	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/jwt"
	"face-attendance-backend/pkg/response"

	"github.com/gin-gonic/gin"
)

const (
	ContextKeyClaims = "auth_claims"
	ContextKeyUserID = "auth_user_id"
	ContextKeyRole   = "auth_role"
)

func SecurityHeaders() gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Header("X-Content-Type-Options", "nosniff")
		c.Header("X-Frame-Options", "DENY")
		c.Header("Referrer-Policy", "strict-origin-when-cross-origin")
		c.Header("X-XSS-Protection", "1; mode=block")
		c.Next()
	}
}

func CORS(allowedOrigins []string) gin.HandlerFunc {
	originSet := make(map[string]bool, len(allowedOrigins))
	allowAll := false
	for _, o := range allowedOrigins {
		if o == "*" {
			allowAll = true
		}
		originSet[o] = true
	}

	return func(c *gin.Context) {
		origin := c.GetHeader("Origin")
		if origin != "" && (allowAll || originSet[origin]) {
			c.Header("Access-Control-Allow-Origin", origin)
			c.Header("Vary", "Origin")
			c.Header("Access-Control-Allow-Credentials", "true")
			c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS")
			c.Header("Access-Control-Allow-Headers", "Authorization, Content-Type, Accept, X-Requested-With")
			c.Header("Access-Control-Expose-Headers", "Content-Disposition")
		}
		if c.Request.Method == http.MethodOptions {
			c.AbortWithStatus(http.StatusNoContent)
			return
		}
		c.Next()
	}
}

func RequestLogger(log *slog.Logger) gin.HandlerFunc {
	return func(c *gin.Context) {
		start := time.Now()
		c.Next()
		log.Info("http_request",
			"method", c.Request.Method,
			"path", c.Request.URL.Path,
			"status", c.Writer.Status(),
			"latency_ms", time.Since(start).Milliseconds(),
			"ip", c.ClientIP(),
		)
	}
}

func ErrorHandler(log *slog.Logger) gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Next()
		if len(c.Errors) == 0 || c.Writer.Written() {
			return
		}
		err := c.Errors.Last().Err
		var appErr *response.AppError
		if errors.As(err, &appErr) {
			response.Fail(c, appErr.Status, appErr.Code, appErr.Message, appErr.Details)
			return
		}
		log.Error("unhandled_error", "error", err, "path", c.Request.URL.Path)
		response.Fail(c, http.StatusInternalServerError, "INTERNAL_SERVER_ERROR", "Terjadi kesalahan internal pada server")
	}
}

func JWTAuth(jwtMgr *jwt.Manager, tokenRepo *repository.TokenRepository, userRepo *repository.UserRepository) gin.HandlerFunc {
	return func(c *gin.Context) {
		authHeader := c.GetHeader("Authorization")
		tokenStr := ""
		if strings.HasPrefix(authHeader, "Bearer ") {
			tokenStr = strings.TrimSpace(strings.TrimPrefix(authHeader, "Bearer "))
		} else if q := c.Query("token"); q != "" && (strings.Contains(c.Request.URL.Path, "/export/")) {
			// Allow token query param strictly for direct browser export downloads if needed
			tokenStr = q
		}

		if tokenStr == "" {
			response.Fail(c, http.StatusUnauthorized, "MISSING_TOKEN", "Token autentikasi diperlukan")
			c.Abort()
			return
		}

		claims, err := jwtMgr.Parse(tokenStr)
		if err != nil {
			response.Fail(c, http.StatusUnauthorized, "INVALID_TOKEN", "Token tidak valid atau telah kedaluwarsa")
			c.Abort()
			return
		}

		if revoked, err := tokenRepo.IsRevoked(c.Request.Context(), claims.ID); err == nil && revoked {
			response.Fail(c, http.StatusUnauthorized, "TOKEN_REVOKED", "Sesi telah berakhir. Silakan login kembali.")
			c.Abort()
			return
		}

		user, err := userRepo.FindByID(c.Request.Context(), claims.UserID)
		if err != nil || !user.IsActive {
			response.Fail(c, http.StatusUnauthorized, "USER_INACTIVE", "Akun tidak ditemukan atau sudah dinonaktifkan")
			c.Abort()
			return
		}

		// Sync live role from database rather than trusting stale JWT claims
		claims.Role = user.Role.Name
		c.Set(ContextKeyClaims, claims)
		c.Set(ContextKeyUserID, user.ID)
		c.Set(ContextKeyRole, user.Role.Name)
		c.Next()
	}
}

func RequireRole(roles ...string) gin.HandlerFunc {
	allowed := make(map[string]bool, len(roles))
	for _, r := range roles {
		allowed[r] = true
	}
	return func(c *gin.Context) {
		roleVal, exists := c.Get(ContextKeyRole)
		if !exists {
			response.Fail(c, http.StatusUnauthorized, "UNAUTHORIZED", "Autentikasi diperlukan")
			c.Abort()
			return
		}
		role, _ := roleVal.(string)
		if !allowed[role] {
			response.Fail(c, http.StatusForbidden, "FORBIDDEN", "Anda tidak memiliki izin untuk mengakses resource ini")
			c.Abort()
			return
		}
		c.Next()
	}
}

// RateLimiter provides an IP-based sliding-window rate limiter for sensitive endpoints.
type RateLimiter struct {
	mu       sync.Mutex
	maxReq   int
	window   time.Duration
	visitors map[string][]time.Time
}

func NewRateLimiter(maxPerMinute int) *RateLimiter {
	if maxPerMinute <= 0 {
		maxPerMinute = 60
	}
	return &RateLimiter{
		maxReq:   maxPerMinute,
		window:   time.Minute,
		visitors: make(map[string][]time.Time),
	}
}

func (rl *RateLimiter) Middleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		key := c.ClientIP()
		now := time.Now()
		cutoff := now.Add(-rl.window)

		rl.mu.Lock()
		hits := rl.visitors[key]
		valid := hits[:0]
		for _, t := range hits {
			if t.After(cutoff) {
				valid = append(valid, t)
			}
		}
		if len(valid) >= rl.maxReq {
			rl.visitors[key] = valid
			rl.mu.Unlock()
			response.Fail(c, http.StatusTooManyRequests, "RATE_LIMIT_EXCEEDED", "Terlalu banyak permintaan. Silakan coba lagi sebentar lagi.")
			c.Abort()
			return
		}
		valid = append(valid, now)
		rl.visitors[key] = valid
		rl.mu.Unlock()
		c.Next()
	}
}

func GetAuthClaims(c *gin.Context) *jwt.Claims {
	v, _ := c.Get(ContextKeyClaims)
	claims, _ := v.(*jwt.Claims)
	return claims
}

func GetAuthUserID(c *gin.Context) uint64 {
	v, _ := c.Get(ContextKeyUserID)
	id, _ := v.(uint64)
	return id
}

func GetAuthRole(c *gin.Context) string {
	v, _ := c.Get(ContextKeyRole)
	r, _ := v.(string)
	return r
}
