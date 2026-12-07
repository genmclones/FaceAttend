package repository

import (
	"context"
	"strings"
	"time"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/model"

	"gorm.io/gorm"
)

type AttendanceRepository struct {
	db *gorm.DB
}

func NewAttendanceRepository(db *gorm.DB) *AttendanceRepository {
	return &AttendanceRepository{db: db}
}

func (r *AttendanceRepository) WithTx(tx *gorm.DB) *AttendanceRepository {
	return &AttendanceRepository{db: tx}
}

func (r *AttendanceRepository) Create(ctx context.Context, att *model.Attendance) error {
	return r.db.WithContext(ctx).Create(att).Error
}

func (r *AttendanceRepository) Update(ctx context.Context, att *model.Attendance) error {
	return r.db.WithContext(ctx).Save(att).Error
}

func (r *AttendanceRepository) FindByUserAndDate(ctx context.Context, userID uint64, dateStr string) (*model.Attendance, error) {
	var att model.Attendance
	err := r.db.WithContext(ctx).Preload("User").
		Where("user_id = ? AND attendance_date = ?", userID, dateStr).
		First(&att).Error
	if err != nil {
		return nil, err
	}
	return &att, nil
}

func (r *AttendanceRepository) FindLatestByUser(ctx context.Context, userID uint64) (*model.Attendance, error) {
	var att model.Attendance
	err := r.db.WithContext(ctx).
		Where("user_id = ?", userID).
		Order("check_in_time DESC").
		First(&att).Error
	if err != nil {
		return nil, err
	}
	return &att, nil
}

func (r *AttendanceRepository) List(ctx context.Context, filter dto.AttendanceFilter) ([]model.Attendance, int64, error) {
	q := r.db.WithContext(ctx).Model(&model.Attendance{}).
		Joins("JOIN users ON users.id = attendances.user_id").
		Preload("User")

	if filter.UserID != nil && *filter.UserID > 0 {
		q = q.Where("attendances.user_id = ?", *filter.UserID)
	}
	if filter.StartDate != "" {
		q = q.Where("attendances.attendance_date >= ?", filter.StartDate)
	}
	if filter.EndDate != "" {
		q = q.Where("attendances.attendance_date <= ?", filter.EndDate)
	}
	if filter.Status != "" {
		q = q.Where("attendances.status = ?", filter.Status)
	}
	if s := strings.TrimSpace(filter.Search); s != "" {
		like := "%" + s + "%"
		q = q.Where("users.full_name LIKE ? OR users.nim LIKE ? OR users.username LIKE ? OR users.department LIKE ?", like, like, like, like)
	}

	var total int64
	if err := q.Count(&total).Error; err != nil {
		return nil, 0, err
	}

	page := filter.Page
	if page < 1 {
		page = 1
	}
	limit := filter.Limit
	if limit < 1 || limit > 5000 {
		limit = 20
	}

	var rows []model.Attendance
	err := q.Order("attendances.attendance_date DESC, attendances.check_in_time DESC").
		Offset((page - 1) * limit).
		Limit(limit).
		Find(&rows).Error
	return rows, total, err
}

func (r *AttendanceRepository) ListAllFiltered(ctx context.Context, filter dto.AttendanceFilter) ([]model.Attendance, error) {
	filter.Page = 1
	filter.Limit = 5000
	rows, _, err := r.List(ctx, filter)
	return rows, err
}

func (r *AttendanceRepository) CountByUserIDs(ctx context.Context, userIDs []uint64) (map[uint64]int64, error) {
	res := make(map[uint64]int64)
	if len(userIDs) == 0 {
		return res, nil
	}
	type row struct {
		UserID uint64
		Cnt    int64
	}
	var rows []row
	err := r.db.WithContext(ctx).Model(&model.Attendance{}).
		Select("user_id, COUNT(*) as cnt").
		Where("user_id IN ?", userIDs).
		Group("user_id").
		Scan(&rows).Error
	if err != nil {
		return nil, err
	}
	for _, r := range rows {
		res[r.UserID] = r.Cnt
	}
	return res, nil
}

