"""Multi-agent operational intelligence pipeline."""
from agents.ingestion import run_ingestion
from agents.signal_analysis import run_signal_analysis
from agents.contradiction import run_contradiction_detection
from agents.impact import run_impact_prediction
from agents.planning import run_planning
from agents.execution import run_execution
from agents.recovery import run_recovery, recovery_handler
from agents.reporting import run_reporting

AGENT_PIPELINE = [
    ("IngestionAgent", run_ingestion),
    ("SignalAnalysisAgent", run_signal_analysis),
    ("ContradictionDetectionAgent", run_contradiction_detection),
    ("ImpactPredictionAgent", run_impact_prediction),
    ("PlanningAgent", run_planning),
    ("ExecutionAgent", run_execution),
    ("ReportingAgent", run_reporting),
]

__all__ = [
    "AGENT_PIPELINE",
    "run_recovery",
    "recovery_handler",
]
