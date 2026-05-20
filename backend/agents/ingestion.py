"""Ingestion Agent — reads uploaded sources and extracts operational signals."""
from typing import Any

from agents.base import emit_observation, ai_reason
from services.antigravity import AntigravitySession, TracePhase


async def run_ingestion(state: dict[str, Any], session: AntigravitySession) -> dict[str, Any]:
    agent = "IngestionAgent"
    sources = state.get("parsed_sources", [])
    all_signals: list[dict] = []

    for src in sources:
        signals = src.get("signals", [])
        all_signals.extend(signals)
        await emit_observation(
            session,
            agent,
            f"Ingested {src.get('type', 'unknown')} with {len(signals)} signals",
            {"filename": src.get("filename"), "row_count": src.get("row_count")},
        )

    # Merge dataset mock signals if no uploads
    if not all_signals:
        all_signals = state.get("mock_signals", [])

    reasoning = await ai_reason(
        agent,
        "Summarize operational signals from warehouse and supplier data.",
        {"signal_count": len(all_signals)},
    )

    session.emit(
        TracePhase.OBSERVATION,
        agent,
        {"message": "Signal extraction complete", "total_signals": len(all_signals), "ai": reasoning[:200]},
    )

    return {
        "signals": all_signals,
        "source_count": len(sources) or 1,
        "ingestion_summary": reasoning,
    }
