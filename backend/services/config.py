"""Application configuration — env-driven with hackathon-safe defaults."""
from functools import lru_cache
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "PulseOps AI"
    app_version: str = "1.0.0"
    gemini_api_key: str = ""
    gemini_model: str = "gemini-2.0-flash"
    use_mock_ai: bool = True
    antigravity_enabled: bool = True
    upload_dir: str = "uploads"
    log_dir: str = "logs"
    datasets_dir: str = "../datasets"

    class Config:
        env_file = ".env"
        extra = "ignore"


@lru_cache
def get_settings() -> Settings:
    return Settings()
