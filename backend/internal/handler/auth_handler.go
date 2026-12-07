package handler

import (
	"net/http"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/middleware"
	"face-attendance-backend/internal/service"
	"face-attendance-backend/pkg/response"

	"github.com/gin-gonic/gin"
)

type AuthHandler struct {
	authService *service.AuthService
}

func NewAuthHandler(authService *service.AuthService) *AuthHandler {
	return &AuthHandler{authService: authService}
}

func (h *AuthHandler) Login(c *gin.Context) {
	var req dto.LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Data login tidak valid", err.Error())
		return
	}
	res, err := h.authService.Login(c.Request.Context(), req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Login berhasil", res)
}

func (h *AuthHandler) FaceDetect(c *gin.Context) {
	var req dto.DetectFaceRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Gambar tidak valid", err.Error())
		return
	}
	res, err := h.authService.FaceDetect(c.Request.Context(), req.Image)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Deteksi wajah selesai", res)
}

func (h *AuthHandler) FaceLogin(c *gin.Context) {
	var req dto.FaceLoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Gambar wajah diperlukan untuk login", err.Error())
		return
	}
	res, err := h.authService.FaceLogin(c.Request.Context(), req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Login dengan wajah berhasil", res)
}

func (h *AuthHandler) Register(c *gin.Context) {
	var req dto.RegisterRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Data registrasi tidak valid", err.Error())
		return
	}
	res, err := h.authService.Register(c.Request.Context(), req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.Created(c, "Registrasi berhasil! Silakan login dan daftarkan wajah Anda.", res)
}

func (h *AuthHandler) Logout(c *gin.Context) {
	claims := middleware.GetAuthClaims(c)
	if err := h.authService.Logout(c.Request.Context(), claims, c.ClientIP(), c.Request.UserAgent()); err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Logout berhasil", nil)
}

func (h *AuthHandler) Me(c *gin.Context) {
	userID := middleware.GetAuthUserID(c)
	res, err := h.authService.Me(c.Request.Context(), userID)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Profil berhasil dimuat", res)
}

func (h *AuthHandler) UpdateProfile(c *gin.Context) {
	var req dto.UpdateProfileRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Data profil tidak valid", err.Error())
		return
	}
	userID := middleware.GetAuthUserID(c)
	res, err := h.authService.UpdateProfile(c.Request.Context(), userID, req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Profil berhasil diperbarui", res)
}

func (h *AuthHandler) ChangePassword(c *gin.Context) {
	var req dto.ChangePasswordRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Data perubahan password tidak valid", err.Error())
		return
	}
	userID := middleware.GetAuthUserID(c)
	if err := h.authService.ChangePassword(c.Request.Context(), userID, req, c.ClientIP(), c.Request.UserAgent()); err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Password berhasil diubah", nil)
}
