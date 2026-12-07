package faceutil

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	"crypto/sha256"
	"encoding/binary"
	"errors"
	"fmt"
	"io"
	"math"
)

const ExpectedEmbeddingDim = 128

// EuclideanDistance calculates the L2 Euclidean distance between two face embeddings,
// matching face_recognition.face_distance (numpy.linalg.norm(a - b)).
func EuclideanDistance(a, b []float64) (float64, error) {
	if len(a) == 0 || len(a) != len(b) {
		return math.Inf(1), fmt.Errorf("embedding dimension mismatch: %d vs %d", len(a), len(b))
	}
	var sum float64
	for i := range a {
		d := a[i] - b[i]
		sum += d * d
	}
	return math.Sqrt(sum), nil
}

// ConfidenceFromDistance converts a dlib Euclidean distance into a human-friendly
// percentage score [0, 100] anchored around the recognition tolerance.
// Distance 0.0 -> 100%, Distance == tolerance -> ~65%, Distance >= 1.0 -> 0%.
func ConfidenceFromDistance(distance, tolerance float64) float64 {
	if math.IsNaN(distance) || math.IsInf(distance, 0) || distance < 0 {
		return 0
	}
	if tolerance <= 0 {
		tolerance = 0.45
	}
	// Smooth monotonic mapping: 1 - distance, clamped, calibrated cleanly
	if distance <= tolerance {
		// Map [0, tolerance] -> [100, 65]
		score := 100.0 - (distance/tolerance)*35.0
		return math.Round(score*100) / 100
	}
	// Map (tolerance, 1.0] -> (65, 0]
	denom := 1.0 - tolerance
	if denom <= 0.01 {
		denom = 0.55
	}
	score := 65.0 * (1.0 - (distance-tolerance)/denom)
	if score < 0 {
		score = 0
	}
	return math.Round(score*100) / 100
}

// Cipher handles AES-256-GCM encryption/decryption of packed float64 face embeddings at rest.
type Cipher struct {
	aead cipher.AEAD
}

func NewCipher(secret string) (*Cipher, error) {
	key := sha256.Sum256([]byte(secret))
	block, err := aes.NewCipher(key[:])
	if err != nil {
		return nil, err
	}
	aead, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	return &Cipher{aead: aead}, nil
}

func (c *Cipher) EncryptEmbedding(vec []float64) ([]byte, error) {
	if len(vec) != ExpectedEmbeddingDim {
		return nil, fmt.Errorf("expected %d-d embedding, got %d", ExpectedEmbeddingDim, len(vec))
	}
	raw := make([]byte, len(vec)*8)
	for i, v := range vec {
		if math.IsNaN(v) || math.IsInf(v, 0) {
			return nil, errors.New("embedding contains NaN or Inf")
		}
		binary.LittleEndian.PutUint64(raw[i*8:(i+1)*8], math.Float64bits(v))
	}

	nonce := make([]byte, c.aead.NonceSize())
	if _, err := io.ReadFull(rand.Reader, nonce); err != nil {
		return nil, err
	}
	ciphertext := c.aead.Seal(nonce, nonce, raw, nil)
	return ciphertext, nil
}

func (c *Cipher) DecryptEmbedding(ciphertext []byte) ([]float64, error) {
	nonceSize := c.aead.NonceSize()
	if len(ciphertext) < nonceSize {
		return nil, errors.New("ciphertext too short")
	}
	nonce, payload := ciphertext[:nonceSize], ciphertext[nonceSize:]
	raw, err := c.aead.Open(nil, nonce, payload, nil)
	if err != nil {
		return nil, fmt.Errorf("failed to decrypt biometric vector: %w", err)
	}
	if len(raw)%8 != 0 {
		return nil, errors.New("invalid decrypted embedding byte length")
	}
	dim := len(raw) / 8
	vec := make([]float64, dim)
	for i := 0; i < dim; i++ {
		vec[i] = math.Float64frombits(binary.LittleEndian.Uint64(raw[i*8 : (i+1)*8]))
	}
	return vec, nil
}
