package password_test

import (
	"testing"

	"face-attendance-backend/pkg/password"
)

func TestBcryptHashAndVerify(t *testing.T) {
	hash, err := password.Hash("SecurePass123!")
	if err != nil {
		t.Fatalf("unexpected error hashing password: %v", err)
	}
	if ok, needsRehash := password.Verify("SecurePass123!", hash); !ok || needsRehash {
		t.Fatalf("expected ok=true, needsRehash=false; got ok=%v needsRehash=%v", ok, needsRehash)
	}
	if ok, _ := password.Verify("WrongPass", hash); ok {
		t.Fatal("expected wrong password to fail")
	}
}

func TestLegacyWerkzeugScryptVerifyAndRehashFlag(t *testing.T) {
	// Actual legacy admin hash from legacy users/users.json (password: "admin123")
	legacyAdminHash := "scrypt:32768:8:1$qakbRfgVFz6zl3F3$983ef004cf5e99a78983193950303e6b73b7a31df4babad02b89a80483496effddb2463fe8a837175f0385af5ed4d31dc36ba1e6111f8af9e96d492e28eb7d2d"

	ok, needsRehash := password.Verify("admin123", legacyAdminHash)
	if !ok {
		t.Fatal("expected legacy Werkzeug scrypt hash to verify 'admin123'")
	}
	if !needsRehash {
		t.Fatal("expected needsRehash=true so legacy scrypt hash gets upgraded to bcrypt")
	}

	okWrong, _ := password.Verify("not-admin123", legacyAdminHash)
	if okWrong {
		t.Fatal("expected invalid password to be rejected against legacy scrypt hash")
	}
}
