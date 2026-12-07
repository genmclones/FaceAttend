package dto

import "time"

// Face Recognition DTOs
type DetectFaceRequest struct {
	Image string `json:"image" binding:"required"`
}

type BoundingBox struct {
	Top    int `json:"top"`
	Right  int `json:"right"`
	Bottom int `json:"bottom"`
	Left   int `json:"left"`
}

type QualityMetrics struct {
	Score         float64  `json:"score"`
	Sharpness     float64  `json:"sharpness"`
	Brightness    float64  `json:"brightness"`
	FaceAreaRatio float64  `json:"face_area_ratio"`
	CenteredScore float64  `json:"centered_score"`
	Passed        bool     `json:"passed"`
	Issues        []string `json:"issues"`
}

type LivenessMetrics struct {
	Score          float64  `json:"score"`
	Passed         bool     `json:"passed"`
	EyeAspectRatio float64  `json:"eye_aspect_ratio"`
	TextureScore   float64  `json:"texture_score"`
	MotionScore    float64  `json:"motion_score"`
	Checks         []string `json:"checks"`
}

type DetectFaceResponse struct {
	FaceCount   int              `json:"face_count"`
	FaceFound   bool             `json:"face_found"`
	SingleFace  bool             `json:"single_face"`
	ImageWidth  int              `json:"image_width"`
	ImageHeight int              `json:"image_height"`
	Boxes       []BoundingBox    `json:"boxes"`
	Quality     *QualityMetrics  `json:"quality,omitempty"`
	Liveness    *LivenessMetrics `json:"liveness,omitempty"`
	Guidance    string           `json:"guidance"`
}

type RegisterFaceRequest struct {
	TargetUserID *uint64  `json:"target_user_id"`
	Replace      bool     `json:"replace"`
	Images       []string `json:"images" binding:"required,min=1,max=5"`
}

type FaceSampleInfo struct {
	ID           uint64    `json:"id"`
	SampleLabel  string    `json:"sample_label"`
	QualityScore float64   `json:"quality_score"`
	ModelVersion string    `json:"model_version"`
	EmbeddingDim uint16    `json:"embedding_dim"`
	CreatedAt    time.Time `json:"created_at"`
}

type FaceRegistrationStatusResponse struct {
	UserID            uint64           `json:"user_id"`
	HasRegisteredFace bool             `json:"has_registered_face"`
	SampleCount       int              `json:"sample_count"`
	MaxSamples        int              `json:"max_samples"`
	AverageQuality    float64          `json:"average_quality"`
	ModelVersion      string           `json:"model_version"`
	Samples           []FaceSampleInfo `json:"samples"`
}

type RegisterFaceResponse struct {
	UserID         uint64           `json:"user_id"`
	SavedCount     int              `json:"saved_count"`
	AverageQuality float64          `json:"average_quality"`
	Warnings       []string         `json:"warnings,omitempty"`
	Samples        []FaceSampleInfo `json:"samples"`
}

// Attendance DTOs
type CheckInRequest struct {
	Image          string   `json:"image" binding:"required"`
	LivenessFrames []string `json:"liveness_frames"`
	Mode           string   `json:"mode" binding:"omitempty,oneof=self kiosk"`
	Notes          string   `json:"notes" binding:"max=255"`
}

type AttendanceItem struct {
	ID                 uint64     `json:"id"`
	UserID             uint64     `json:"user_id"`
	Username           string     `json:"username"`
	NIM                string     `json:"nim"`
	FullName           string     `json:"full_name"`
	Department         string     `json:"department"`
	AttendanceDate     string     `json:"attendance_date"`
	CheckInTime        time.Time  `json:"check_in_time"`
	CheckOutTime       *time.Time `json:"check_out_time"`
	Status             string     `json:"status"`
	MatchDistance      float64    `json:"match_distance"`
	Confidence         float64    `json:"confidence"`
	LivenessScore      float64    `json:"liveness_score"`
	LivenessPassed     bool       `json:"liveness_passed"`
	VerificationMethod string     `json:"verification_method"`
	Notes              string     `json:"notes"`
}

type CheckInResponse struct {
	Attendance       AttendanceItem   `json:"attendance"`
	RecognizedUser   UserResponse     `json:"recognized_user"`
	MatchDistance    float64          `json:"match_distance"`
	Tolerance        float64          `json:"tolerance"`
	Confidence       float64          `json:"confidence"`
	Quality          *QualityMetrics  `json:"quality,omitempty"`
	Liveness         *LivenessMetrics `json:"liveness,omitempty"`
	ProcessingTimeMs int64            `json:"processing_time_ms"`
}

