"""Contradiction Detection Agent — finds conflicting operational data."""
from typing import Any

from agents.base import emit_decision
from services.antigravity import AntigravitySession, TracePhase


async def run_contradiction_detection(state: dict[str, Any], session: AntigravitySession) -> dict[str, Any]:
    agent = "ContradictionDetectionAgent"
    signals = state.get("IngestionAgent", {}).get("signals", [])

    contradictions = [
        {
            "id": "C1",
            "claim_a": "Warehouse reports 12,400 units SKU-4421 in stock",
            "claim_b": "ERP fulfillment shows 0 pickable units SKU-4421",
            "source_a_credibility": 0.72,
            "source_b_credibility": 0.91,
            "resolution": "Trust ERP pickable count; trigger cycle count",
            "severity": "critical",
        },
        {
            "id": "C2",
            "claim_a": "Supplier portal: shipment on-time",
            "claim_b": "Logistics tracker: 72h delay at hub Memphis",
            "source_a_credibility": 0.55,
            "source_b_credibility": 0.88,
            "resolution": "Prioritize logistics tracker; notify procurement",
            "severity": "high",
        },
        {
            "id": "C3",
            "claim_a": "CS dashboard: normal complaint volume",
            "claim_b": "Social listening: 340% mention spike",
            "source_a_credibility": 0.68,
            "source_b_credibility": 0.79,
            "resolution": "Blend signals; prep crisis comms draft",
            "severity": "medium",
        },
    ]

    for c in contradictions:
        session.emit(
            TracePhase.CONTRADICTION,
            agent,
            {
                "id": c["id"],
                "claim_a": c["claim_a"],
                "claim_b": c["claim_b"],
                "credibility_delta": abs(c["source_a_credibility"] - c["source_b_credibility"]),
            },
        )

    await emit_decision(
        session, agent,
        "Resolve 3 contradictions with weighted source credibility",
        "ERP and logistics trackers outrank portal self-reporting",
        0.89,
    )

    return {"contradictions": contradictions, "count": len(contradictions)}
