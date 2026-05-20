"""Local mock storage for uploads, analysis results, and traces."""

from __future__ import annotations

import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from config import settings

BASE = Path(__file__).resolve().parent.parent
UPLOADS = BASE / settings.upload_dir
STATE_FILE = BASE / "data" / "state.json"


def _ensure_dirs() -> None:
    UPLOADS.mkdir(parents=True, exist_ok=True)
    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)


def load_state() -> dict[str, Any]:
    _ensure_dirs()
    if STATE_FILE.exists():
        return json.loads(STATE_FILE.read_text(encoding="utf-8"))
    return {
        "uploads": [],
        "latest_analysis": None,
        "latest_simulation": None,
        "dashboard": None,
    }


def save_state(state: dict[str, Any]) -> None:
    _ensure_dirs()
    STATE_FILE.write_text(json.dumps(state, indent=2, default=str), encoding="utf-8")


def append_log(entry: dict[str, Any]) -> None:
    _ensure_dirs()
    log_path = BASE / settings.logs_dir / "pulseops.jsonl"
    log_path.parent.mkdir(parents=True, exist_ok=True)
    entry["timestamp"] = datetime.now(timezone.utc).isoformat()
    with log_path.open("a", encoding="utf-8") as f:
        f.write(json.dumps(entry, default=str) + "\n")


def read_logs(limit: int = 100) -> list[dict[str, Any]]:
    log_path = BASE / settings.logs_dir / "pulseops.jsonl"
    if not log_path.exists():
        return []
    lines = log_path.read_text(encoding="utf-8").strip().splitlines()
    entries = [json.loads(line) for line in lines[-limit:]]
    return list(reversed(entries))
