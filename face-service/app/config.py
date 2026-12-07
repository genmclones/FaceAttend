import os
from dotenv import load_dotenv

load_dotenv()


class Settings:
    HOST: str = os.getenv("FACE_SERVICE_HOST", "127.0.0.1")
    PORT: int = int(os.getenv("FACE_SERVICE_PORT", "8001"))
    API_KEY: str = os.getenv("FACE_SERVICE_API_KEY", "dev-internal-face-key")
    DETECTION_UPSAMPLE: int = int(os.getenv("FACE_DETECTION_UPSAMPLE", "1"))
    ENCODING_JITTERS: int = int(os.getenv("FACE_ENCODING_JITTERS", "1"))


settings = Settings()
