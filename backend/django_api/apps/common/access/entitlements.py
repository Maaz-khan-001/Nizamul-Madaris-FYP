"""Common entitlements."""
from __future__ import annotations

import logging
from typing import Any


logger = logging.getLogger(__name__)

READ = "read"
DAILY_WORK = "daily_work"
GROWTH = "growth"
BILLING = "billing"
SUPPORT = "support"
ACTION_GROUPS: tuple[str, ...] = (READ, DAILY_WORK, GROWTH, BILLING, SUPPORT)

UNCLASSIFIED_WRITE = GROWTH
SAFE_METHODS = frozenset({"GET", "HEAD", "OPTIONS"})

TRIAL, ACTIVE, GRACE, SUSPENDED, INACTIVE, DORMANT, CLOSED = (
    "trial", "active", "grace", "suspended", "inactive", "dormant", "closed",
)
LOCKED_GROUPS: dict[str, frozenset[str]] = {
    TRIAL: frozenset(),
    ACTIVE: frozenset(),
    GRACE: frozenset(),
    SUSPENDED: frozenset({GROWTH}),
    INACTIVE: frozenset({GROWTH}),
    DORMANT: frozenset({DAILY_WORK, GROWTH}),
    CLOSED: frozenset({DAILY_WORK, GROWTH}),
}
STATES: tuple[str, ...] = tuple(LOCKED_GROUPS)


def is_released(module: str) -> bool:
    return False


DEFAULT_SOURCE = "default"
EXPLICIT = "explicit"
PLAN_DEFAULT = "plan_default"


def plan_code(tenant: Any) -> str | None:
    return None


def plan_modules(code: str | None) -> frozenset[str]:
    return frozenset()


def default_enabled(module: str, tenant: Any = None) -> bool:
    return False


def module_settings(tenant: Any) -> dict[str, tuple[bool, str]]:
    return {}


def module_switches(tenant: Any) -> dict[str, bool]:
    return {}


def module_enabled(tenant: Any, module: str) -> bool:
    return False


def subscription_state(tenant: Any) -> str:
    return ""


def is_locked(state: str, action_group: str) -> bool:
    return False


def group_for(action_group: str | None, method: str) -> str:
    return ""


def module_for(rule: Any, view: Any) -> str:
    return ""


def check(tenant: Any, module: str, action_group: str) -> None:
    return None


def allowed(tenant: Any, module: str, action_group: str) -> bool:
    return False


def covered_by_madrasa(user: Any) -> bool:
    return False


def set_module(*, tenant: Any, module: str, enabled: bool, actor: Any, reason: str, request: Any = None,
               source: str | None = None) -> Any:
    return None
