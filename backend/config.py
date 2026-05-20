"""Application configuration for PulseOps AI backend."""

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "PulseOps AI"
    api_version: str = "1.0.0"
    gemini_api_key: str = ""
    gemini_model: str = "gemini-2.0-flash"
    use_gemini: bool = False  # Set True when GEMINI_API_KEY is configured
    upload_dir: str = "uploads"
    logs_dir: str = "logs"
    mock_mode: bool = True

    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"


settings = Settings()
