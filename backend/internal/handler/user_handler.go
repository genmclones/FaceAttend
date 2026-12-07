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

type UserHandler struct {
	userService *service.UserService
	attService  *service.AttendanceService
	faceService *service.FaceService
}

func NewUserHandler(userService *service.UserService, attService *service.AttendanceService, faceService *service.FaceService) *UserHandler {
	return &UserHandler{userService: userService, attService: attService, faceService: faceService}
}

func (h *UserHandler) List(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "20"))
	filter := dto.UserFilter{
		Search: c.Query("search"),
		Role:   c.Query("role"),
		Page:   page,
		Limit:  limit,
	}
	if v := c.Query("is_active"); v != "" {
		if b, err := strconv.ParseBool(v); err == nil {
			filter.IsActive = &b
		}
	}
	if v := c.Query("has_registered_face"); v != "" {
		if b, err := strconv.ParseBool(v); err == nil {
			filter.HasRegisteredFace = &b
		}
	}

	items, meta, err := h.userService.List(c.Request.Context(), filter)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OKWithMeta(c, "Daftar pengguna dimuat", items, meta)
}

func (h *UserHandler) GetByID(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		response.Fail(c, http.StatusBadRequest, "INVALID_ID", "ID pengguna tidak valid")
		return
	}
	user, err := h.userService.GetByID(c.Request.Context(), id)
	if err != nil {
		_ = c.Error(err)
		return
	}
	faceStatus, _ := h.faceService.Status(c.Request.Context(), id)
	response.OK(c, "Detail pengguna dimuat", gin.H{
		"user":        user,
		"face_status": faceStatus,
	})
}

func (h *UserHandler) Create(c *gin.Context) {
	var req dto.CreateUserRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Data pengguna tidak valid", err.Error())
		return
	}
	adminID := middleware.GetAuthUserID(c)
	user, err := h.userService.Create(c.Request.Context(), adminID, req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.Created(c, "Pengguna baru berhasil ditambahkan", user)
}

func (h *UserHandler) Update(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		response.Fail(c, http.StatusBadRequest, "INVALID_ID", "ID pengguna tidak valid")
		return
	}
	var req dto.UpdateUserRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Data pembaruan tidak valid", err.Error())
		return
	}
	adminID := middleware.GetAuthUserID(c)
	user, err := h.userService.Update(c.Request.Context(), adminID, id, req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Data pengguna berhasil diperbarui", user)
}

func (h *UserHandler) ToggleStatus(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		response.Fail(c, http.StatusBadRequest, "INVALID_ID", "ID pengguna tidak valid")
		return
	}
	adminID := middleware.GetAuthUserID(c)
	user, err := h.userService.ToggleStatus(c.Request.Context(), adminID, id, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Status pengguna berhasil diubah", user)
}

func (h *UserHandler) Delete(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		response.Fail(c, http.StatusBadRequest, "INVALID_ID", "ID pengguna tidak valid")
		return
	}
	adminID := middleware.GetAuthUserID(c)
	if err := h.userService.Delete(c.Request.Context(), adminID, id, c.ClientIP(), c.Request.UserAgent()); err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Pengguna berhasil dihapus", nil)
}

func (h *UserHandler) ResetFaces(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		response.Fail(c, http.StatusBadRequest, "INVALID_ID", "ID pengguna tidak valid")
		return
	}
	adminID := middleware.GetAuthUserID(c)
	if err := h.userService.ResetFaces(c.Request.Context(), adminID, id, c.ClientIP(), c.Request.UserAgent()); err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Data wajah pengguna telah direset. Pengguna dapat melakukan registrasi ulang.", nil)
}

func (h *UserHandler) UserAttendances(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		response.Fail(c, http.StatusBadRequest, "INVALID_ID", "ID pengguna tidak valid")
		return
	}
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "20"))
	items, meta, err := h.attService.List(c.Request.Context(), dto.AttendanceFilter{
		UserID:    &id,
		StartDate: c.Query("start_date"),
		EndDate:   c.Query("end_date"),
		Status:    c.Query("status"),
		Page:      page,
		Limit:     limit,
	})
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OKWithMeta(c, "Riwayat absensi pengguna dimuat", items, meta)
}
