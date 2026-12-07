package service

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"time"

	"face-attendance-backend/internal/dto"
)

type FaceClient interface {
	Health(ctx context.Context) (*FaceHealthResponse, error)
	Detect(ctx context.Context, imageBase64 string, qualityThreshold float64) (*dto.DetectFaceResponse, error)
	Extract(ctx context.Context, req FaceExtractRequest) (*FaceExtractResponse, error)
}

type FaceHealthResponse struct {
	Status       string `json:"status"`
	Model        string `json:"model"`
	EmbeddingDim int    `json:"embedding_dim"`
	Ready        bool   `json:"ready"`
}

type FaceExtractRequest struct {
	Image            string   `json:"image"`
	LivenessFrames   []string `json:"liveness_frames,omitempty"`
	QualityThreshold float64  `json:"quality_threshold"`
	CheckLiveness    bool     `json:"check_liveness"`
	LivenessThresh   float64  `json:"liveness_threshold"`
}

type FaceExtractResponse struct {
	Success      bool                 `json:"success"`
	ErrorCode    string               `json:"error_code,omitempty"`
	Message      string               `json:"message,omitempty"`
	FaceCount    int                  `json:"face_count"`
	Embedding    []float64            `json:"embedding,omitempty"`
	EmbeddingDim int                  `json:"embedding_dim"`
	ModelVersion string               `json:"model_version"`
	Box          *dto.BoundingBox     `json:"box,omitempty"`
	Quality      *dto.QualityMetrics  `json:"quality,omitempty"`
	Liveness     *dto.LivenessMetrics `json:"liveness,omitempty"`
}

type HTTPFaceClient struct {
	baseURL    string
	apiKey     string
	httpClient *http.Client
}

func NewHTTPFaceClient(baseURL, apiKey string, timeout time.Duration) *HTTPFaceClient {
	if timeout <= 0 {
		timeout = 30 * time.Second
	}
	return &HTTPFaceClient{
		baseURL: baseURL,
		apiKey:  apiKey,
		httpClient: &http.Client{
			Timeout: timeout,
		},
	}
}

func (c *HTTPFaceClient) Health(ctx context.Context) (*FaceHealthResponse, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, c.baseURL+"/internal/health", nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("X-Internal-API-Key", c.apiKey)

	resp, err := c.httpClient.Do(req)
	if err != nil {
		return nil, fmt.Errorf("face inference service unreachable: %w", err)
	}
	defer resp.Body.Close()

	var out FaceHealthResponse
	if err := json.NewDecoder(resp.Body).Decode(&out); err != nil {
		return nil, err
	}
	if resp.StatusCode >= 400 {
		return &out, fmt.Errorf("face inference service unhealthy (status %d)", resp.StatusCode)
	}
	return &out, nil
}

func (c *HTTPFaceClient) Detect(ctx context.Context, imageBase64 string, qualityThreshold float64) (*dto.DetectFaceResponse, error) {
	payload := map[string]any{
		"image":             imageBase64,
		"quality_threshold": qualityThreshold,
	}
	var out dto.DetectFaceResponse
	if err := c.postJSON(ctx, "/internal/detect", payload, &out); err != nil {
		return nil, err
	}
	return &out, nil
}

func (c *HTTPFaceClient) Extract(ctx context.Context, req FaceExtractRequest) (*FaceExtractResponse, error) {
	var out FaceExtractResponse
	if err := c.postJSON(ctx, "/internal/extract", req, &out); err != nil {
		return nil, err
	}
	return &out, nil
}

func (c *HTTPFaceClient) postJSON(ctx context.Context, path string, in any, out any) error {
	body, err := json.Marshal(in)
	if err != nil {
		return err
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, c.baseURL+path, bytes.NewReader(body))
	if err != nil {
		return err
	}
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("X-Internal-API-Key", c.apiKey)

	resp, err := c.httpClient.Do(req)
	if err != nil {
		return fmt.Errorf("face inference service unavailable: %w", err)
	}
	defer resp.Body.Close()

	respBytes, err := io.ReadAll(io.LimitReader(resp.Body, 4*1024*1024))
	if err != nil {
		return err
	}
	if resp.StatusCode >= 500 {
		return fmt.Errorf("face inference service internal error (%d): %s", resp.StatusCode, string(respBytes))
	}
	if resp.StatusCode == http.StatusUnauthorized || resp.StatusCode == http.StatusForbidden {
		return fmt.Errorf("face inference service rejected internal API key")
	}
	if err := json.Unmarshal(respBytes, out); err != nil {
		return fmt.Errorf("invalid response from face inference service: %w", err)
	}
	return nil
}
