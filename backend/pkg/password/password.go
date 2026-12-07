package password

import (
	"crypto/subtle"
	"encoding/hex"
	"errors"
	"strconv"
	"strings"

	"golang.org/x/crypto/bcrypt"
	"golang.org/x/crypto/scrypt"
)

const DefaultBcryptCost = 12

// Hash hashes a plaintext password with bcrypt.
func Hash(plain string) (string, error) {
	if len(plain) < 6 {
		return "", errors.New("password must be at least 6 characters")
	}
	b, err := bcrypt.GenerateFromPassword([]byte(plain), DefaultBcryptCost)
	if err != nil {
		return "", err
	}
	return string(b), nil
}

// Verify checks a plaintext password against a stored hash.
// It supports both modern bcrypt hashes and legacy Werkzeug scrypt hashes
// (scrypt:N:r:p$salt$hex) so migrated users from Flask can log in seamlessly.
// The second return value (needsRehash) is true when a legacy hash matched
// and should be transparently upgraded to bcrypt.
func Verify(plain, storedHash string) (bool, bool) {
	if strings.HasPrefix(storedHash, "$2a$") || strings.HasPrefix(storedHash, "$2b$") || strings.HasPrefix(storedHash, "$2y$") {
		err := bcrypt.CompareHashAndPassword([]byte(storedHash), []byte(plain))
		return err == nil, false
	}

	if strings.HasPrefix(storedHash, "scrypt:") {
		ok := verifyWerkzeugScrypt(plain, storedHash)
		return ok, ok
	}

	return false, false
}

// verifyWerkzeugScrypt validates Werkzeug format: scrypt:32768:8:1$<salt>$<hex_dk>
func verifyWerkzeugScrypt(plain, stored string) bool {
	parts := strings.Split(stored, "$")
	if len(parts) != 3 {
		return false
	}

	params := strings.Split(parts[0], ":")
	if len(params) != 4 || params[0] != "scrypt" {
		return false
	}

	n, err1 := strconv.Atoi(params[1])
	r, err2 := strconv.Atoi(params[2])
	p, err3 := strconv.Atoi(params[3])
	if err1 != nil || err2 != nil || err3 != nil || n <= 1 || r <= 0 || p <= 0 {
		return false
	}

	salt := parts[1]
	expected, err := hex.DecodeString(parts[2])
	if err != nil || len(expected) == 0 {
		return false
	}

	derived, err := scrypt.Key([]byte(plain), []byte(salt), n, r, p, len(expected))
	if err != nil {
		return false
	}

	return subtle.ConstantTimeCompare(derived, expected) == 1
}
