"""
PulseOps AI — FastAPI entry point.
Autonomous Business Crisis Intelligence & Operations System.
"""
import sys
from pathlib import Path

# Ensure `backend/` is on sys.path when started via uvicorn from this folder
_BACKEND_DIR = Path(__file__).resolve().parent
if str(_BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(_BACKEND_DIR))

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routes.api import router
from services.config import get_settings

settings = get_settings()

app = FastAPI(
    title=settings.app_name,
    description="AI-powered multi-agent operational intelligence platform",
    version=settings.app_version,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(router)


@app.on_event("startup")
async def startup() -> None:
    from pathlib import Path
    Path("uploads").mkdir(exist_ok=True)
    Path("logs").mkdir(exist_ok=True)


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
