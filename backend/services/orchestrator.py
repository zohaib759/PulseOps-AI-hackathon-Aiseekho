"""High-level analyze + simulate orchestration."""
from typing import Any

from agents import AGENT_PIPELINE, recovery_handler
from agents.recovery import run_recovery
from services.antigravity import orchestrator
from services.mock_data import load_mock_signals, get_dashboard_seed
from simulations.engine import run_simulation, list_scenarios


async def run_full_analysis(
    parsed_sources: list[dict],
    simulate_failure: bool = False,
) -> dict[str, Any]:
    state: dict[str, Any] = {
        "parsed_sources": parsed_sources,
        "mock_signals": load_mock_signals(),
        "simulate_failure": simulate_failure,
        "_recovery_handler": recovery_handler,
    }

    await orchestrator.run_pipeline(AGENT_PIPELINE, state)

    if state.get("execution_failure"):
        recovery_result = await run_recovery(
            state,
            orchestrator.session,  # type: ignore
            failed_agent="ExecutionAgent",
            error="Simulated execution failure",
        )
        state["RecoveryAgent"] = recovery_result
        # Re-run reporting with recovery context
        from agents.reporting import run_reporting
        if orchestrator.session:
            state["ReportingAgent"] = await run_reporting(state, orchestrator.session)

    reporting = state.get("ReportingAgent", {})
    return {
        "session_id": state.get("session_id"),
        "trace": state.get("trace", []),
        "ingestion": state.get("IngestionAgent"),
        "signals": state.get("SignalAnalysisAgent"),
        "contradictions": state.get("ContradictionDetectionAgent"),
        "impact": state.get("ImpactPredictionAgent"),
        "planning": state.get("PlanningAgent"),
        "execution": state.get("ExecutionAgent"),
        "recovery": state.get("RecoveryAgent"),
        "report": reporting,
        "dashboard": {
            **get_dashboard_seed(),
            "health_score": reporting.get("metrics", {}).get("health_score", 62),
        },
    }


async def run_scenario_simulation(scenario_id: str, inject_failure: bool) -> dict[str, Any]:
    sim = run_simulation(scenario_id, inject_failure)
    analysis = await run_full_analysis([], simulate_failure=inject_failure)
    return {"simulation": sim, "analysis": analysis, "scenarios": list_scenarios()}
