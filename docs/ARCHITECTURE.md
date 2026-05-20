# PulseOps AI — Architecture

## System Overview

```mermaid
flowchart TB
    subgraph Client
        FL[Flutter App]
    end
    subgraph API
        FA[FastAPI]
        UP[Upload Parser]
        OR[Orchestrator]
    end
    subgraph Agents
        A1[Ingestion]
        A2[Signal Analysis]
        A3[Contradiction]
        A4[Impact]
        A5[Planning]
        A6[Execution]
        A7[Recovery]
        A8[Reporting]
    end
    AG[Antigravity Tracer]
    GEM[Gemini Service]
    SIM[Simulation Engine]

    FL --> FA
    FA --> UP
    FA --> OR
    OR --> AG
    OR --> A1 --> A2 --> A3 --> A4 --> A5 --> A6 --> A8
    A6 -.failure.-> A7
    A1 & A2 & A5 --> GEM
    FA --> SIM
    AG --> LOG[(trace.jsonl)]
```

## Antigravity Orchestration

Each agent step emits structured trace events:

| Phase          | Purpose                          |
|----------------|----------------------------------|
| `observation`  | Raw signals ingested             |
| `contradiction`| Conflicting operational claims   |
| `decision`     | AI/COO decisions with confidence |
| `action`       | Planned or executed steps        |
| `tool_call`    | Simulated tool/API invocations   |
| `failure`      | Execution or integration errors  |
| `recovery`     | Rollback and retry workflow      |
| `outcome`      | Final agent/pipeline results     |

## Data Flow

1. User uploads CSV/PDF/TXT via Flutter `file_picker`
2. `POST /upload` parses files, stores under `backend/uploads/`
3. `POST /analyze` runs full agent pipeline on parsed + dataset signals
4. Response includes `trace`, `contradictions`, `planning`, `report`
5. Flutter hydrates Provider state for all visualization screens

## Mock vs Production

| Component    | Hackathon default      | Production path        |
|-------------|------------------------|------------------------|
| Gemini      | `USE_MOCK_AI=true`     | Set API key            |
| Execution   | Randomized simulation  | Real WMS/ERP APIs      |
| Storage     | Local files + JSONL    | Firebase / Postgres    |
| Auth        | None                   | OAuth2 / API keys      |
