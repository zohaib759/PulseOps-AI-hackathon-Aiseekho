"""Load mock business datasets for demo when no uploads present."""
from pathlib import Path
import csv
from typing import Any

from services.config import get_settings

_settings = get_settings()


def load_mock_signals() -> list[dict]:
    base = Path(__file__).resolve().parent.parent.parent / "datasets"
    signals: list[dict] = []

    csv_path = base / "warehouse_stock.csv"
    if csv_path.exists():
        with open(csv_path, encoding="utf-8") as f:
            reader = csv.DictReader(f)
            for row in list(reader)[:30]:
                try:
                    q = int(float(row.get("quantity", 0)))
                    if q < 100:
                        signals.append({
                            "type": "low_stock",
                            "sku": row.get("sku", ""),
                            "quantity": q,
                            "warehouse": row.get("warehouse", "WH-01"),
                        })
                except (ValueError, TypeError):
                    pass

    if not signals:
        signals = [
            {"type": "low_stock", "sku": "SKU-4421", "quantity": 12},
            {"type": "logistics_delay", "severity": "high", "hub": "Memphis"},
            {"type": "customer_complaint", "severity": "medium", "channel": "social"},
        ]
    return signals


def get_dashboard_seed() -> dict[str, Any]:
    return {
        "health_score": 62,
        "active_risks": 5,
        "kpis": {
            "otif_percent": 87.2,
            "inventory_accuracy": 94.1,
            "fill_rate": 91.8,
            "supplier_score": 0.73,
        },
        "supply_chain_status": "degraded",
        "alerts": [
            {"level": "critical", "message": "SKU-4421 stock mismatch"},
            {"level": "warning", "message": "Supplier B delay trend +18%"},
        ],
    }