type AttendanceFilter struct {
	UserID    *uint64
	StartDate string
	EndDate   string
	Search    string
	Status    string
	Page      int
	Limit     int
}

type DailyChartPoint struct {
	Date    string `json:"date"`
	Label   string `json:"label"`
	Present int64  `json:"present"`
	Late    int64  `json:"late"`
	Total   int64  `json:"total"`
}

type AdminDashboardResponse struct {
	TotalUsers           int64              `json:"total_users"`
	TotalStudents        int64              `json:"total_students"`
	RegisteredFacesCount int64              `json:"registered_faces_count"`
	TodayTotal           int64              `json:"today_total"`
	TodayPresent         int64              `json:"today_present"`
	TodayLate            int64              `json:"today_late"`
	TodayNotCheckedIn    int64              `json:"today_not_checked_in"`
	AttendanceRateToday  float64            `json:"attendance_rate_today"`
	DailySeries          []DailyChartPoint  `json:"daily_series"`
	RecentAttendances    []AttendanceItem   `json:"recent_attendances"`
	RecentLogs           []ActivityLogItem  `json:"recent_logs"`
}

type UserDashboardResponse struct {
	User               UserResponse      `json:"user"`
	TodayAttendance    *AttendanceItem   `json:"today_attendance"`
	MonthlyPresent     int64             `json:"monthly_present"`
	MonthlyLate        int64             `json:"monthly_late"`
	MonthlyTotal       int64             `json:"monthly_total"`
	TotalAllTime       int64             `json:"total_all_time"`
	MonthlyRatePercent float64           `json:"monthly_rate_percent"`
	RecentAttendances  []AttendanceItem  `json:"recent_attendances"`
	MonthlySeries      []DailyChartPoint `json:"monthly_series"`
}

type MonthlyUserRecap struct {
	UserID          uint64  `json:"user_id"`
	NIM             string  `json:"nim"`
	FullName        string  `json:"full_name"`
	Department      string  `json:"department"`
	PresentDays     int64   `json:"present_days"`
	LateDays        int64   `json:"late_days"`
	TotalAttended   int64   `json:"total_attended"`
	WorkingDays     int     `json:"working_days"`
	AbsentDays      int     `json:"absent_days"`
	AttendanceRate  float64 `json:"attendance_rate"`
	AvgConfidence   float64 `json:"avg_confidence"`
}

type MonthlyReportResponse struct {
	Year            int                `json:"year"`
	Month           int                `json:"month"`
	MonthLabel      string             `json:"month_label"`
	WorkingDays     int                `json:"working_days"`
	TotalStudents   int                `json:"total_students"`
	TotalCheckIns   int64              `json:"total_check_ins"`
	TotalPresent    int64              `json:"total_present"`
	TotalLate       int64              `json:"total_late"`
	AvgRatePercent  float64            `json:"avg_rate_percent"`
	DailySeries     []DailyChartPoint  `json:"daily_series"`
	Users           []MonthlyUserRecap `json:"users"`
}

type ActivityLogItem struct {
	ID         uint64    `json:"id"`
	UserID     *uint64   `json:"user_id"`
	Username   string    `json:"username"`
	Action     string    `json:"action"`
	EntityType string    `json:"entity_type"`
	EntityID   string    `json:"entity_id"`
	Details    string    `json:"details"`
	IPAddress  string    `json:"ip_address"`
	Status     string    `json:"status"`
	CreatedAt  time.Time `json:"created_at"`
}

type SystemSettingsDTO struct {
	RecognitionTolerance      float64 `json:"recognition_tolerance" binding:"required,gte=0.25,lte=0.65"`
	MaxFacesPerPerson         int     `json:"max_faces_per_person" binding:"required,gte=1,lte=10"`
	AttendanceCooldownMinutes int     `json:"attendance_cooldown_minutes" binding:"required,gte=1,lte=1440"`
	ImageQualityThreshold     float64 `json:"image_quality_threshold" binding:"required,gte=0.30,lte=0.95"`
	LivenessEnabled           bool    `json:"liveness_enabled"`
	LivenessThreshold         float64 `json:"liveness_threshold" binding:"required,gte=0.20,lte=0.95"`
	WorkStartTime             string  `json:"work_start_time" binding:"required,len=5"`
	LateGraceMinutes          int     `json:"late_grace_minutes" binding:"gte=0,lte=180"`
	AllowSelfRegistration     bool    `json:"allow_self_registration"`
	AllowKioskMode            bool    `json:"allow_kiosk_mode"`
}
