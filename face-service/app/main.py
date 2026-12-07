import logging
from contextlib import asynccontextmanager
from typing import Optional

from fastapi import Depends, FastAPI, Header, HTTPException, status

from app.config import settings
from app.engine import FaceEngine
from app.schemas import DetectRequest, DetectResponse, ExtractRequest, ExtractResponse, HealthResponse

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
logger = logging.getLogger("face-service")

engine: Optional[FaceEngine] = None


@asynccontextmanager
async def lifespan(_app: FastAPI):
    global engine
    logger.info("Loading dlib face recognition models (dlib_face_recognition_resnet_model_v1)...")
    engine = FaceEngine()
    logger.info("Face inference engine ready on %s:%s", settings.HOST, settings.PORT)
    yield
    engine = None


app = FastAPI(
    title="Face Attendance Internal Inference Service",
    description="Internal microservice providing 128-d dlib ResNet face embeddings, quality validation, and anti-spoofing liveness analysis for the Golang backend.",
    version="1.0.0",
    lifespan=lifespan,
    docs_url=None,
    redoc_url=None,
)


def verify_internal_api_key(x_internal_api_key: Optional[str] = Header(default=None)):
    if not x_internal_api_key or x_internal_api_key != settings.API_KEY:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid internal API key",
        )


@app.get("/internal/health", response_model=HealthResponse)
def health(_auth=Depends(verify_internal_api_key)):
    ready = engine is not None and engine.ready
    return HealthResponse(
        status="ok" if ready else "initializing",
        model=engine.model_version if engine else "unloaded",
        embedding_dim=128,
        ready=ready,
    )


@app.post("/internal/detect", response_model=DetectResponse)
def detect(req: DetectRequest, _auth=Depends(verify_internal_api_key)):
    if engine is None:
        raise HTTPException(status_code=503, detail="Inference engine not ready")
    try:
        return engine.detect(req.image, req.quality_threshold)
    except Exception as exc:
        logger.warning("detect error: %s", exc)
        raise HTTPException(status_code=400, detail=f"Invalid image: {exc}")


@app.post("/internal/extract", response_model=ExtractResponse)
def extract(req: ExtractRequest, _auth=Depends(verify_internal_api_key)):
    if engine is None:
        raise HTTPException(status_code=503, detail="Inference engine not ready")
    return engine.extract_embedding(
        image_b64=req.image,
        liveness_frames=req.liveness_frames,
        quality_threshold=req.quality_threshold,
        check_liveness=req.check_liveness,
        liveness_threshold=req.liveness_threshold,
    )