func (r *AttendanceRepository) TodayStats(ctx context.Context, todayStr string) (total int64, present int64, late int64, err error) {
	type row struct {
		Status string
		Cnt    int64
	}
	var rows []row
	err = r.db.WithContext(ctx).Model(&model.Attendance{}).
		Select("status, COUNT(*) as cnt").
		Where("attendance_date = ?", todayStr).
		Group("status").
		Scan(&rows).Error
	if err != nil {
		return
	}
	for _, item := range rows {
		total += item.Cnt
		switch item.Status {
		case "present":
			present += item.Cnt
		case "late":
			late += item.Cnt
		}
	}
	return
}

func (r *AttendanceRepository) DailySeries(ctx context.Context, startDate, endDate time.Time, userID *uint64) ([]dto.DailyChartPoint, error) {
	type row struct {
		AttDate string
		Status  string
		Cnt     int64
	}
	q := r.db.WithContext(ctx).Model(&model.Attendance{}).
		Select("DATE_FORMAT(attendance_date, '%Y-%m-%d') as att_date, status, COUNT(*) as cnt").
		Where("attendance_date >= ? AND attendance_date <= ?", startDate.Format("2006-01-02"), endDate.Format("2006-01-02"))
	if userID != nil && *userID > 0 {
		q = q.Where("user_id = ?", *userID)
	}
	var rows []row
	if err := q.Group("att_date, status").Scan(&rows).Error; err != nil {
		return nil, err
	}

	presentMap := make(map[string]int64)
	lateMap := make(map[string]int64)
	totalMap := make(map[string]int64)
	for _, r := range rows {
		totalMap[r.AttDate] += r.Cnt
		if r.Status == "present" {
			presentMap[r.AttDate] += r.Cnt
		} else if r.Status == "late" {
			lateMap[r.AttDate] += r.Cnt
		}
	}

	var series []dto.DailyChartPoint
	for d := startDate; !d.After(endDate); d = d.AddDate(0, 0, 1) {
		key := d.Format("2006-01-02")
		series = append(series, dto.DailyChartPoint{
			Date:    key,
			Label:   d.Format("02 Jan"),
			Present: presentMap[key],
			Late:    lateMap[key],
			Total:   totalMap[key],
		})
	}
	return series, nil
}

func (r *AttendanceRepository) Recent(ctx context.Context, limit int, userID *uint64) ([]model.Attendance, error) {
	if limit <= 0 {
		limit = 10
	}
	q := r.db.WithContext(ctx).Preload("User").Order("check_in_time DESC").Limit(limit)
	if userID != nil && *userID > 0 {
		q = q.Where("user_id = ?", *userID)
	}
	var rows []model.Attendance
	err := q.Find(&rows).Error
	return rows, err
}

func (r *AttendanceRepository) MonthlyStatsByUser(ctx context.Context, userID uint64, startDate, endDate string) (present int64, late int64, total int64, allTime int64, err error) {
	type row struct {
		Status string
		Cnt    int64
	}
	var rows []row
	err = r.db.WithContext(ctx).Model(&model.Attendance{}).
		Select("status, COUNT(*) as cnt").
		Where("user_id = ? AND attendance_date >= ? AND attendance_date <= ?", userID, startDate, endDate).
		Group("status").
		Scan(&rows).Error
	if err != nil {
		return
	}
	for _, item := range rows {
		total += item.Cnt
		if item.Status == "present" {
			present += item.Cnt
		} else if item.Status == "late" {
			late += item.Cnt
		}
	}
	err = r.db.WithContext(ctx).Model(&model.Attendance{}).Where("user_id = ?", userID).Count(&allTime).Error
	return
}

type MonthlyUserAgg struct {
	UserID        uint64
	PresentDays   int64
	LateDays      int64
	TotalAttended int64
	AvgConfidence float64
}

func (r *AttendanceRepository) MonthlyAggregation(ctx context.Context, startDate, endDate string) ([]MonthlyUserAgg, error) {
	var rows []MonthlyUserAgg
	err := r.db.WithContext(ctx).Model(&model.Attendance{}).
		Select(`user_id,
			SUM(CASE WHEN status = 'present' THEN 1 ELSE 0 END) as present_days,
			SUM(CASE WHEN status = 'late' THEN 1 ELSE 0 END) as late_days,
			COUNT(*) as total_attended,
			AVG(confidence) as avg_confidence`).
		Where("attendance_date >= ? AND attendance_date <= ?", startDate, endDate).
		Group("user_id").
		Scan(&rows).Error
	return rows, err
}
