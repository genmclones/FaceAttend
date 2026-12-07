package repository

import (
	"context"

	"face-attendance-backend/internal/model"

	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

type SettingRepository struct {
	db *gorm.DB
}

func NewSettingRepository(db *gorm.DB) *SettingRepository {
	return &SettingRepository{db: db}
}

func (r *SettingRepository) GetAll(ctx context.Context) ([]model.Setting, error) {
	var settings []model.Setting
	err := r.db.WithContext(ctx).Order("setting_key ASC").Find(&settings).Error
	return settings, err
}

func (r *SettingRepository) GetMap(ctx context.Context) (map[string]string, error) {
	list, err := r.GetAll(ctx)
	if err != nil {
		return nil, err
	}
	res := make(map[string]string, len(list))
	for _, s := range list {
		res[s.SettingKey] = s.SettingValue
	}
	return res, nil
}

func (r *SettingRepository) UpsertMany(ctx context.Context, settings []model.Setting) error {
	if len(settings) == 0 {
		return nil
	}
	return r.db.WithContext(ctx).Clauses(clause.OnConflict{
		Columns:   []clause.Column{{Name: "setting_key"}},
		DoUpdates: clause.AssignmentColumns([]string{"setting_value", "updated_by", "updated_at"}),
	}).Create(&settings).Error
}
