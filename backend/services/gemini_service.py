"""
Gemini API integration with mock fallback for hackathon demos.
Set USE_MOCK_AI=false and GEMINI_API_KEY to enable live calls.
"""
import json
from typing import Any

import httpx

from services.config import get_settings
from services.logger import logger

_settings = get_settings()
GEMINI_URL = (
    f"https://generativelanguage.googleapis.com/v1beta/models/"
    f"{_settings.gemini_model}:generateContent"
)


async def generate(prompt: str, context: dict[str, Any] | None = None) -> str:
    """Generate AI text — mock when key missing or USE_MOCK_AI=true."""
    if _settings.use_mock_ai or not _settings.gemini_api_key:
        return _mock_response(prompt, context)

    payload = {
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.4, "maxOutputTokens": 2048},
    }
    try:
        async with httpx.AsyncClient(timeout=60.0) as client:
            resp = await client.post(
                GEMINI_URL,
                params={"key": _settings.gemini_api_key},
                json=payload,
            )
            resp.raise_for_status()
            data = resp.json()
            return data["candidates"][0]["content"]["parts"][0]["text"]
    except Exception as exc:
        logger.warning("Gemini call failed, using mock: %s", exc)
        return _mock_response(prompt, context)


def _mock_response(prompt: str, context: dict | None) -> str:
    """Believable COO-style reasoning for demos."""
    ctx = context or {}
    agent = ctx.get("agent", "PulseOps")
    return (
        f"[{agent} Mock Reasoning] Based on operational signals, "
        f"priority escalation recommended. Key factors: "
        f"inventory variance {ctx.get('inventory_risk', 0.72):.0%}, "
        f"supplier reliability {ctx.get('supplier_score', 0.61):.0%}. "
        f"Suggested mitigations: reroute logistics hub B, "
        f"activate backup supplier tier-2, notify customer success. "
        f"Confidence: {ctx.get('confidence', 0.87):.0%}."
    )


async def generate_structured(prompt: str, schema_hint: str, context: dict | None = None) -> dict:
    """Return parsed JSON dict — mock provides rich structured output."""
    if _settings.use_mock_ai or not _settings.gemini_api_key:
        return _mock_structured(context)
    text = await generate(f"{prompt}\n\nRespond ONLY with valid JSON. Schema: {schema_hint}", context)
    try:
        start = text.find("{")
        end = text.rfind("}") + 1
        return json.loads(text[start:end])
    except json.JSONDecodeError:
        return _mock_structured(context)


def _mock_structured(context: dict | None) -> dict:
    ctx = context or {}
    return {
        "summary": "Multi-source operational stress detected across supply and fulfillment.",
        "health_score": ctx.get("health_score", 62),
        "risks": [
            {"id": "R1", "title": "Supplier SLA breach", "severity": "high", "probability": 0.78},
            {"id": "R2", "title": "Warehouse stockout SKU-4421", "severity": "critical", "probability": 0.91},
            {"id": "R3", "title": "Complaint velocity spike", "severity": "medium", "probability": 0.55},
        ],
        "confidence": 0.86,
    }
