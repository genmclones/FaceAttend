package handler

import (
	"net/http"
	"strconv"
	"time"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/middleware"
	"face-attendance-backend/internal/service"
	"face-attendance-backend/pkg/response"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

type SettingHandler struct {
	settingService *service.SettingService
}

func NewSettingHandler(settingService *service.SettingService) *SettingHandler {
	return &SettingHandler{settingService: settingService}
}

func (h *SettingHandler) Get(c *gin.Context) {
	cfg, err := h.settingService.Get(c.Request.Context())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Pengaturan sistem dimuat", cfg)
}

func (h *SettingHandler) Update(c *gin.Context) {
	var req dto.SystemSettingsDTO
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Parameter pengaturan tidak valid", err.Error())
		return
	}
	adminID := middleware.GetAuthUserID(c)
	cfg, err := h.settingService.Update(c.Request.Context(), adminID, req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Pengaturan sistem berhasil disimpan", cfg)
}

func (h *SettingHandler) ActivityLogs(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "20"))
	items, meta, err := h.settingService.ListActivityLogs(
		c.Request.Context(),
		c.Query("action"),
		c.Query("status"),
		page,
		limit,
	)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OKWithMeta(c, "Activity logs dimuat", items, meta)
}

type HealthHandler struct {
	db         *gorm.DB
	faceClient service.FaceClient
}

func NewHealthHandler(db *gorm.DB, faceClient service.FaceClient) *HealthHandler {
	return &HealthHandler{db: db, faceClient: faceClient}
}

func (h *HealthHandler) Health(c *gin.Context) {
	dbStatus := "ok"
	if sqlDB, err := h.db.DB(); err != nil || sqlDB.PingContext(c.Request.Context()) != nil {
		dbStatus = "error"
	}

	faceStatus := "ok"
	var faceInfo *service.FaceHealthResponse
	if res, err := h.faceClient.Health(c.Request.Context()); err != nil {
		faceStatus = "unavailable"
	} else {
		faceInfo = res
		if !res.Ready {
			faceStatus = "initializing"
		}
	}

	overall := "ok"
	httpCode := http.StatusOK
	if dbStatus != "ok" {
		overall = "degraded"
		httpCode = http.StatusServiceUnavailable
	} else if faceStatus != "ok" {
		overall = "degraded"
	}

	c.JSON(httpCode, response.Envelope{
		Success: dbStatus == "ok",
		Message: "System health check",
		Data: gin.H{
			"status":       overall,
			"timestamp":    time.Now(),
			"database":     dbStatus,
			"face_service": faceStatus,
			"face_model":   faceInfo,
		},
	})
}
