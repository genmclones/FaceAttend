import base64
import importlib.util
import io
import math
from pathlib import Path
from typing import List, Optional, Tuple

import cv2
import dlib
import numpy as np
from PIL import Image, ImageOps

from app.config import settings
from app.schemas import BoundingBox, DetectResponse, ExtractResponse, LivenessMetrics, QualityMetrics


def _resolve_model_dir() -> Path:
    spec = importlib.util.find_spec("face_recognition_models")
    if spec and spec.origin:
        model_dir = Path(spec.origin).parent / "models"
        if model_dir.exists():
            return model_dir
    raise RuntimeError(
        "face_recognition_models package not found. Install it with: pip install face-recognition-models"
    )


def _decode_base64_rgb(data_url: str) -> np.ndarray:
    if not data_url:
        raise ValueError("Empty image payload")
    raw_b64 = data_url.split(",", 1)[1] if "," in data_url else data_url
    img_bytes = base64.b64decode(raw_b64)
    img = Image.open(io.BytesIO(img_bytes))
    img = ImageOps.exif_transpose(img).convert("RGB")
    arr = np.asarray(img, dtype=np.uint8)
    # Limit extreme resolutions for consistent speed while preserving face clarity
    h, w = arr.shape[:2]
    max_dim = 1280
    if max(h, w) > max_dim:
        scale = max_dim / float(max(h, w))
        arr = cv2.resize(arr, (int(w * scale), int(h * scale)), interpolation=cv2.INTER_AREA)
    return np.ascontiguousarray(arr)


def _eye_aspect_ratio(pts: np.ndarray) -> float:
    # pts: 6 (x, y) eye landmark points
    a = np.linalg.norm(pts[1] - pts[5])
    b = np.linalg.norm(pts[2] - pts[4])
    c = np.linalg.norm(pts[0] - pts[3])
    if c < 1e-6:
        return 0.0
    return float((a + b) / (2.0 * c))


