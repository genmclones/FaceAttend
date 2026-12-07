package service

import (
	"context"
	"errors"
	"fmt"
	"math"
	"net/http"
	"strconv"

	"face-attendance-backend/internal/dto"
	"face-attendance-backend/internal/model"
	"face-attendance-backend/internal/repository"
	"face-attendance-backend/pkg/faceutil"
	"face-attendance-backend/pkg/response"

	"gorm.io/gorm"
)

type FaceService struct {
	db             *gorm.DB
	userRepo       *repository.UserRepository
	faceRepo       *repository.FaceRepository
	logRepo        *repository.ActivityLogRepository
	settingService *SettingService
	faceClient     FaceClient
	cipher         *faceutil.Cipher
}

func NewFaceService(
	db *gorm.DB,
	userRepo *repository.UserRepository,
	faceRepo *repository.FaceRepository,
	logRepo *repository.ActivityLogRepository,
	settingService *SettingService,
	faceClient FaceClient,
	cipher *faceutil.Cipher,
) *FaceService {
	return &FaceService{
		db:             db,
		userRepo:       userRepo,
		faceRepo:       faceRepo,
		logRepo:        logRepo,
		settingService: settingService,
		faceClient:     faceClient,
		cipher:         cipher,
	}
}

func (s *FaceService) Detect(ctx context.Context, imageBase64 string) (*dto.DetectFaceResponse, error) {
	settings, _ := s.settingService.Get(ctx)
	res, err := s.faceClient.Detect(ctx, imageBase64, settings.ImageQualityThreshold)
	if err != nil {
		return nil, response.NewAppError(http.StatusServiceUnavailable, "FACE_SERVICE_UNAVAILABLE", "Layanan pengenalan wajah sedang tidak tersedia: "+err.Error())
	}
	return res, nil
}

func (s *FaceService) Status(ctx context.Context, userID uint64) (*dto.FaceRegistrationStatusResponse, error) {
	user, err := s.userRepo.FindByID(ctx, userID)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna tidak ditemukan")
		}
		return nil, err
	}

	settings, _ := s.settingService.Get(ctx)
	samples, err := s.faceRepo.ListByUserID(ctx, userID)
	if err != nil {
		return nil, err
	}

	var totalQuality float64
	modelVer := "dlib_resnet_v1"
	infos := make([]dto.FaceSampleInfo, 0, len(samples))
	for _, enc := range samples {
		totalQuality += enc.QualityScore
		if enc.ModelVersion != "" {
			modelVer = enc.ModelVersion
		}
		infos = append(infos, dto.FaceSampleInfo{
			ID:           enc.ID,
			SampleLabel:  enc.SampleLabel,
			QualityScore: math.Round(enc.QualityScore*1000) / 1000,
			ModelVersion: enc.ModelVersion,
			EmbeddingDim: enc.EmbeddingDim,
			CreatedAt:    enc.CreatedAt,
		})
	}

	avgQuality := 0.0
	if len(samples) > 0 {
		avgQuality = math.Round((totalQuality/float64(len(samples)))*1000) / 1000
	}

	return &dto.FaceRegistrationStatusResponse{
		UserID:            user.ID,
		HasRegisteredFace: user.HasRegisteredFace && len(samples) > 0,
		SampleCount:       len(samples),
		MaxSamples:        settings.MaxFacesPerPerson,
		AverageQuality:    avgQuality,
		ModelVersion:      modelVer,
		Samples:           infos,
	}, nil
}

