package faceutil_test

import (
	"math"
	"os"
	"path/filepath"
	"testing"

	"face-attendance-backend/pkg/faceutil"
)

func TestEuclideanDistanceAndConfidence(t *testing.T) {
	a := make([]float64, 128)
	b := make([]float64, 128)
	b[0] = 0.3
	b[1] = 0.4

	dist, err := faceutil.EuclideanDistance(a, b)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if math.Abs(dist-0.5) > 1e-12 {
		t.Fatalf("expected distance 0.5, got %v", dist)
	}

	cExact := faceutil.ConfidenceFromDistance(0.0, 0.45)
	cAtThresh := faceutil.ConfidenceFromDistance(0.45, 0.45)
	cFar := faceutil.ConfidenceFromDistance(0.90, 0.45)

	if cExact != 100.0 {
		t.Fatalf("expected 100%% confidence at dist 0, got %v", cExact)
	}
	if cAtThresh != 65.0 {
		t.Fatalf("expected 65%% confidence at tolerance threshold, got %v", cAtThresh)
	}
	if cFar >= cAtThresh {
		t.Fatalf("expected lower confidence beyond threshold, got %v", cFar)
	}
}

func TestBiometricEncryptionRoundTripAndTamperDetection(t *testing.T) {
	cipher, err := faceutil.NewCipher("test-biometric-secret-key")
	if err != nil {
		t.Fatalf("NewCipher error: %v", err)
	}

	vec := make([]float64, 128)
	for i := range vec {
		vec[i] = float64(i-64) * 0.0125
	}

	enc, err := cipher.EncryptEmbedding(vec)
	if err != nil {
		t.Fatalf("EncryptEmbedding error: %v", err)
	}

	dec, err := cipher.DecryptEmbedding(enc)
	if err != nil {
		t.Fatalf("DecryptEmbedding error: %v", err)
	}

	dist, err := faceutil.EuclideanDistance(vec, dec)
	if err != nil || dist != 0 {
		t.Fatalf("expected exact round-trip dist=0, got dist=%v err=%v", dist, err)
	}

	// Tamper with ciphertext
	enc[len(enc)-1] ^= 0xFF
	if _, err := cipher.DecryptEmbedding(enc); err == nil {
		t.Fatal("expected decryption failure on tampered biometric ciphertext")
	}
}

func TestLegacyPickleParserCompatibility(t *testing.T) {
	encDir := filepath.Join("..", "..", "..", "encodings")
	files := []string{"432322222.pkl", "51422023.pkl", "51422028.pkl"}

	parsed := make(map[string][]float64)
	for _, name := range files {
		fullPath := filepath.Join(encDir, name)
		raw, err := os.ReadFile(fullPath)
		if err != nil {
			t.Skipf("legacy file %s not present in test env: %v", fullPath, err)
		}
		vecs, err := faceutil.ExtractEmbeddingsFromLegacyPickle(raw)
		if err != nil {
			t.Fatalf("failed to parse %s: %v", name, err)
		}
		if len(vecs) != 1 || len(vecs[0]) != 128 {
			t.Fatalf("expected 1x128 vector in %s, got %dx%d", name, len(vecs), len(vecs[0]))
		}
		parsed[name] = vecs[0]
	}

	// Verify distances match Python numpy.linalg.norm values observed during legacy audit
	d1, _ := faceutil.EuclideanDistance(parsed["432322222.pkl"], parsed["51422023.pkl"])
	d2, _ := faceutil.EuclideanDistance(parsed["51422023.pkl"], parsed["51422028.pkl"])
	if math.Abs(d1-0.341887) > 1e-4 {
		t.Fatalf("expected legacy dist(432322222, 51422023) ~= 0.341887, got %.6f", d1)
	}
	if math.Abs(d2-0.380859) > 1e-4 {
		t.Fatalf("expected legacy dist(51422023, 51422028) ~= 0.380859, got %.6f", d2)
	}
}
