package service

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"strconv"
	"strings"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/model"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/password"
	"face-attendance-backend/pkg/response"

	"gorm.io/gorm"
)

type UserService struct {
	db       *gorm.DB
	userRepo *repository.UserRepository
	faceRepo *repository.FaceRepository
	attRepo  *repository.AttendanceRepository
	logRepo  *repository.ActivityLogRepository
}

func NewUserService(
	db *gorm.DB,
	userRepo *repository.UserRepository,
	faceRepo *repository.FaceRepository,
	attRepo *repository.AttendanceRepository,
	logRepo *repository.ActivityLogRepository,
) *UserService {
	return &UserService{
		db:       db,
		userRepo: userRepo,
		faceRepo: faceRepo,
		attRepo:  attRepo,
		logRepo:  logRepo,
	}
}

func (s *UserService) List(ctx context.Context, filter dto.UserFilter) ([]dto.UserResponse, dto.PaginationMeta, error) {
	users, total, err := s.userRepo.List(ctx, filter)
	if err != nil {
		return nil, dto.PaginationMeta{}, err
	}
	ids := make([]uint64, len(users))
	for i, u := range users {
		ids[i] = u.ID
	}
	faceCounts, _ := s.faceRepo.CountByUserIDs(ctx, ids)
	attCounts, _ := s.attRepo.CountByUserIDs(ctx, ids)

	items := make([]dto.UserResponse, 0, len(users))
	for _, u := range users {
		items = append(items, mapUserToDTO(u, faceCounts[u.ID], attCounts[u.ID]))
	}

	page := filter.Page
	if page < 1 {
		page = 1
	}
	limit := filter.Limit
	if limit < 1 {
		limit = 20
	}
	totalPages := int((total + int64(limit) - 1) / int64(limit))
	return items, dto.PaginationMeta{Page: page, Limit: limit, Total: total, TotalPages: totalPages}, nil
}

func (s *UserService) GetByID(ctx context.Context, id uint64) (*dto.UserResponse, error) {
	user, err := s.userRepo.FindByID(ctx, id)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
		}
		return nil, err
	}
	faceCount, _ := s.faceRepo.CountByUserID(ctx, id)
	attMap, _ := s.attRepo.CountByUserIDs(ctx, []uint64{id})
	res := mapUserToDTO(*user, faceCount, attMap[id])
	return &res, nil
}

func (s *UserService) Create(ctx context.Context, adminID uint64, req dto.CreateUserRequest, ip, ua string) (*dto.UserResponse, error) {
	username := strings.TrimSpace(req.Username)
	nim := strings.TrimSpace(req.NIM)

	if exists, err := s.userRepo.ExistsByUsername(ctx, username, 0); err != nil {
		return nil, err
	} else if exists {
		return nil, response.NewAppError(http.StatusConflict, "USERNAME_TAKEN", "Username sudah digunakan")
	}

	if exists, err := s.userRepo.ExistsByNIM(ctx, nim, 0); err != nil {
		return nil, err
	} else if exists {
		return nil, response.NewAppError(http.StatusConflict, "NIM_TAKEN", "NIM sudah terdaftar")
	}

	role, err := s.userRepo.FindRoleByName(ctx, req.Role)
	if err != nil {
		return nil, response.NewAppError(http.StatusBadRequest, "INVALID_ROLE", "Role tidak valid")
	}

	hash, err := password.Hash(req.Password)
	if err != nil {
		return nil, response.NewAppError(http.StatusBadRequest, "INVALID_PASSWORD", err.Error())
	}

	isActive := true
	if req.IsActive != nil {
		isActive = *req.IsActive
	}

	user := &model.User{
		RoleID:            role.ID,
		Username:          username,
		NIM:               nim,
		FullName:          strings.TrimSpace(req.FullName),
		Email:             strings.TrimSpace(req.Email),
		Department:        strings.TrimSpace(req.Department),
		Phone:             strings.TrimSpace(req.Phone),
		PasswordHash:      hash,
		IsActive:          isActive,
		HasRegisteredFace: false,
	}

	if err := s.userRepo.Create(ctx, user); err != nil {
		return nil, err
	}
	user.Role = *role

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &adminID,
		Action:     "user.create",
		EntityType: "user",
		EntityID:   strconv.FormatUint(user.ID, 10),
		Details:    fmt.Sprintf("Created user %s (%s) with role %s", user.Username, user.NIM, role.Name),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	res := mapUserToDTO(*user, 0, 0)
	return &res, nil
}