func (s *FaceService) Register(ctx context.Context, actorID uint64, actorRole string, req dto.RegisterFaceRequest, ip, ua string) (*dto.RegisterFaceResponse, error) {
	targetID := actorID
	isAdmin := actorRole == "admin"

	if req.TargetUserID != nil && *req.TargetUserID > 0 {
		if !isAdmin && *req.TargetUserID != actorID {
			return nil, response.NewAppError(http.StatusForbidden, "FORBIDDEN", "Hanya admin yang dapat mendaftarkan wajah pengguna lain")
		}
		targetID = *req.TargetUserID
	}

	targetUser, err := s.userRepo.FindByID(ctx, targetID)
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, response.NewAppError(http.StatusNotFound, "USER_NOT_FOUND", "Pengguna target tidak ditemukan")
		}
		return nil, err
	}

	settings, _ := s.settingService.Get(ctx)
	maxSamples := settings.MaxFacesPerPerson
	if maxSamples < 1 {
		maxSamples = 5
	}

	existingCount, err := s.faceRepo.CountByUserID(ctx, targetID)
	if err != nil {
		return nil, err
	}

	// Preserve legacy rule: non-admin users who already registered face must have admin reset/re-register
	if !isAdmin && existingCount > 0 {
		return nil, response.NewAppError(http.StatusConflict, "FACE_ALREADY_REGISTERED", "Wajah Anda sudah terdaftar. Hubungi administrator untuk melakukan registrasi ulang.")
	}

	if len(req.Images) > maxSamples {
		return nil, response.NewAppError(http.StatusBadRequest, "TOO_MANY_SAMPLES", fmt.Sprintf("Maksimal %d gambar wajah per pengguna", maxSamples))
	}

	type extractedSample struct {
		embedding    []float64
		quality      float64
		modelVersion string
		label        string
	}

	var extracted []extractedSample
	var warnings []string

	for idx, img := range req.Images {
		res, err := s.faceClient.Extract(ctx, FaceExtractRequest{
			Image:            img,
			QualityThreshold: settings.ImageQualityThreshold,
			CheckLiveness:    false,
			LivenessThresh:   settings.LivenessThreshold,
		})
		if err != nil {
			return nil, response.NewAppError(http.StatusServiceUnavailable, "FACE_SERVICE_UNAVAILABLE", "Gagal menghubungi layanan pengenalan wajah: "+err.Error())
		}
		if !res.Success {
			return nil, response.NewAppError(http.StatusUnprocessableEntity, res.ErrorCode, fmt.Sprintf("Sampel #%d ditolak: %s", idx+1, res.Message), res.Quality)
		}
		if len(res.Embedding) != faceutil.ExpectedEmbeddingDim {
			return nil, response.NewAppError(http.StatusInternalServerError, "INVALID_EMBEDDING", fmt.Sprintf("Dimensi embedding tidak valid: %d", len(res.Embedding)))
		}
		if res.Quality != nil && !res.Quality.Passed {
			return nil, response.NewAppError(http.StatusUnprocessableEntity, "LOW_IMAGE_QUALITY", fmt.Sprintf("Kualitas gambar sampel #%d belum memenuhi standar (%.0f%% < %.0f%%)", idx+1, res.Quality.Score*100, settings.ImageQualityThreshold*100), res.Quality)
		}

		qScore := 0.8
		if res.Quality != nil {
			qScore = res.Quality.Score
		}
		modelVer := res.ModelVersion
		if modelVer == "" {
			modelVer = "dlib_resnet_v1"
		}

		extracted = append(extracted, extractedSample{
			embedding:    res.Embedding,
			quality:      qScore,
			modelVersion: modelVer,
			label:        fmt.Sprintf("capture_%d", idx+1),
		})
	}

	// Consistency check across multi-samples: ensure all captured samples are of the same person
	if len(extracted) > 1 {
		base := extracted[0].embedding
		for i := 1; i < len(extracted); i++ {
			dist, err := faceutil.EuclideanDistance(base, extracted[i].embedding)
			if err == nil && dist > 0.55 {
				return nil, response.NewAppError(http.StatusUnprocessableEntity, "INCONSISTENT_SAMPLES", fmt.Sprintf("Sampel wajah #%d tidak cocok dengan sampel #1 (distance=%.3f). Pastikan hanya orang yang sama pada semua foto.", i+1, dist))
			}
		}
	}

	// Cross-user duplicate biometric check (prevent registering someone else's face, emit warning or reject if identical)
	allActive, err := s.faceRepo.ListAllActive(ctx)
	if err == nil && len(allActive) > 0 {
		for _, existing := range allActive {
			if existing.UserID == targetID {
				continue
			}
			vec, decErr := s.cipher.DecryptEmbedding(existing.EmbeddingCipher)
			if decErr != nil {
				continue
			}
			dist, dErr := faceutil.EuclideanDistance(extracted[0].embedding, vec)
			if dErr == nil && dist <= settings.RecognitionTolerance*0.80 {
				warnings = append(warnings, fmt.Sprintf("Wajah memiliki kemiripan tinggi dengan akun %s (distance=%.3f)", existing.User.Username, dist))
				break
			}
		}
	}

	// Encrypt all embeddings and save atomically in DB transaction
	records := make([]model.FaceEncoding, 0, len(extracted))
	var qualitySum float64
	for _, sample := range extracted {
		cipherBytes, err := s.cipher.EncryptEmbedding(sample.embedding)
		if err != nil {
			return nil, err
		}
		qualitySum += sample.quality
		records = append(records, model.FaceEncoding{
			UserID:          targetID,
			EmbeddingCipher: cipherBytes,
			EmbeddingDim:    faceutil.ExpectedEmbeddingDim,
			ModelVersion:    sample.modelVersion,
			QualityScore:    sample.quality,
			SampleLabel:     sample.label,
			IsActive:        true,
		})
	}

	err = s.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		if req.Replace || (isAdmin && existingCount > 0) {
			if err := s.faceRepo.WithTx(tx).DeleteByUserID(ctx, targetID); err != nil {
				return err
			}
		}
		if err := s.faceRepo.WithTx(tx).CreateBatch(ctx, records); err != nil {
			return err
		}
		return s.userRepo.WithTx(tx).UpdateHasRegisteredFace(ctx, targetID, true)
	})
	if err != nil {
		return nil, err
	}

	avgQuality := math.Round((qualitySum/float64(len(records)))*1000) / 1000
	sampleInfos := make([]dto.FaceSampleInfo, 0, len(records))
	for _, rec := range records {
		sampleInfos = append(sampleInfos, dto.FaceSampleInfo{
			ID:           rec.ID,
			SampleLabel:  rec.SampleLabel,
			QualityScore: math.Round(rec.QualityScore*1000) / 1000,
			ModelVersion: rec.ModelVersion,
			EmbeddingDim: rec.EmbeddingDim,
			CreatedAt:    rec.CreatedAt,
		})
	}

	_ = s.logRepo.Create(ctx, &model.ActivityLog{
		UserID:     &actorID,
		Action:     "face.register",
		EntityType: "user",
		EntityID:   strconv.FormatUint(targetID, 10),
		Details:    fmt.Sprintf("Registered %d face samples for %s (%s), avg_quality=%.2f", len(records), targetUser.Username, targetUser.NIM, avgQuality),
		IPAddress:  ip,
		UserAgent:  ua,
		Status:     "success",
	})

	return &dto.RegisterFaceResponse{
		UserID:         targetID,
		SavedCount:     len(records),
		AverageQuality: avgQuality,
		Warnings:       warnings,
		Samples:        sampleInfos,
	}, nil
}
