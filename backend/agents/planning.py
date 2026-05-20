"""Planning Agent — action chains and fallback plans."""
from typing import Any

from agents.base import emit_decision
from services.antigravity import AntigravitySession, TracePhase


async def run_planning(state: dict[str, Any], session: AntigravitySession) -> dict[str, Any]:
    agent = "PlanningAgent"
    impact = state.get("ImpactPredictionAgent", {}).get("impact", {})

    action_chain = [
        {"step": 1, "action": "Freeze non-critical SKU transfers", "owner": "Ops", "eta_hours": 2},
        {"step": 2, "action": "Activate backup supplier Acme-Tier2", "owner": "Procurement", "eta_hours": 8},
        {"step": 3, "action": "Reroute shipments via Hub-Dallas", "owner": "Logistics", "eta_hours": 12},
        {"step": 4, "action": "Deploy proactive CS macro to affected orders", "owner": "CX", "eta_hours": 4},
        {"step": 5, "action": "Executive war-room briefing", "owner": "COO", "eta_hours": 1},
    ]

    fallback_plans = [
        {"trigger": "supplier_activation_fails", "plan": "Emergency air freight partial SKU set"},
        {"trigger": "hub_overcapacity", "plan": "Split to Hub-Chicago + 3PL overflow"},
        {"trigger": "api_outage", "plan": "Manual runbook + offline reconciliation"},
    ]

    for step in action_chain:
        session.emit(
            TracePhase.ACTION,
            agent,
            {"step": step["step"], "action": step["action"], "owner": step["owner"]},
        )

    await emit_decision(
        session, agent,
        "Execute 5-step crisis action chain",
        f"Minimize ${impact.get('revenue_loss_usd', 0):,.0f} projected loss",
        0.87,
    )

    return {"action_chain": action_chain, "fallback_plans": fallback_plans}
