"""
Google Antigravity-style orchestration layer.
Coordinates multi-agent workflows with trace emission and failure hooks.
"""
from dataclasses import dataclass, field
from datetime import datetime, timezone
from enum import Enum
from typing import Any, Callable, Awaitable
import uuid

from services.config import get_settings
from services.logger import append_trace, logger

_settings = get_settings()


class TracePhase(str, Enum):
    OBSERVATION = "observation"
    CONTRADICTION = "contradiction"
    DECISION = "decision"
    ACTION = "action"
    TOOL_CALL = "tool_call"
    FAILURE = "failure"
    RECOVERY = "recovery"
    OUTCOME = "outcome"


@dataclass
class AntigravitySession:
    session_id: str = field(default_factory=lambda: str(uuid.uuid4())[:8])
    started_at: str = field(
        default_factory=lambda: datetime.now(timezone.utc).isoformat()
    )
    phases: list[dict[str, Any]] = field(default_factory=list)
    status: str = "running"

    def emit(self, phase: TracePhase, agent: str, payload: dict[str, Any]) -> None:
        entry = {
            "session_id": self.session_id,
            "phase": phase.value,
            "agent": agent,
            "payload": payload,
            "timestamp": datetime.now(timezone.utc).isoformat(),
        }
        self.phases.append(entry)
        append_trace(entry)
        logger.info("Antigravity [%s] %s: %s", phase.value, agent, payload.get("message", ""))


class AntigravityOrchestrator:
    """Runs agent pipeline with tracing and recovery on failure."""

    def __init__(self):
        self.session: AntigravitySession | None = None

    def start_session(self) -> AntigravitySession:
        self.session = AntigravitySession()
        if _settings.antigravity_enabled:
            self.session.emit(
                TracePhase.OBSERVATION,
                "Antigravity",
                {"message": "Orchestration session started", "mode": "autonomous"},
            )
        return self.session

    async def run_pipeline(
        self,
        steps: list[tuple[str, Callable[..., Awaitable[Any]]]],
        shared_state: dict[str, Any],
    ) -> dict[str, Any]:
        session = self.start_session()
        for agent_name, step_fn in steps:
            try:
                session.emit(
                    TracePhase.TOOL_CALL,
                    agent_name,
                    {"message": f"Invoking {agent_name}", "tools": ["analyze", "score"]},
                )
                result = await step_fn(shared_state, session)
                shared_state[agent_name] = result
                session.emit(
                    TracePhase.OUTCOME,
                    agent_name,
                    {"message": f"{agent_name} completed", "keys": list(result.keys())[:5]},
                )
            except Exception as exc:
                session.emit(
                    TracePhase.FAILURE,
                    agent_name,
                    {"message": str(exc), "recoverable": True},
                )
                shared_state["last_error"] = str(exc)
                # Recovery hook — delegate to recovery agent if present
                recovery = shared_state.get("_recovery_handler")
                if recovery:
                    await recovery(shared_state, session, agent_name, exc)
                else:
                    session.status = "degraded"
        session.status = "completed"
        session.emit(
            TracePhase.OUTCOME,
            "Antigravity",
            {"message": "Pipeline complete", "status": session.status},
        )
        shared_state["trace"] = session.phases
        shared_state["session_id"] = session.session_id
        return shared_state


orchestrator = AntigravityOrchestrator()
