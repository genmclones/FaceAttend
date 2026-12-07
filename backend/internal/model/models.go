package model

import (
	"time"

	"gorm.io/gorm"
)

type Role struct {
	ID          uint64    `gorm:"primaryKey;autoIncrement" json:"id"`
	Name        string    `gorm:"size:50;uniqueIndex;not null" json:"name"`
	Description string    `gorm:"size:255;not null;default:''" json:"description"`
	CreatedAt   time.Time `json:"created_at"`
	UpdatedAt   time.Time `json:"updated_at"`
}

func (Role) TableName() string { return "roles" }

type User struct {
	ID                uint64         `gorm:"primaryKey;autoIncrement" json:"id"`
	RoleID            uint64         `gorm:"not null;index" json:"role_id"`
	Role              Role           `gorm:"foreignKey:RoleID" json:"role"`
	Username          string         `gorm:"size:100;uniqueIndex;not null" json:"username"`
	NIM               string         `gorm:"column:nim;size:50;uniqueIndex;not null" json:"nim"`
	FullName          string         `gorm:"size:150;not null" json:"full_name"`
	Email             string         `gorm:"size:150;not null;index" json:"email"`
	PasswordHash      string         `gorm:"size:255;not null" json:"-"`
	Department        string         `gorm:"size:100;not null;default:''" json:"department"`
	Phone             string         `gorm:"size:30;not null;default:''" json:"phone"`
	IsActive          bool           `gorm:"not null;default:true;index" json:"is_active"`
	HasRegisteredFace bool           `gorm:"not null;default:false" json:"has_registered_face"`
	LastLoginAt       *time.Time     `json:"last_login_at"`
	CreatedAt         time.Time      `json:"created_at"`
	UpdatedAt         time.Time      `json:"updated_at"`
	DeletedAt         gorm.DeletedAt `gorm:"index" json:"-"`
}

func (User) TableName() string { return "users" }

type FaceEncoding struct {
	ID              uint64    `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID          uint64    `gorm:"not null;index:idx_face_encodings_user_active" json:"user_id"`
	User            User      `gorm:"foreignKey:UserID" json:"-"`
	EmbeddingCipher []byte    `gorm:"type:varbinary(2048);not null" json:"-"`
	EmbeddingDim    uint16    `gorm:"not null;default:128" json:"embedding_dim"`
	ModelVersion    string    `gorm:"size:64;not null;default:'dlib_resnet_v1'" json:"model_version"`
	QualityScore    float64   `gorm:"not null;default:0" json:"quality_score"`
	SampleLabel     string    `gorm:"size:50;not null;default:'sample'" json:"sample_label"`
	IsActive        bool      `gorm:"not null;default:true;index:idx_face_encodings_user_active" json:"is_active"`
	CreatedAt       time.Time `json:"created_at"`
	UpdatedAt       time.Time `json:"updated_at"`
}

func (FaceEncoding) TableName() string { return "face_encodings" }

type Attendance struct {
	ID                 uint64     `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID             uint64     `gorm:"not null;uniqueIndex:uniq_user_attendance_date" json:"user_id"`
	User               User       `gorm:"foreignKey:UserID" json:"user,omitempty"`
	AttendanceDate     time.Time  `gorm:"type:date;not null;uniqueIndex:uniq_user_attendance_date;index:idx_attendances_date" json:"attendance_date"`
	CheckInTime        time.Time  `gorm:"not null;index:idx_attendances_check_in" json:"check_in_time"`
	CheckOutTime       *time.Time `json:"check_out_time"`
	Status             string     `gorm:"type:enum('present','late','absent','excused');not null;default:'present';index:idx_attendances_status" json:"status"`
	MatchDistance      float64    `gorm:"not null;default:0" json:"match_distance"`
	Confidence         float64    `gorm:"not null;default:0" json:"confidence"`
	LivenessScore      float64    `gorm:"not null;default:0" json:"liveness_score"`
	LivenessPassed     bool       `gorm:"not null;default:false" json:"liveness_passed"`
	VerificationMethod string     `gorm:"size:50;not null;default:'face_recognition'" json:"verification_method"`
	Notes              string     `gorm:"size:255;not null;default:''" json:"notes"`
	IPAddress          string     `gorm:"size:45;not null;default:''" json:"ip_address"`
	CreatedAt          time.Time  `json:"created_at"`
	UpdatedAt          time.Time  `json:"updated_at"`
}

func (Attendance) TableName() string { return "attendances" }

type Setting struct {
	ID           uint64    `gorm:"primaryKey;autoIncrement" json:"id"`
	SettingKey   string    `gorm:"size:100;uniqueIndex;not null" json:"setting_key"`
	SettingValue string    `gorm:"size:255;not null" json:"setting_value"`
	ValueType    string    `gorm:"type:enum('string','number','boolean','time');not null;default:'string'" json:"value_type"`
	Description  string    `gorm:"size:255;not null;default:''" json:"description"`
	UpdatedBy    *uint64   `json:"updated_by"`
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`
}

func (Setting) TableName() string { return "settings" }

type ActivityLog struct {
	ID         uint64    `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID     *uint64   `gorm:"index" json:"user_id"`
	User       *User     `gorm:"foreignKey:UserID" json:"user,omitempty"`
	Action     string    `gorm:"size:100;not null;index" json:"action"`
	EntityType string    `gorm:"size:50;not null;default:''" json:"entity_type"`
	EntityID   string    `gorm:"size:64;not null;default:''" json:"entity_id"`
	Details    string    `gorm:"type:text" json:"details"`
	IPAddress  string    `gorm:"size:45;not null;default:''" json:"ip_address"`
	UserAgent  string    `gorm:"size:255;not null;default:''" json:"user_agent"`
	Status     string    `gorm:"type:enum('success','failure','warning');not null;default:'success'" json:"status"`
	CreatedAt  time.Time `gorm:"index" json:"created_at"`
}

func (ActivityLog) TableName() string { return "activity_logs" }

type RevokedToken struct {
	ID        uint64    `gorm:"primaryKey;autoIncrement" json:"id"`
	JTI       string    `gorm:"column:jti;size:64;uniqueIndex;not null" json:"jti"`
	UserID    uint64    `gorm:"not null" json:"user_id"`
	ExpiresAt time.Time `gorm:"not null;index" json:"expires_at"`
	CreatedAt time.Time `json:"created_at"`
}

func (RevokedToken) TableName() string { return "revoked_tokens" }
