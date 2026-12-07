from typing import List, Optional
from pydantic import BaseModel, Field


class BoundingBox(BaseModel):
    top: int
    right: int
    bottom: int
    left: int


class QualityMetrics(BaseModel):
    score: float
    sharpness: float
    brightness: float
    face_area_ratio: float
    centered_score: float
    passed: bool
    issues: List[str] = Field(default_factory=list)


class LivenessMetrics(BaseModel):
    score: float
    passed: bool
    eye_aspect_ratio: float
    texture_score: float
    motion_score: float
    checks: List[str] = Field(default_factory=list)


class DetectRequest(BaseModel):
    image: str
    quality_threshold: float = 0.60


class DetectResponse(BaseModel):
    face_count: int
    face_found: bool
    single_face: bool
    image_width: int
    image_height: int
    boxes: List[BoundingBox] = Field(default_factory=list)
    quality: Optional[QualityMetrics] = None
    liveness: Optional[LivenessMetrics] = None
    guidance: str


class ExtractRequest(BaseModel):
    image: str
    liveness_frames: List[str] = Field(default_factory=list)
    quality_threshold: float = 0.60
    check_liveness: bool = True
    liveness_threshold: float = 0.50


class ExtractResponse(BaseModel):
    success: bool
    error_code: Optional[str] = None
    message: Optional[str] = None
    face_count: int = 0
    embedding: Optional[List[float]] = None
    embedding_dim: int = 128
    model_version: str = "dlib_resnet_v1"
    box: Optional[BoundingBox] = None
    quality: Optional[QualityMetrics] = None
    liveness: Optional[LivenessMetrics] = None


class HealthResponse(BaseModel):
    status: str
    model: str
    embedding_dim: int
    ready: bool
