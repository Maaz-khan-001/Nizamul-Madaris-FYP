from __future__ import annotations

from typing import Any


MIN_REASON_LENGTH = 3
MAX_REASON_LENGTH = 500


def clean_reason(value: Any) -> str:
    return ""


def required_reason(request: Any, *, field: str = "reason") -> str:
    return ""
