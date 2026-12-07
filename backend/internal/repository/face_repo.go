package repository

import (
	"context"

	"face-attendance-backend/internal/model"

	"gorm.io/gorm"
)

type FaceRepository struct {
	db *gorm.DB
}

func NewFaceRepository(db *gorm.DB) *FaceRepository {
	return &FaceRepository{db: db}
}

func (r *FaceRepository) WithTx(tx *gorm.DB) *FaceRepository {
	return &FaceRepository{db: tx}
}

func (r *FaceRepository) CreateBatch(ctx context.Context, encodings []model.FaceEncoding) error {
	if len(encodings) == 0 {
		return nil
	}
	return r.db.WithContext(ctx).Create(&encodings).Error
}

func (r *FaceRepository) ListByUserID(ctx context.Context, userID uint64) ([]model.FaceEncoding, error) {
	var items []model.FaceEncoding
	err := r.db.WithContext(ctx).
		Where("user_id = ? AND is_active = ?", userID, true).
		Order("created_at ASC").
		Find(&items).Error
	return items, err
}

func (r *FaceRepository) CountByUserID(ctx context.Context, userID uint64) (int64, error) {
	var count int64
	err := r.db.WithContext(ctx).Model(&model.FaceEncoding{}).
		Where("user_id = ? AND is_active = ?", userID, true).
		Count(&count).Error
	return count, err
}

func (r *FaceRepository) CountByUserIDs(ctx context.Context, userIDs []uint64) (map[uint64]int64, error) {
	result := make(map[uint64]int64)
	if len(userIDs) == 0 {
		return result, nil
	}
	type row struct {
		UserID uint64
		Cnt    int64
	}
	var rows []row
	err := r.db.WithContext(ctx).Model(&model.FaceEncoding{}).
		Select("user_id, COUNT(*) as cnt").
		Where("user_id IN ? AND is_active = ?", userIDs, true).
		Group("user_id").
		Scan(&rows).Error
	if err != nil {
		return nil, err
	}
	for _, item := range rows {
		result[item.UserID] = item.Cnt
	}
	return result, nil
}

func (r *FaceRepository) ListAllActive(ctx context.Context) ([]model.FaceEncoding, error) {
	var items []model.FaceEncoding
	err := r.db.WithContext(ctx).
		Joins("JOIN users ON users.id = face_encodings.user_id").
		Where("face_encodings.is_active = ? AND users.is_active = ? AND users.deleted_at IS NULL", true, true).
		Preload("User").
		Preload("User.Role").
		Find(&items).Error
	return items, err
}

func (r *FaceRepository) DeleteByUserID(ctx context.Context, userID uint64) error {
	return r.db.WithContext(ctx).Where("user_id = ?", userID).Delete(&model.FaceEncoding{}).Error
}
