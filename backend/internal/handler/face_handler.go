package handler

import (
	"net/http"
	"strconv"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/middleware"
	"face-attendance-backend/internal/service"
	"face-attendance-backend/pkg/response"

	"github.com/gin-gonic/gin"
)

type FaceHandler struct {
	faceService *service.FaceService
}

func NewFaceHandler(faceService *service.FaceService) *FaceHandler {
	return &FaceHandler{faceService: faceService}
}

func (h *FaceHandler) Detect(c *gin.Context) {
	var req dto.DetectFaceRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Gambar tidak valid", err.Error())
		return
	}
	res, err := h.faceService.Detect(c.Request.Context(), req.Image)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Deteksi wajah selesai", res)
}

func (h *FaceHandler) Register(c *gin.Context) {
	var req dto.RegisterFaceRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Data registrasi wajah tidak valid (minimal 1 gambar, maksimal 5)", err.Error())
		return
	}
	actorID := middleware.GetAuthUserID(c)
	actorRole := middleware.GetAuthRole(c)
	res, err := h.faceService.Register(c.Request.Context(), actorID, actorRole, req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.Created(c, "Data wajah berhasil didaftarkan dan dienkripsi", res)
}

func (h *FaceHandler) Status(c *gin.Context) {
	targetID := middleware.GetAuthUserID(c)
	if qID := c.Query("user_id"); qID != "" && middleware.GetAuthRole(c) == "admin" {
		if parsed, err := strconv.ParseUint(qID, 10, 64); err == nil && parsed > 0 {
			targetID = parsed
		}
	}
	res, err := h.faceService.Status(c.Request.Context(), targetID)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Status registrasi wajah dimuat", res)
}