func (s *UserService) Update(ctx context.Context, adminID, targetID uint64, req dto.UpdateUserRequest, ip, ua string) (*dto.UserResponse, error) {
	user, err := s.userRepo.FindByID(ctx, targetID)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
		}
		return nil, err
	}

	nim := strings.TrimSpace(req.NIM)
	if exists, err := s.userRepo.ExistsByNIM(ctx, nim, targetID); err != nil {
		return nil, err
	} else if exists {
		return nil, response.NewAppError(http.StatusConflict, "NIM_TAKEN", "NIM sudah digunakan pengguna lain")
	}

	role, err := s.userRepo.FindRoleByName(ctx, req.Role)
	if err != nil {
		return nil, response.NewAppError(http.StatusBadRequest, "INVALID_ROLE", "Role tidak valid")
	}

	if user.Role.Name == "admin" && role.Name != "admin" {
		if targetID == adminID {
			return nil, response.NewAppError(http.StatusBadRequest, "SELF_DEMOTE_FORBIDDEN", "Tidak dapat menurunkan role akun Anda sendiri")
		}
		adminCount, _ := s.userRepo.CountAdmins(ctx)
		if adminCount <= 1 {
			return nil, response.NewAppError(http.StatusBadRequest, "LAST_ADMIN", "Tidak dapat mengubah role admin aktif terakhir")
		}
	}

	user.RoleID = role.ID
	user.Role = *role
	user.NIM = nim
	user.FullName = strings.TrimSpace(req.FullName)
	user.Email = strings.TrimSpace(req.Email)
	user.Department = strings.TrimSpace(req.Department)
	user.Phone = strings.TrimSpace(req.Phone)

	if req.IsActive != nil {
		if targetID == adminID && !*req.IsActive {
			return nil, response.NewAppError(http.StatusBadRequest, "SELF_DEACTIVATE", "Tidak dapat menonaktifkan akun Anda sendiri")
		}
		user.IsActive = *req.IsActive
	}

	if req.Password != "" {
		hash, err := password.Hash(req.Password)
		if err != nil {
			return nil, response.NewAppError(http.StatusBadRequest, "INVALID_PASSWORD", err.Error())
		}
		user.PasswordHash = hash
	}

	if err := s.userRepo.Update(ctx, user); err != nil {
		return nil, err
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &adminID,
		Action:     "user.update",
		EntityType: "user",
		EntityID:   strconv.FormatUint(user.ID, 10),
		Details:    fmt.Sprintf("Updated user %s (%s)", user.Username, user.FullName),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	faceCount, _ := s.faceRepo.CountByUserID(ctx, user.ID)
	attMap, _ := s.attRepo.CountByUserIDs(ctx, []uint64{user.ID})
	res := mapUserToDTO(*user, faceCount, attMap[user.ID])
	return &res, nil
}

func (s *UserService) ToggleStatus(ctx context.Context, adminID, targetID uint64, ip, ua string) (*dto.UserResponse, error) {
	if adminID == targetID {
		return nil, response.NewAppError(http.StatusBadRequest, "SELF_DEACTIVATE", "Tidak dapat menonaktifkan akun Anda sendiri")
	}

	user, err := s.userRepo.FindByID(ctx, targetID)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
		}
		return nil, err
	}

	if user.Role.Name == "admin" && user.IsActive {
		adminCount, _ := s.userRepo.CountAdmins(ctx)
		if adminCount <= 1 {
			return nil, response.NewAppError(http.StatusBadRequest, "LAST_ADMIN", "Tidak dapat menonaktifkan admin aktif terakhir")
		}
	}

	user.IsActive = !user.IsActive
	if err := s.userRepo.Update(ctx, user); err != nil {
		return nil, err
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &adminID,
		Action:     "user.toggle_status",
		EntityType: "user",
		EntityID:   strconv.FormatUint(user.ID, 10),
		Details:    fmt.Sprintf("Toggled user %s active=%v", user.Username, user.IsActive),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	faceCount, _ := s.faceRepo.CountByUserID(ctx, user.ID)
	attMap, _ := s.attRepo.CountByUserIDs(ctx, []uint64{user.ID})
	res := mapUserToDTO(*user, faceCount, attMap[user.ID])
	return &res, nil
}

func (s *UserService) Delete(ctx context.Context, adminID, targetID uint64, ip, ua string) error {
	if adminID == targetID {
		return response.NewAppError(http.StatusBadRequest, "SELF_DELETE", "Tidak dapat menghapus akun Anda sendiri")
	}

	user, err := s.userRepo.FindByID(ctx, targetID)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
		}
		return err
	}

	if user.Role.Name == "admin" {
		return response.NewAppError(http.StatusBadRequest, "DELETE_ADMIN_FORBIDDEN", "Akun admin tidak dapat dihapus langsung")
	}

	err = s.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := s.faceRepo.WithTx(tx).DeleteByUserID(ctx, targetID); err != nil {
			return err
		}
		if err := s.userRepo.WithTx(tx).Delete(ctx, targetID); err != nil {
			return err
		}
		return nil
	})
	if err != nil {
		return err
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &adminID,
		Action:     "user.delete",
		EntityType: "user",
		EntityID:   strconv.FormatUint(targetID, 10),
		Details:    fmt.Sprintf("Deleted user %s (%s) and biometric encodings", user.Username, user.NIM),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})
	return nil
}

func (s *UserService) ResetFaces(ctx context.Context, adminID, targetID uint64, ip, ua string) error {
	user, err := s.userRepo.FindByID(ctx, targetID)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
		}
		return err
	}

	err = s.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if err := s.faceRepo.WithTx(tx).DeleteByUserID(ctx, targetID); err != nil {
			return err
		}
		return s.userRepo.WithTx(tx).UpdateHasRegisteredFace(ctx, targetID, false)
	})
	if err != nil {
		return err
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &adminID,
		Action:     "face.reset",
		EntityType: "user",
		EntityID:   strconv.FormatUint(targetID, 10),
		Details:    fmt.Sprintf("Reset face encodings for %s (%s)", user.Username, user.NIM),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})
	return nil
}
