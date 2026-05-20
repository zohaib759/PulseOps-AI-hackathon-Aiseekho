"""
Mock simulation engine — supplier failures, logistics, inventory, complaints, API failures.
"""
from typing import Any
import random
from datetime import datetime, timezone


SCENARIOS = {
    "supplier_failure": {
        "name": "Supplier Failure",
        "description": "Primary supplier Acme Corp fails SLA; emergency switch required",
        "events": ["vendor_api_timeout", "po_rejection", "emergency_supplier_switch"],
    },
    "logistics_delay": {
        "name": "Logistics Delay",
        "description": "72h hub congestion at Memphis",
        "events": ["route_congestion", "carrier_capacity", "customer_eta_slip"],
    },
    "inventory_shortage": {
        "name": "Inventory Shortage",
        "description": "Critical SKU stockout cascade",
        "events": ["pick_failure", "backorder_spike", "allocation_conflict"],
    },
    "complaint_spike": {
        "name": "Customer Complaint Spike",
        "description": "340% social mention velocity",
        "events": ["ticket_surge", "refund_requests", "nps_drop"],
    },
    "api_failure": {
        "name": "API Failure",
        "description": "WMS integration outage during execution",
        "events": ["http_503", "retry_exhausted", "manual_runbook"],
    },
    "emergency_supplier": {
        "name": "Emergency Supplier Switch",
        "description": "Tier-2 supplier activated with cost premium",
        "events": ["contract_override", "expedited_freight", "margin_impact"],
    },
}


def run_simulation(scenario_id: str, inject_failure: bool = False) -> dict[str, Any]:
    scenario = SCENARIOS.get(scenario_id, SCENARIOS["supplier_failure"])
    steps = []
    for i, event in enumerate(scenario["events"]):
        failed = inject_failure and i == len(scenario["events"]) - 2
        steps.append({
            "sequence": i + 1,
            "event": event,
            "status": "failed" if failed else "ok",
            "latency_ms": random.randint(80, 3200),
            "timestamp": datetime.now(timezone.utc).isoformat(),
        })

    outcome = "recovered" if any(s["status"] == "failed" for s in steps) else "success"
    if any(s["status"] == "failed" for s in steps):
        outcome = "recovered_with_rollback"

    return {
        "scenario_id": scenario_id,
        "scenario": scenario,
        "steps": steps,
        "outcome": outcome,
        "metrics": {
            "downtime_minutes": random.randint(15, 240) if inject_failure else random.randint(0, 30),
            "orders_affected": random.randint(50, 2400),
            "cost_usd": round(random.uniform(5_000, 125_000), 2),
        },
    }


def list_scenarios() -> list[dict[str, str]]:
    return [{"id": k, **{kk: v for kk, v in s.items() if kk != "events"}} for k, s in SCENARIOS.items()]
