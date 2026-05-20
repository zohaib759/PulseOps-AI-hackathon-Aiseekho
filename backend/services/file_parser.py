"""Parse uploaded business sources: CSV, PDF, plain text."""
import csv
import io
from pathlib import Path
from typing import Any

try:
    from PyPDF2 import PdfReader
except ImportError:
    PdfReader = None  # type: ignore


def parse_csv(content: bytes) -> dict[str, Any]:
    text = content.decode("utf-8", errors="replace")
    reader = csv.DictReader(io.StringIO(text))
    rows = list(reader)
    numeric_cols = []
    if rows:
        for key in rows[0]:
            try:
                float(rows[0][key])
                numeric_cols.append(key)
            except (ValueError, TypeError):
                pass
    return {
        "type": "csv",
        "row_count": len(rows),
        "columns": list(rows[0].keys()) if rows else [],
        "numeric_columns": numeric_cols,
        "sample": rows[:5],
        "signals": _extract_csv_signals(rows),
    }


def _extract_csv_signals(rows: list[dict]) -> list[dict]:
    signals = []
    for row in rows[:50]:
        sku = row.get("sku") or row.get("SKU") or row.get("product_id", "")
        qty = row.get("quantity") or row.get("stock") or row.get("qty", "0")
        try:
            q = int(float(qty))
            if q < 50:
                signals.append({"type": "low_stock", "sku": sku, "quantity": q})
        except (ValueError, TypeError):
            pass
    return signals


def parse_pdf(content: bytes) -> dict[str, Any]:
    if PdfReader is None:
        return {"type": "pdf", "text": "", "error": "PyPDF2 not installed"}
    reader = PdfReader(io.BytesIO(content))
    pages = [p.extract_text() or "" for p in reader.pages]
    full_text = "\n".join(pages)
    keywords = ["delay", "shortage", "failure", "complaint", "risk", "breach"]
    hits = [k for k in keywords if k.lower() in full_text.lower()]
    return {
        "type": "pdf",
        "page_count": len(pages),
        "text_preview": full_text[:2000],
        "risk_keywords": hits,
        "signals": [{"type": "keyword_alert", "keywords": hits}],
    }


def parse_text(content: bytes, filename: str) -> dict[str, Any]:
    text = content.decode("utf-8", errors="replace")
    return {
        "type": "text",
        "filename": filename,
        "length": len(text),
        "preview": text[:1500],
        "signals": _text_signals(text),
    }


def _text_signals(text: str) -> list[dict]:
    signals = []
    lower = text.lower()
    if "delay" in lower or "late" in lower:
        signals.append({"type": "logistics_delay", "severity": "high"})
    if "complaint" in lower or "refund" in lower:
        signals.append({"type": "customer_complaint", "severity": "medium"})
    if "out of stock" in lower or "shortage" in lower:
        signals.append({"type": "inventory_shortage", "severity": "critical"})
    return signals


def parse_file(path: Path, content: bytes) -> dict[str, Any]:
    suffix = path.suffix.lower()
    if suffix == ".csv":
        return parse_csv(content)
    if suffix == ".pdf":
        return parse_pdf(content)
    return parse_text(content, path.name)
