"""Structured logging for agent traces and API events."""
import json
import logging
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from services.config import get_settings

_settings = get_settings()
LOG_DIR = Path(__file__).resolve().parent.parent / _settings.log_dir
LOG_DIR.mkdir(parents=True, exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
)
logger = logging.getLogger("pulseops")


def append_trace(event: dict[str, Any]) -> None:
    """Append a trace event to the session log file (JSONL)."""
    event.setdefault("timestamp", datetime.now(timezone.utc).isoformat())
    log_file = LOG_DIR / "trace.jsonl"
    with open(log_file, "a", encoding="utf-8") as f:
        f.write(json.dumps(event, default=str) + "\n")


def read_traces(limit: int = 200) -> list[dict]:
    log_file = LOG_DIR / "trace.jsonl"
    if not log_file.exists():
        return []
    lines = log_file.read_text(encoding="utf-8").strip().splitlines()
    traces = [json.loads(line) for line in lines[-limit:]]
    return traces


def clear_traces() -> None:
    log_file = LOG_DIR / "trace.jsonl"
    if log_file.exists():
        log_file.unlink()
