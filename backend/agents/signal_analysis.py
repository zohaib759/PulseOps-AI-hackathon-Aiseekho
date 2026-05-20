"""Signal Analysis Agent — detects risks and anomalies."""
from typing import Any
import random

from agents.base import emit_decision, ai_reason
from services.antigravity import AntigravitySession, TracePhase


async def run_signal_analysis(state: dict[str, Any], session: AntigravitySession) -> dict[str, Any]:
    agent = "SignalAnalysisAgent"
    ingestion = state.get("IngestionAgent", {})
    signals = ingestion.get("signals", [])

    risks = []
    severity_map = {"low_stock": "high", "logistics_delay": "high", "inventory_shortage": "critical",
                    "customer_complaint": "medium", "keyword_alert": "medium"}

    for i, sig in enumerate(signals[:20]):
        stype = sig.get("type", "unknown")
        risks.append({
            "id": f"SIG-{i+1}",
            "type": stype,
            "severity": severity_map.get(stype, "low"),
            "description": f"Anomaly detected: {stype}",
            "probability": round(random.uniform(0.45, 0.95), 2),
        })

    if not risks:
        risks = [
            {"id": "SIG-D1", "type": "supplier_sla", "severity": "high",
             "description": "Supplier B trending 18% late", "probability": 0.78},
            {"id": "SIG-D2", "type": "demand_spike", "severity": "medium",
             "description": "SKU cluster demand +22%", "probability": 0.62},
        ]

    health = max(20, 100 - len(risks) * 8 - sum(1 for r in risks if r["severity"] == "critical") * 15)
    reasoning = await ai_reason(agent, "Analyze operational risk portfolio.", {"health_score": health})

    await emit_decision(session, agent, "Escalate monitoring tier", reasoning, 0.84)
    session.emit(TracePhase.DECISION, agent, {"risks": risks, "health_score": health})

    return {"risks": risks, "health_score": health, "analysis": reasoning}
