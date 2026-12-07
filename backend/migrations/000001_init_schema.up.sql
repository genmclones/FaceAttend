-- Migration 000001: Initial schema for Modern Face Recognition Attendance System
-- Compatible with MySQL 8.0+ and MariaDB 10.6+

CREATE TABLE IF NOT EXISTS roles (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    description VARCHAR(255) NOT NULL DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uniq_roles_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    role_id BIGINT UNSIGNED NOT NULL,
    username VARCHAR(100) NOT NULL,
    nim VARCHAR(50) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    department VARCHAR(100) NOT NULL DEFAULT '',
    phone VARCHAR(30) NOT NULL DEFAULT '',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    has_registered_face BOOLEAN NOT NULL DEFAULT FALSE,
    last_login_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uniq_users_username (username),
    UNIQUE KEY uniq_users_nim (nim),
    KEY idx_users_role_id (role_id),
    KEY idx_users_email (email),
    KEY idx_users_is_active (is_active),
    KEY idx_users_deleted_at (deleted_at),
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles (id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS face_encodings (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    embedding_cipher VARBINARY(2048) NOT NULL,
    embedding_dim SMALLINT UNSIGNED NOT NULL DEFAULT 128,
    model_version VARCHAR(64) NOT NULL DEFAULT 'dlib_resnet_v1',
    quality_score DOUBLE NOT NULL DEFAULT 0.0,
    sample_label VARCHAR(50) NOT NULL DEFAULT 'sample',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_face_encodings_user_active (user_id, is_active),
    CONSTRAINT fk_face_encodings_user FOREIGN KEY (user_id) REFERENCES users (id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS attendances (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    attendance_date DATE NOT NULL,
    check_in_time DATETIME NOT NULL,
    check_out_time DATETIME NULL DEFAULT NULL,
    status ENUM('present', 'late', 'absent', 'excused') NOT NULL DEFAULT 'present',
    match_distance DOUBLE NOT NULL DEFAULT 0.0,
    confidence DOUBLE NOT NULL DEFAULT 0.0,
    liveness_score DOUBLE NOT NULL DEFAULT 0.0,
    liveness_passed BOOLEAN NOT NULL DEFAULT FALSE,
    verification_method VARCHAR(50) NOT NULL DEFAULT 'face_recognition',
    notes VARCHAR(255) NOT NULL DEFAULT '',
    ip_address VARCHAR(45) NOT NULL DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uniq_user_attendance_date (user_id, attendance_date),
    KEY idx_attendances_date (attendance_date),
    KEY idx_attendances_status (status),
    KEY idx_attendances_check_in (check_in_time),
    CONSTRAINT fk_attendances_user FOREIGN KEY (user_id) REFERENCES users (id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS settings (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    setting_key VARCHAR(100) NOT NULL,
    setting_value VARCHAR(255) NOT NULL,
    value_type ENUM('string', 'number', 'boolean', 'time') NOT NULL DEFAULT 'string',
    description VARCHAR(255) NOT NULL DEFAULT '',
    updated_by BIGINT UNSIGNED NULL DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uniq_settings_key (setting_key),
    CONSTRAINT fk_settings_updated_by FOREIGN KEY (updated_by) REFERENCES users (id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS activity_logs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NULL DEFAULT NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL DEFAULT '',
    entity_id VARCHAR(64) NOT NULL DEFAULT '',
    details TEXT NULL,
    ip_address VARCHAR(45) NOT NULL DEFAULT '',
    user_agent VARCHAR(255) NOT NULL DEFAULT '',
    status ENUM('success', 'failure', 'warning') NOT NULL DEFAULT 'success',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_activity_logs_user (user_id),
    KEY idx_activity_logs_action (action),
    KEY idx_activity_logs_created (created_at),
    CONSTRAINT fk_activity_logs_user FOREIGN KEY (user_id) REFERENCES users (id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS revoked_tokens (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    jti VARCHAR(64) NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    expires_at DATETIME NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uniq_revoked_tokens_jti (jti),
    KEY idx_revoked_tokens_expires (expires_at),
    CONSTRAINT fk_revoked_tokens_user FOREIGN KEY (user_id) REFERENCES users (id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed default roles
INSERT IGNORE INTO roles (name, description) VALUES
    ('admin', 'System Administrator with full access'),
    ('student', 'Registered student / member user');

-- Seed default settings (preserving legacy defaults like tolerance 0.45 and cooldown 30 min)
INSERT IGNORE INTO settings (setting_key, setting_value, value_type, description) VALUES
    ('recognition_tolerance', '0.45', 'number', 'Maximum Euclidean distance threshold for face recognition matching (lower = stricter)'),
    ('max_faces_per_person', '5', 'number', 'Maximum face embedding samples stored per user'),
    ('attendance_cooldown_minutes', '30', 'number', 'Cooldown duration in minutes between attendance verification attempts'),
    ('image_quality_threshold', '0.60', 'number', 'Minimum composite image quality score (0-1) required for face registration'),
    ('liveness_enabled', 'true', 'boolean', 'Require anti-spoofing liveness check during attendance verification'),
    ('liveness_threshold', '0.50', 'number', 'Minimum liveness score (0-1) to pass anti-spoofing check'),
    ('work_start_time', '08:00', 'time', 'Scheduled start time (HH:MM) used to determine on-time vs late status'),
    ('late_grace_minutes', '15', 'number', 'Grace period in minutes after work_start_time before marking late'),
    ('allow_self_registration', 'true', 'boolean', 'Allow new students to self-register accounts'),
    ('allow_kiosk_mode', 'true', 'boolean', 'Allow admin accounts to perform multi-user kiosk attendance check-in');
