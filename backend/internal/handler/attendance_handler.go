package handler

import (
	"fmt"
	"net/http"
	"strconv"
	"time"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/middleware"
	"face-attendance-backend/internal/service"
	"face-attendance-backend/pkg/response"

	"github.com/gin-gonic/gin"
)

type AttendanceHandler struct {
	attService *service.AttendanceService
}

func NewAttendanceHandler(attService *service.AttendanceService) *AttendanceHandler {
	return &AttendanceHandler{attService: attService}
}

func (h *AttendanceHandler) CheckIn(c *gin.Context) {
	var req dto.CheckInRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Gambar wajah diperlukan untuk absensi", err.Error())
		return
	}
	actorID := middleware.GetAuthUserID(c)
	actorRole := middleware.GetAuthRole(c)
	res, err := h.attService.CheckIn(c.Request.Context(), actorID, actorRole, req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.Created(c, fmt.Sprintf("Absensi berhasil untuk %s", res.RecognizedUser.FullName), res)
}

func (h *AttendanceHandler) CheckOut(c *gin.Context) {
	var req dto.CheckInRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		response.Fail(c, http.StatusBadRequest, "VALIDATION_ERROR", "Gambar wajah diperlukan untuk absensi pulang", err.Error())
		return
	}
	actorID := middleware.GetAuthUserID(c)
	actorRole := middleware.GetAuthRole(c)
	res, err := h.attService.CheckOut(c.Request.Context(), actorID, actorRole, req, c.ClientIP(), c.Request.UserAgent())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, fmt.Sprintf("Absensi pulang tercatat untuk %s", res.RecognizedUser.FullName), res)
}

func (h *AttendanceHandler) List(c *gin.Context) {
	filter := h.buildFilter(c)
	items, meta, err := h.attService.List(c.Request.Context(), filter)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OKWithMeta(c, "Riwayat absensi dimuat", items, meta)
}

func (h *AttendanceHandler) AdminDashboard(c *gin.Context) {
	res, err := h.attService.AdminDashboard(c.Request.Context())
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Data dashboard admin dimuat", res)
}

func (h *AttendanceHandler) UserDashboard(c *gin.Context) {
	userID := middleware.GetAuthUserID(c)
	res, err := h.attService.UserDashboard(c.Request.Context(), userID)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Data dashboard pengguna dimuat", res)
}

func (h *AttendanceHandler) MonthlyReport(c *gin.Context) {
	now := time.Now()
	year, _ := strconv.Atoi(c.DefaultQuery("year", strconv.Itoa(now.Year())))
	month, _ := strconv.Atoi(c.DefaultQuery("month", strconv.Itoa(int(now.Month()))))

	res, err := h.attService.MonthlyReport(c.Request.Context(), year, month)
	if err != nil {
		_ = c.Error(err)
		return
	}
	response.OK(c, "Rekap absensi bulanan dimuat", res)
}

func (h *AttendanceHandler) ExportCSV(c *gin.Context) {
	filter := h.buildFilter(c)
	data, err := h.attService.ExportCSV(c.Request.Context(), filter)
	if err != nil {
		_ = c.Error(err)
		return
	}
	filename := fmt.Sprintf("attendance_export_%s.csv", time.Now().Format("20060102_150405"))
	c.Header("Content-Disposition", fmt.Sprintf(`attachment; filename="%s"`, filename))
	c.Data(http.StatusOK, "text/csv; charset=utf-8", data)
}

func (h *AttendanceHandler) ExportExcel(c *gin.Context) {
	filter := h.buildFilter(c)
	data, err := h.attService.ExportExcel(c.Request.Context(), filter)
	if err != nil {
		_ = c.Error(err)
		return
	}
	filename := fmt.Sprintf("attendance_export_%s.xlsx", time.Now().Format("20060102_150405"))
	c.Header("Content-Disposition", fmt.Sprintf(`attachment; filename="%s"`, filename))
	c.Data(http.StatusOK, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", data)
}

func (h *AttendanceHandler) buildFilter(c *gin.Context) dto.AttendanceFilter {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "20"))
	filter := dto.AttendanceFilter{
		StartDate: c.Query("start_date"),
		EndDate:   c.Query("end_date"),
		Search:    c.Query("search"),
		Status:    c.Query("status"),
		Page:      page,
		Limit:     limit,
	}

	role := middleware.GetAuthRole(c)
	if role != "admin" {
		uid := middleware.GetAuthUserID(c)
		filter.UserID = &uid
	} else if uidStr := c.Query("user_id"); uidStr != "" {
		if parsed, err := strconv.ParseUint(uidStr, 10, 64); err == nil && parsed > 0 {
			filter.UserID = &parsed
		}
	}
	return filter
}
