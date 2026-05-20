"""Reporting Agent — final traces, metrics, executive summary."""
from typing import Any
from datetime import datetime, timezone

from services.antigravity import AntigravitySession, TracePhase


async def run_reporting(state: dict[str, Any], session: AntigravitySession) -> dict[str, Any]:
    agent = "ReportingAgent"
    signal = state.get("SignalAnalysisAgent", {})
    impact = state.get("ImpactPredictionAgent", {}).get("impact", {})
    planning = state.get("PlanningAgent", {})
    execution = state.get("ExecutionAgent", {})
    recovery = state.get("RecoveryAgent", {})

    metrics = {
        "health_score": signal.get("health_score", 65),
        "active_risks": len(signal.get("risks", [])),
        "contradictions": state.get("ContradictionDetectionAgent", {}).get("count", 0),
        "projected_loss_usd": impact.get("revenue_loss_usd", 0),
        "actions_planned": len(planning.get("action_chain", [])),
        "actions_executed": execution.get("completed_steps", 0),
        "recovery_invoked": bool(recovery),
        "supply_chain_status": "degraded" if signal.get("health_score", 100) < 70 else "stable",
        "generated_at": datetime.now(timezone.utc).isoformat(),
    }

    alerts = [
        {"level": "critical", "message": "SKU-4421 stock contradiction unresolved > 4h"},
        {"level": "warning", "message": "Supplier B SLA breach probability 78%"},
        {"level": "info", "message": "Recovery workflow available if execution fails"},
    ]

    timeline = [
        {"agent": "IngestionAgent", "event": "Sources processed", "t": 0},
        {"agent": "SignalAnalysisAgent", "event": f"Health score {metrics['health_score']}", "t": 1},
        {"agent": "ContradictionDetectionAgent", "event": f"{metrics['contradictions']} conflicts", "t": 2},
        {"agent": "ImpactPredictionAgent", "event": f"${metrics['projected_loss_usd']:,.0f} at risk", "t": 3},
        {"agent": "PlanningAgent", "event": "Action chain ready", "t": 4},
        {"agent": "ExecutionAgent", "event": "Simulation run", "t": 5},
        {"agent": "ReportingAgent", "event": "Report generated", "t": 6},
    ]

    session.emit(
        TracePhase.OUTCOME,
        agent,
        {"message": "Executive report ready", "metrics": metrics},
    )

    return {
        "metrics": metrics,
        "alerts": alerts,
        "timeline": timeline,
        "kpis": {
            "otif_percent": 87.2,
            "inventory_accuracy": 94.1,
            "mean_resolution_hours": 18.5,
            "supplier_score": 0.73,
            "complaint_rate_per_1k": 4.2,
        },
    }
