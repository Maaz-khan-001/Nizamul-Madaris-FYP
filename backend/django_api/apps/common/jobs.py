from __future__ import annotations

from typing import Any, Callable


def audited_job(func: Callable[..., Any]) -> Callable[..., Any]:
    return func
