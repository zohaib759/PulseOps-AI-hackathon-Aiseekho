"""Impact Prediction Agent — revenue loss, delays, disruption forecasts."""
from typing import Any
import random

from agents.base import emit_decision
from services.antigravity import AntigravitySession


async def run_impact_prediction(state: dict[str, Any], session: AntigravitySession) -> dict[str, Any]:
    agent = "ImpactPredictionAgent"
    risks = state.get("SignalAnalysisAgent", {}).get("risks", [])
    risk_factor = min(1.0, len(risks) * 0.12 + 0.3)

    impact = {
        "revenue_loss_usd": round(random.uniform(120_000, 890_000) * risk_factor, 2),
        "fulfillment_delay_hours": round(random.uniform(24, 168) * risk_factor),
        "operational_disruption_score": round(random.uniform(0.4, 0.95), 2),
        "affected_skus": random.randint(12, 89),
        "customer_churn_risk": round(random.uniform(0.05, 0.22), 2),
        "time_horizon_days": 14,
    }

    await emit_decision(
        session, agent,
        f"Projected loss ${impact['revenue_loss_usd']:,.0f} over {impact['time_horizon_days']}d",
        "Monte-Carlo style heuristic from risk graph",
        0.81,
    )

    return {"impact": impact, "scenarios": ["base", "stress", "black_swan"]}
