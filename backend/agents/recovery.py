"""Recovery Agent — API failures, invalid actions, rollback plans."""
from typing import Any

from services.antigravity import AntigravitySession, TracePhase


async def recovery_handler(
    state: dict[str, Any],
    session: AntigravitySession,
    failed_agent: str,
    exc: Exception,
) -> None:
    await run_recovery(state, session, failed_agent=failed_agent, error=str(exc))


async def run_recovery(
    state: dict[str, Any],
    session: AntigravitySession,
    failed_agent: str | None = None,
    error: str | None = None,
) -> dict[str, Any]:
    agent = "RecoveryAgent"
    rollback = [
        {"action": "Revert partial inventory holds", "status": "simulated"},
        {"action": "Cancel pending supplier PO draft", "status": "simulated"},
        {"action": "Restore previous routing table v12", "status": "simulated"},
    ]

    recovery_workflow = [
        {"phase": "detect", "detail": error or "Execution step failure detected"},
        {"phase": "isolate", "detail": "Quarantine failed integration endpoint"},
        {"phase": "rollback", "detail": "Apply rollback plan R-2024-OPS-7"},
        {"phase": "retry", "detail": "Retry with degraded mode + cache"},
        {"phase": "verify", "detail": "Health check passed on mock endpoints"},
    ]

    for step in recovery_workflow:
        session.emit(TracePhase.RECOVERY, agent, step)

    session.emit(
        TracePhase.OUTCOME,
        agent,
        {"message": "Recovery workflow complete", "failed_agent": failed_agent},
    )

    return {
        "rollback_plan": rollback,
        "recovery_workflow": recovery_workflow,
        "recovered": True,
    }
