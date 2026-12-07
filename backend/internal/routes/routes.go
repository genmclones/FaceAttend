package routes

import (
	"log/slog"

	"face-attendance-backend/config"
	"face-attendance-backend/internal/handler"
	"face-attendance-backend/internal/middleware"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/jwt"

	"github.com/gin-gonic/gin"
)

type Dependencies struct {
	Config            *config.Config
	Logger            *slog.Logger
	JWTManager        *jwt.Manager
	TokenRepo         *repository.TokenRepository
	UserRepo          *repository.UserRepository
	HealthHandler     *handler.HealthHandler
	AuthHandler       *handler.AuthHandler
	UserHandler       *handler.UserHandler
	FaceHandler       *handler.FaceHandler
	AttendanceHandler *handler.AttendanceHandler
	SettingHandler    *handler.SettingHandler
}

func Setup(deps Dependencies) *gin.Engine {
	if deps.Config.AppEnv == "production" {
		gin.SetMode(gin.ReleaseMode)
	}

	r := gin.New()
	r.Use(gin.Recovery())
	r.Use(middleware.SecurityHeaders())
	r.Use(middleware.CORS(deps.Config.AllowedOrigins))
	r.Use(middleware.RequestLogger(deps.Logger))
	r.Use(middleware.ErrorHandler(deps.Logger))

	generalLimiter := middleware.NewRateLimiter(deps.Config.RateLimitGeneralPerMin)
	authLimiter := middleware.NewRateLimiter(deps.Config.RateLimitAuthPerMin)
	attLimiter := middleware.NewRateLimiter(deps.Config.RateLimitAttendancePerMin)

	r.Use(generalLimiter.Middleware())

	api := r.Group("/api/v1")
	{
		api.GET("/health", deps.HealthHandler.Health)

		// Public auth endpoints (strictly rate-limited)
		authPublic := api.Group("/auth")
		authPublic.Use(authLimiter.Middleware())
		{
			authPublic.POST("/login", deps.AuthHandler.Login)
			authPublic.POST("/face-login", deps.AuthHandler.FaceLogin)
			authPublic.POST("/register", deps.AuthHandler.Register)
		}

		// Public live face presence detection for the Face Login camera (separate polling limit)
		detectLimiter := middleware.NewRateLimiter(90)
		api.POST("/auth/face-detect", detectLimiter.Middleware(), deps.AuthHandler.FaceDetect)

		// Public read of minimal non-sensitive registration setting (allows frontend login/register UI to adapt)
		// Protected routes
		protected := api.Group("")
		protected.Use(middleware.JWTAuth(deps.JWTManager, deps.TokenRepo, deps.UserRepo))
		{
			// Authenticated user profile & session
			protected.POST("/auth/logout", deps.AuthHandler.Logout)
			protected.GET("/auth/me", deps.AuthHandler.Me)
			protected.PUT("/auth/profile", deps.AuthHandler.UpdateProfile)
			protected.PUT("/auth/password", deps.AuthHandler.ChangePassword)

			// User dashboard (accessible by both student & admin)
			protected.GET("/dashboard/user", deps.AttendanceHandler.UserDashboard)

			// Face recognition endpoints
			faces := protected.Group("/faces")
			{
				faces.POST("/detect", deps.FaceHandler.Detect)
				faces.POST("/register", attLimiter.Middleware(), deps.FaceHandler.Register)
				faces.GET("/status", deps.FaceHandler.Status)
			}

			// Attendance endpoints
			attendances := protected.Group("/attendances")
			{
				attendances.POST("/check-in", attLimiter.Middleware(), deps.AttendanceHandler.CheckIn)
				attendances.POST("/check-out", attLimiter.Middleware(), deps.AttendanceHandler.CheckOut)
				attendances.GET("", deps.AttendanceHandler.List)
				attendances.GET("/export/csv", deps.AttendanceHandler.ExportCSV)
				attendances.GET("/export/excel", deps.AttendanceHandler.ExportExcel)
			}

			// Read-only settings for authenticated users (e.g. camera guidance / tolerance display)
			protected.GET("/settings/public", deps.SettingHandler.Get)

			// Admin-only routes
			admin := protected.Group("")
			admin.Use(middleware.RequireRole("admin"))
			{
				admin.GET("/dashboard/admin", deps.AttendanceHandler.AdminDashboard)

				admin.GET("/users", deps.UserHandler.List)
				admin.POST("/users", deps.UserHandler.Create)
				admin.GET("/users/:id", deps.UserHandler.GetByID)
				admin.PUT("/users/:id", deps.UserHandler.Update)
				admin.PATCH("/users/:id/toggle-status", deps.UserHandler.ToggleStatus)
				admin.DELETE("/users/:id", deps.UserHandler.Delete)
				admin.DELETE("/users/:id/faces", deps.UserHandler.ResetFaces)
				admin.GET("/users/:id/attendances", deps.UserHandler.UserAttendances)

				admin.GET("/attendances/reports/monthly", deps.AttendanceHandler.MonthlyReport)

				admin.GET("/settings", deps.SettingHandler.Get)
				admin.PUT("/settings", deps.SettingHandler.Update)
				admin.GET("/activity-logs", deps.SettingHandler.ActivityLogs)
			}
		}
	}

	return r
}