class FaceEngine:
    """
    Stateless face detection, quality validation, anti-spoofing liveness evaluation,
    and 128-d embedding extractor using dlib_face_recognition_resnet_model_v1.
    Produces 100% vector-compatible embeddings with legacy face_recognition .pkl files.
    """

    def __init__(self) -> None:
        model_dir = _resolve_model_dir()
        pose_5_path = model_dir / "shape_predictor_5_face_landmarks.dat"
        pose_68_path = model_dir / "shape_predictor_68_face_landmarks.dat"
        resnet_path = model_dir / "dlib_face_recognition_resnet_model_v1.dat"

        for p in (pose_5_path, pose_68_path, resnet_path):
            if not p.exists():
                raise RuntimeError(f"Required dlib model file missing: {p}")

        self.detector = dlib.get_frontal_face_detector()
        self.pose_predictor_5 = dlib.shape_predictor(str(pose_5_path))
        self.pose_predictor_68 = dlib.shape_predictor(str(pose_68_path))
        self.face_encoder = dlib.face_recognition_model_v1(str(resnet_path))
        self.model_version = "dlib_resnet_v1"
        self.ready = True

    def _detect_rects(self, rgb: np.ndarray) -> List[dlib.rectangle]:
        h, w = rgb.shape[:2]
        rects = list(self.detector(rgb, settings.DETECTION_UPSAMPLE))
        # Clamp rectangles within image bounds
        clamped: List[dlib.rectangle] = []
        for r in rects:
            left = max(0, r.left())
            top = max(0, r.top())
            right = min(w, r.right())
            bottom = min(h, r.bottom())
            if right > left + 10 and bottom > top + 10:
                clamped.append(dlib.rectangle(left, top, right, bottom))
        return clamped

    def _evaluate_quality(
        self, rgb: np.ndarray, rect: dlib.rectangle, threshold: float
    ) -> QualityMetrics:
        h, w = rgb.shape[:2]
        crop = rgb[rect.top() : rect.bottom(), rect.left() : rect.right()]
        gray = cv2.cvtColor(crop, cv2.COLOR_RGB2GRAY)

        # 1. Sharpness via Laplacian variance (normalized to [0, 1])
        lap_var = float(cv2.Laplacian(gray, cv2.CV_64F).var())
        sharpness = min(1.0, lap_var / 140.0)

        # 2. Brightness & contrast
        mean_lum = float(np.mean(gray))
        std_lum = float(np.std(gray))
        if mean_lum < 45:
            brightness_score = max(0.0, mean_lum / 45.0 * 0.5)
        elif mean_lum > 225:
            brightness_score = max(0.0, (255.0 - mean_lum) / 30.0 * 0.5)
        else:
            # Ideal range around 90..185
            brightness_score = max(0.35, 1.0 - abs(mean_lum - 135.0) / 150.0)

        # 3. Face area ratio relative to image frame
        face_area = float((rect.right() - rect.left()) * (rect.bottom() - rect.top()))
        frame_area = float(max(1, h * w))
        area_ratio = face_area / frame_area
        if area_ratio < 0.025:
            size_score = max(0.0, area_ratio / 0.025 * 0.4)
        elif area_ratio > 0.65:
            size_score = 0.65
        else:
            size_score = min(1.0, 0.65 + (area_ratio / 0.25) * 0.35)

        # 4. Face centering score
        cx = (rect.left() + rect.right()) / 2.0
        cy = (rect.top() + rect.bottom()) / 2.0
        dx = abs(cx - w / 2.0) / (w / 2.0)
        dy = abs(cy - h / 2.0) / (h / 2.0)
        centered = max(0.0, 1.0 - math.hypot(dx, dy) * 0.85)

        composite = (
            0.35 * sharpness
            + 0.25 * brightness_score
            + 0.25 * size_score
            + 0.15 * centered
        )
        # Small bonus for good contrast
        if std_lum >= 28:
            composite = min(1.0, composite + 0.05)

        issues: List[str] = []
        if sharpness < 0.32:
            issues.append("Gambar terlalu blur — tahan posisi agar fokus")
        if mean_lum < 55:
            issues.append("Pencahayaan terlalu gelap — cari area lebih terang")
        elif mean_lum > 220:
            issues.append("Pencahayaan terlalu silau (overexposed)")
        if area_ratio < 0.03:
            issues.append("Wajah terlalu jauh — dekatkan wajah ke kamera")
        elif area_ratio > 0.62:
            issues.append("Wajah terlalu dekat dengan kamera")
        if centered < 0.45:
            issues.append("Posisikan wajah lebih ke tengah bingkai")

        return QualityMetrics(
            score=round(composite, 4),
            sharpness=round(sharpness, 4),
            brightness=round(mean_lum / 255.0, 4),
            face_area_ratio=round(area_ratio, 4),
            centered_score=round(centered, 4),
            passed=(composite >= threshold and area_ratio >= 0.02 and mean_lum >= 35),
            issues=issues,
        )

    def _evaluate_liveness(
        self,
        rgb: np.ndarray,
        rect: dlib.rectangle,
        liveness_frames: List[str],
        threshold: float,
    ) -> LivenessMetrics:
        checks: List[str] = []
        crop = rgb[rect.top() : rect.bottom(), rect.left() : rect.right()]
        gray = cv2.cvtColor(crop, cv2.COLOR_RGB2GRAY)

        # 1. 68-landmark Eye Aspect Ratio (EAR) & facial geometry
        shape68 = self.pose_predictor_68(rgb, rect)
        pts = np.array([[shape68.part(i).x, shape68.part(i).y] for i in range(68)], dtype=np.float32)
        left_ear = _eye_aspect_ratio(pts[36:42])
        right_ear = _eye_aspect_ratio(pts[42:48])
        avg_ear = (left_ear + right_ear) / 2.0

        ear_score = 0.85 if 0.16 <= avg_ear <= 0.45 else 0.45
        if avg_ear >= 0.18:
            checks.append("Mata terdeteksi alami")
        else:
            checks.append("Mata tampak tertutup atau terhalang")

        # 2. Passive anti-spoofing texture & color distribution analysis
        # Screen replays / flat printed photos often have lower local frequency richness
        # or unnatural specular saturation spikes in HSV/YCrCb
        lap_var = float(cv2.Laplacian(gray, cv2.CV_64F).var())
        hsv = cv2.cvtColor(crop, cv2.COLOR_RGB2HSV)
        ycrcb = cv2.cvtColor(crop, cv2.COLOR_RGB2YCrCb)
        sat_std = float(np.std(hsv[:, :, 1]))
        cr_std = float(np.std(ycrcb[:, :, 1]))
        cb_std = float(np.std(ycrcb[:, :, 2]))

        # High glare fraction (e.g. phone screen reflection)
        glare_ratio = float(np.mean((hsv[:, :, 2] > 245) & (hsv[:, :, 1] < 25)))

        freq_component = min(1.0, lap_var / 90.0)
        color_richness = min(1.0, (sat_std / 30.0 + (cr_std + cb_std) / 18.0) / 2.0)
        glare_penalty = min(0.45, glare_ratio * 2.5)
        texture_score = max(0.0, min(1.0, 0.55 * freq_component + 0.45 * color_richness - glare_penalty))
        if glare_ratio > 0.12:
            checks.append("Terdeteksi pantulan cahaya layar berlebih")
        else:
            checks.append("Tekstur kulit & warna normal")

        # 3. Multi-frame active/passive motion & EAR variation check
        motion_score = 0.70  # neutral baseline when single frame provided
        if liveness_frames:
            valid_diffs: List[float] = []
            ear_values: List[float] = [avg_ear]
            prev_small = cv2.resize(gray, (96, 96)).astype(np.float32)

            for raw_frame in liveness_frames[:3]:
                try:
                    f_rgb = _decode_base64_rgb(raw_frame)
                    f_rects = self._detect_rects(f_rgb)
                    if not f_rects:
                        continue
                    f_rect = max(f_rects, key=lambda r: (r.right() - r.left()) * (r.bottom() - r.top()))
                    f_crop = f_rgb[f_rect.top() : f_rect.bottom(), f_rect.left() : f_rect.right()]
                    f_gray = cv2.cvtColor(f_crop, cv2.COLOR_RGB2GRAY)
                    f_small = cv2.resize(f_gray, (96, 96)).astype(np.float32)
                    mad = float(np.mean(np.abs(f_small - prev_small)))
                    valid_diffs.append(mad)
                    prev_small = f_small

                    f_s68 = self.pose_predictor_68(f_rgb, f_rect)
                    f_pts = np.array([[f_s68.part(i).x, f_s68.part(i).y] for i in range(68)], dtype=np.float32)
                    f_ear = (_eye_aspect_ratio(f_pts[36:42]) + _eye_aspect_ratio(f_pts[42:48])) / 2.0
                    ear_values.append(f_ear)
                except Exception:
                    continue

            if valid_diffs:
                avg_mad = float(np.mean(valid_diffs))
                ear_delta = max(ear_values) - min(ear_values)
                if avg_mad < 0.35 and ear_delta < 0.005:
                    # Completely frozen frame (e.g. virtual static photo injection)
                    motion_score = 0.15
                    checks.append("Frame tampak statis — gerak wajah alami tidak terdeteksi")
                elif avg_mad > 42.0:
                    motion_score = 0.45
                    checks.append("Gerakan terlalu cepat antar frame")
                else:
                    motion_score = min(1.0, 0.72 + min(0.20, avg_mad / 25.0) + min(0.15, ear_delta * 2.0))
                    checks.append("Gerakan mikro alami terverifikasi")
                    if ear_delta >= 0.04:
                        checks.append("Aktivitas kedipan mata terdeteksi")

        composite = 0.40 * texture_score + 0.35 * motion_score + 0.25 * ear_score
        return LivenessMetrics(
            score=round(composite, 4),
            passed=(composite >= threshold),
            eye_aspect_ratio=round(avg_ear, 4),
            texture_score=round(texture_score, 4),
            motion_score=round(motion_score, 4),
            checks=checks,
        )

    def detect(self, image_b64: str, quality_threshold: float = 0.60) -> DetectResponse:
        rgb = _decode_base64_rgb(image_b64)
        h, w = rgb.shape[:2]
        rects = self._detect_rects(rgb)

        boxes = [
            BoundingBox(top=r.top(), right=r.right(), bottom=r.bottom(), left=r.left())
            for r in rects
        ]

        if len(rects) == 0:
            return DetectResponse(
                face_count=0,
                face_found=False,
                single_face=False,
                image_width=w,
                image_height=h,
                boxes=[],
                guidance="Tidak ada wajah terdeteksi. Arahkan wajah ke kamera.",
            )

        if len(rects) > 1:
            return DetectResponse(
                face_count=len(rects),
                face_found=True,
                single_face=False,
                image_width=w,
                image_height=h,
                boxes=boxes,
                guidance=f"Terdeteksi {len(rects)} wajah. Pastikan hanya satu orang di depan kamera.",
            )

        rect = rects[0]
        quality = self._evaluate_quality(rgb, rect, quality_threshold)
        liveness = self._evaluate_liveness(rgb, rect, [], 0.50)

        if quality.passed:
            guidance = "Wajah terdeteksi dengan baik. Siap mengambil gambar!"
        elif quality.issues:
            guidance = quality.issues[0]
        else:
            guidance = "Posisikan wajah lurus menghadap kamera dengan pencahayaan cukup."

        return DetectResponse(
            face_count=1,
            face_found=True,
            single_face=True,
            image_width=w,
            image_height=h,
            boxes=boxes,
            quality=quality,
            liveness=liveness,
            guidance=guidance,
        )

    def extract_embedding(
        self,
        image_b64: str,
        liveness_frames: List[str],
        quality_threshold: float = 0.60,
        check_liveness: bool = True,
        liveness_threshold: float = 0.50,
    ) -> ExtractResponse:
        try:
            rgb = _decode_base64_rgb(image_b64)
        except Exception as exc:
            return ExtractResponse(
                success=False,
                error_code="INVALID_IMAGE",
                message=f"Gambar tidak dapat diproses: {exc}",
            )

        rects = self._detect_rects(rgb)
        if len(rects) == 0:
            return ExtractResponse(
                success=False,
                error_code="NO_FACE_DETECTED",
                message="Tidak ada wajah terdeteksi pada gambar.",
                face_count=0,
            )
        if len(rects) > 1:
            return ExtractResponse(
                success=False,
                error_code="MULTIPLE_FACES",
                message=f"Terdeteksi {len(rects)} wajah. Pastikan hanya ada satu orang di depan kamera.",
                face_count=len(rects),
            )

        rect = rects[0]
        box = BoundingBox(top=rect.top(), right=rect.right(), bottom=rect.bottom(), left=rect.left())
        quality = self._evaluate_quality(rgb, rect, quality_threshold)
        liveness = (
            self._evaluate_liveness(rgb, rect, liveness_frames, liveness_threshold)
            if check_liveness
            else None
        )

        # Compute exact 128-d dlib ResNet embedding using 5-point landmark alignment
        # (matches face_recognition.face_encodings(..., model="small") 100%)
        shape5 = self.pose_predictor_5(rgb, rect)
        descriptor = self.face_encoder.compute_face_descriptor(
            rgb, shape5, settings.ENCODING_JITTERS
        )
        embedding = [float(x) for x in descriptor]

        return ExtractResponse(
            success=True,
            face_count=1,
            embedding=embedding,
            embedding_dim=len(embedding),
            model_version=self.model_version,
            box=box,
            quality=quality,
            liveness=liveness,
        )
