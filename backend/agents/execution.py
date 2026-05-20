"""Execution Agent — simulates operational execution of action chains."""
from typing import Any
import random

from services.antigravity import AntigravitySession, TracePhase


async def run_execution(state: dict[str, Any], session: AntigravitySession) -> dict[str, Any]:
    agent = "ExecutionAgent"
    chain = state.get("PlanningAgent", {}).get("action_chain", [])
    simulate_failure = state.get("simulate_failure", False)

    results = []
    for step in chain:
        success = random.random() > (0.25 if simulate_failure else 0.08)
        result = {
            **step,
            "status": "completed" if success else "failed",
            "simulated_latency_ms": random.randint(120, 2400),
        }
        results.append(result)
        session.emit(
            TracePhase.ACTION,
            agent,
            {
                "step": step["step"],
                "action": step["action"],
                "status": result["status"],
                "message": f"Simulated execution: {step['action']}",
            },
        )
        if not success:
            session.emit(
                TracePhase.FAILURE,
                agent,
                {"step": step["step"], "error": "Simulated API timeout / vendor reject"},
            )
            state["execution_failure"] = True
            break

    return {"execution_results": results, "completed_steps": sum(1 for r in results if r["status"] == "completed")}
