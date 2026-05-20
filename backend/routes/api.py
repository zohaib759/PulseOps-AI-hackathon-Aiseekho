"""FastAPI route handlers."""
from pathlib import Path
from typing import Any
import uuid
import aiofiles
from fastapi import APIRouter, File, UploadFile, Query

from services.file_parser import parse_file
from services.logger import read_traces, clear_traces
from services.mock_data import get_dashboard_seed
from services.orchestrator import run_full_analysis, run_scenario_simulation
from simulations.engine import list_scenarios

router = APIRouter()
UPLOAD_DIR = Path(__file__).resolve().parent.parent / "uploads"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

_stored_files: list[dict[str, Any]] = []


@router.get("/")
async def root() -> dict:
    return {
        "service": "PulseOps AI",
        "tagline": "Autonomous Business Crisis Intelligence & Operations",
        "version": "1.0.0",
        "endpoints": ["/", "/upload", "/analyze", "/simulate", "/logs", "/dashboard", "/scenarios"],
        "agents": [
            "IngestionAgent", "SignalAnalysisAgent", "ContradictionDetectionAgent",
            "ImpactPredictionAgent", "PlanningAgent", "ExecutionAgent",
            "RecoveryAgent", "ReportingAgent",
        ],
    }


@router.get("/dashboard")
async def dashboard() -> dict:
    return get_dashboard_seed()


@router.get("/scenarios")
async def scenarios() -> dict:
    return {"scenarios": list_scenarios()}


@router.post("/upload")
async def upload(files: list[UploadFile] = File(...)) -> dict:
    parsed = []
    for f in files:
        content = await f.read()
        safe_name = f"{uuid.uuid4().hex[:8]}_{f.filename}"
        dest = UPLOAD_DIR / safe_name
        async with aiofiles.open(dest, "wb") as out:
            await out.write(content)
        result = parse_file(dest, content)
        result["filename"] = f.filename
        result["stored_as"] = safe_name
        parsed.append(result)
        _stored_files.append({"name": f.filename, "path": str(dest), "type": result.get("type")})
    return {"uploaded": len(parsed), "files": _stored_files, "parsed": parsed}


@router.post("/analyze")
async def analyze(
    simulate_failure: bool = Query(False, description="Inject execution failure for recovery demo"),
) -> dict:
    parsed = []
    for meta in _stored_files:
        path = Path(meta["path"])
        if path.exists():
            content = path.read_bytes()
            parsed.append(parse_file(path, content))
    result = await run_full_analysis(parsed, simulate_failure=simulate_failure)
    return result


@router.post("/simulate")
async def simulate(
    scenario_id: str = Query("supplier_failure"),
    inject_failure: bool = Query(True),
) -> dict:
    return await run_scenario_simulation(scenario_id, inject_failure)


@router.get("/logs")
async def logs(limit: int = Query(200, ge=1, le=1000), clear: bool = False) -> dict:
    if clear:
        clear_traces()
        return {"cleared": True, "traces": []}
    traces = read_traces(limit=limit)
    return {"count": len(traces), "traces": traces}
