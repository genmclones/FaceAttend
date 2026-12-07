package service

import (
	"context"
	"fmt"
	"net/http"
	"strconv"
	"time"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/model"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/response"
)

type SettingService struct {
	repo    *repository.SettingRepository
	logRepo *repository.ActivityLogRepository
}

func NewSettingService(repo *repository.SettingRepository, logRepo *repository.ActivityLogRepository) *SettingService {
	return &SettingService{repo: repo, logRepo: logRepo}
}

func DefaultSettings() dto.SystemSettingsDTO {
	return dto.SystemSettingsDTO{
		RecognitionTolerance:      0.45,
		MaxFacesPerPerson:         5,
		AttendanceCooldownMinutes: 30,
		ImageQualityThreshold:     0.60,
		LivenessEnabled:           true,
		LivenessThreshold:         0.50,
		WorkStartTime:             "08:00",
		LateGraceMinutes:          15,
		AllowSelfRegistration:     true,
		AllowKioskMode:            true,
	}
}

func (s *SettingService) Get(ctx context.Context) (dto.SystemSettingsDTO, error) {
	cfg := DefaultSettings()
	m, err := s.repo.GetMap(ctx)
	if err != nil {
		return cfg, err
	}
	if v, ok := m["recognition_tolerance"]; ok {
		if f, err := strconv.ParseFloat(v, 64); err == nil {
			cfg.RecognitionTolerance = f
		}
	}
	if v, ok := m["max_faces_per_person"]; ok {
		if n, err := strconv.Atoi(v); err == nil {
			cfg.MaxFacesPerPerson = n
		}
	}
	if v, ok := m["attendance_cooldown_minutes"]; ok {
		if n, err := strconv.Atoi(v); err == nil {
			cfg.AttendanceCooldownMinutes = n
		}
	}
	if v, ok := m["image_quality_threshold"]; ok {
		if f, err := strconv.ParseFloat(v, 64); err == nil {
			cfg.ImageQualityThreshold = f
		}
	}
	if v, ok := m["liveness_enabled"]; ok {
		if b, err := strconv.ParseBool(v); err == nil {
			cfg.LivenessEnabled = b
		}
	}
	if v, ok := m["liveness_threshold"]; ok {
		if f, err := strconv.ParseFloat(v, 64); err == nil {
			cfg.LivenessThreshold = f
		}
	}
	if v, ok := m["work_start_time"]; ok && len(v) == 5 {
		cfg.WorkStartTime = v
	}
	if v, ok := m["late_grace_minutes"]; ok {
		if n, err := strconv.Atoi(v); err == nil {
			cfg.LateGraceMinutes = n
		}
	}
	if v, ok := m["allow_self_registration"]; ok {
		if b, err := strconv.ParseBool(v); err == nil {
			cfg.AllowSelfRegistration = b
		}
	}
	if v, ok := m["allow_kiosk_mode"]; ok {
		if b, err := strconv.ParseBool(v); err == nil {
			cfg.AllowKioskMode = b
		}
	}
	return cfg, nil
}

func (s *SettingService) Update(ctx context.Context, adminID uint64, req dto.SystemSettingsDTO, ip, ua string) (dto.SystemSettingsDTO, error) {
	if _, err := time.Parse("15:04", req.WorkStartTime); err != nil {
		return dto.SystemSettingsDTO{}, response.NewAppError(http.StatusBadRequest, "INVALID_TIME", "work_start_time harus berformat HH:MM (contoh: 08:00)")
	}

	items := []model.Setting{
		{SettingKey: "recognition_tolerance", SettingValue: fmt.Sprintf("%.2f", req.RecognitionTolerance), ValueType: "number", UpdatedBy: &adminID},
		{SettingKey: "max_faces_per_person", SettingValue: strconv.Itoa(req.MaxFacesPerPerson), ValueType: "number", UpdatedBy: &adminID},
		{SettingKey: "attendance_cooldown_minutes", SettingValue: strconv.Itoa(req.AttendanceCooldownMinutes), ValueType: "number", UpdatedBy: &adminID},
		{SettingKey: "image_quality_threshold", SettingValue: fmt.Sprintf("%.2f", req.ImageQualityThreshold), ValueType: "number", UpdatedBy: &adminID},
		{SettingKey: "liveness_enabled", SettingValue: strconv.FormatBool(req.LivenessEnabled), ValueType: "boolean", UpdatedBy: &adminID},
		{SettingKey: "liveness_threshold", SettingValue: fmt.Sprintf("%.2f", req.LivenessThreshold), ValueType: "number", UpdatedBy: &adminID},
		{SettingKey: "work_start_time", SettingValue: req.WorkStartTime, ValueType: "time", UpdatedBy: &adminID},
		{SettingKey: "late_grace_minutes", SettingValue: strconv.Itoa(req.LateGraceMinutes), ValueType: "number", UpdatedBy: &adminID},
		{SettingKey: "allow_self_registration", SettingValue: strconv.FormatBool(req.AllowSelfRegistration), ValueType: "boolean", UpdatedBy: &adminID},
		{SettingKey: "allow_kiosk_mode", SettingValue: strconv.FormatBool(req.AllowKioskMode), ValueType: "boolean", UpdatedBy: &adminID},
	}

	if err := s.repo.UpsertMany(ctx, items); err != nil {
		return dto.SystemSettingsDTO{}, err
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &adminID,
		Action:     "settings.update",
		EntityType: "settings",
		Details:    fmt.Sprintf("Updated settings (tolerance=%.2f, liveness=%v, work_start=%s)", req.RecognitionTolerance, req.LivenessEnabled, req.WorkStartTime),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	return s.Get(ctx)
}

func (s *SettingService) ListActivityLogs(ctx context.Context, action, status string, page, limit int) ([]dto.ActivityLogItem, dto.PaginationMeta, error) {
	logs, total, err := s.logRepo.List(ctx, action, status, page, limit)
	if err != nil {
		return nil, dto.PaginationMeta{}, err
	}
	items := make([]dto.ActivityLogItem, 0, len(logs))
	for _, l := range logs {
		uname := "system"
		if l.User != nil {
			uname = l.User.Username
		}
		items = append(items, dto.ActivityLogItem{
			ID:         l.ID,
			UserID:     l.UserID,
			Username:   uname,
			Action:     l.Action,
			EntityType: l.EntityType,
			EntityID:   l.EntityID,
			Details:    l.Details,
			IPAddress:  l.IPAddress,
			Status:     l.Status,
			CreatedAt:  l.CreatedAt,
		})
	}
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 20
	}
	totalPages := int((total + int64(limit) - 1) / int64(limit))
	return items, dto.PaginationMeta{Page: page, Limit: limit, Total: total, TotalPages: totalPages}, nil
}
