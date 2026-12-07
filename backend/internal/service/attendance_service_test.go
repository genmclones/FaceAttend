package service_test

import (
	"testing"
	"time"

	"face-attendance-backend/internal/service"
)

func TestComputeAttendanceStatus(t *testing.T) {
	loc := time.Local
	cases := []struct {
		name     string
		hour     int
		min      int
		start    string
		grace    int
		expected string
	}{
		{"early check-in", 7, 45, "08:00", 15, "present"},
		{"exact start", 8, 0, "08:00", 15, "present"},
		{"within grace period", 8, 15, "08:00", 15, "present"},
		{"one minute after grace", 8, 16, "08:00", 15, "late"},
		{"afternoon check-in", 13, 30, "08:00", 15, "late"},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			ts := time.Date(2026, 12, 7, tc.hour, tc.min, 0, 0, loc)
			got := service.ComputeAttendanceStatus(ts, tc.start, tc.grace)
			if got != tc.expected {
				t.Fatalf("got %s, want %s", got, tc.expected)
			}
		})
	}
}
