"""Shared agent utilities."""
from typing import Any

from services.antigravity import AntigravitySession, TracePhase
from services.gemini_service import generate


async def emit_observation(
    session: AntigravitySession, agent: str, message: str, data: dict | None = None
) -> None:
    session.emit(
        TracePhase.OBSERVATION,
        agent,
        {"message": message, **(data or {})},
    )


async def emit_decision(
    session: AntigravitySession, agent: str, decision: str, rationale: str, score: float = 0.0
) -> None:
    session.emit(
        TracePhase.DECISION,
        agent,
        {"decision": decision, "rationale": rationale, "confidence": score},
    )


async def ai_reason(agent: str, prompt: str, context: dict[str, Any]) -> str:
    ctx = {**context, "agent": agent}
    return await generate(prompt, ctx)
