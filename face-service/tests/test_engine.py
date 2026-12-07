import base64
import io
import os
import sys
from pathlib import Path

from fastapi.testclient import TestClient
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
os.environ.setdefault("FACE_SERVICE_API_KEY", "face-attendance-internal-secret-key-2026")

from app.config import settings  # noqa: E402
from app.main import app  # noqa: E402


def _make_blank_image_b64() -> str:
    img = Image.new("RGB", (320, 240), color=(128, 128, 128))
    buf = io.BytesIO()
    img.save(buf, format="JPEG")
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode("ascii")


def test_internal_api_key_enforced():
    with TestClient(app) as client:
        r = client.get("/internal/health")
        assert r.status_code == 401


def test_health_ready_with_dlib_model():
    with TestClient(app) as client:
        r = client.get("/internal/health", headers={"X-Internal-API-Key": settings.API_KEY})
        assert r.status_code == 200
        data = r.json()
        assert data["ready"] is True
        assert data["model"] == "dlib_resnet_v1"
        assert data["embedding_dim"] == 128


def test_detect_and_extract_no_face():
    blank = _make_blank_image_b64()
    headers = {"X-Internal-API-Key": settings.API_KEY}
    with TestClient(app) as client:
        r_det = client.post("/internal/detect", json={"image": blank}, headers=headers)
        assert r_det.status_code == 200
        assert r_det.json()["face_found"] is False
        assert r_det.json()["face_count"] == 0

        r_ext = client.post("/internal/extract", json={"image": blank}, headers=headers)
        assert r_ext.status_code == 200
        body = r_ext.json()
        assert body["success"] is False
        assert body["error_code"] == "NO_FACE_DETECTED"
