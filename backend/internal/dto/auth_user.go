package dto

import "time"

type PaginationMeta struct {
	Page       int   `json:"page"`
	Limit      int   `json:"limit"`
	Total      int64 `json:"total"`
	TotalPages int   `json:"total_pages"`
}

type UserResponse struct {
	ID                uint64     `json:"id"`
	Username          string     `json:"username"`
	NIM               string     `json:"nim"`
	FullName          string     `json:"full_name"`
	Email             string     `json:"email"`
	Role              string     `json:"role"`
	Department        string     `json:"department"`
	Phone             string     `json:"phone"`
	IsActive          bool       `json:"is_active"`
	HasRegisteredFace bool       `json:"has_registered_face"`
	FaceSampleCount   int64      `json:"face_sample_count"`
	AttendanceCount   int64      `json:"attendance_count,omitempty"`
	LastLoginAt       *time.Time `json:"last_login_at"`
	CreatedAt         time.Time  `json:"created_at"`
}

// Auth DTOs
type LoginRequest struct {
	Username string `json:"username" binding:"required,min=2,max=150"`
	Password string `json:"password" binding:"required,min=1,max=128"`
}

type RegisterRequest struct {
	Username        string `json:"username" binding:"required,min=3,max=100"`
	NIM             string `json:"nim" binding:"required,min=3,max=50"`
	FullName        string `json:"full_name" binding:"required,min=2,max=150"`
	Email           string `json:"email" binding:"required,email,max=150"`
	Department      string `json:"department" binding:"max=100"`
	Phone           string `json:"phone" binding:"max=30"`
	Password        string `json:"password" binding:"required,min=6,max=128"`
	ConfirmPassword string `json:"confirm_password" binding:"required,eqfield=Password"`
}

type AuthResponse struct {
	Token     string       `json:"token"`
	ExpiresAt time.Time    `json:"expires_at"`
	User      UserResponse `json:"user"`
}

type FaceLoginRequest struct {
	Image          string   `json:"image" binding:"required"`
	LivenessFrames []string `json:"liveness_frames"`
}

type FaceLoginResponse struct {
	Token            string           `json:"token"`
	ExpiresAt        time.Time        `json:"expires_at"`
	User             UserResponse     `json:"user"`
	MatchDistance    float64          `json:"match_distance"`
	Tolerance        float64          `json:"tolerance"`
	Confidence       float64          `json:"confidence"`
	Liveness         *LivenessMetrics `json:"liveness,omitempty"`
	ProcessingTimeMs int64            `json:"processing_time_ms"`
}

type UpdateProfileRequest struct {
	FullName   string `json:"full_name" binding:"required,min=2,max=150"`
	Email      string `json:"email" binding:"required,email,max=150"`
	Department string `json:"department" binding:"max=100"`
	Phone      string `json:"phone" binding:"max=30"`
}

type ChangePasswordRequest struct {
	CurrentPassword string `json:"current_password" binding:"required,min=1"`
	NewPassword     string `json:"new_password" binding:"required,min=6,max=128"`
	ConfirmPassword string `json:"confirm_password" binding:"required,eqfield=NewPassword"`
}

// Admin User Management DTOs
type CreateUserRequest struct {
	Username   string `json:"username" binding:"required,min=3,max=100"`
	NIM        string `json:"nim" binding:"required,min=2,max=50"`
	FullName   string `json:"full_name" binding:"required,min=2,max=150"`
	Email      string `json:"email" binding:"required,email,max=150"`
	Role       string `json:"role" binding:"required,oneof=admin student"`
	Department string `json:"department" binding:"max=100"`
	Phone      string `json:"phone" binding:"max=30"`
	Password   string `json:"password" binding:"required,min=6,max=128"`
	IsActive   *bool  `json:"is_active"`
}

type UpdateUserRequest struct {
	NIM        string `json:"nim" binding:"required,min=2,max=50"`
	FullName   string `json:"full_name" binding:"required,min=2,max=150"`
	Email      string `json:"email" binding:"required,email,max=150"`
	Role       string `json:"role" binding:"required,oneof=admin student"`
	Department string `json:"department" binding:"max=100"`
	Phone      string `json:"phone" binding:"max=30"`
	IsActive   *bool  `json:"is_active"`
	Password   string `json:"password" binding:"omitempty,min=6,max=128"`
}

type UserFilter struct {
	Search            string
	Role              string
	IsActive          *bool
	HasRegisteredFace *bool
	Page              int
	Limit             int
}
