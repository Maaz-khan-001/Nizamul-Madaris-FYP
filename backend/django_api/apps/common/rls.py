from __future__ import annotations

import logging
from typing import Any

logger = logging.getLogger(__name__)

CURRENT_TENANT = "app_current_tenant()"
CURRENT_USER = "app_current_user()"

RLS_TABLES: dict[str, dict[str, Any]] = {}

DECLARED_POLICIES: tuple[tuple[str, str, str, str, str | None, str | None], ...] = ()

RLS_WAITING_TABLES: frozenset[str] = frozenset()
RLS_WAITING_CEILING = 0


def enable_sql(table: str) -> list[str]:
    return []


def madrasa_policy_sql(table: str, column: str = "tenant_id", name: str = "rls_madrasa") -> str:
    return ""


def own_row_policy_sql(table: str, column: str, *, insert: bool = False, name: str = "rls_own_row") -> list[str]:
    return []


def public_read_policy_sql(table: str, condition: str, name: str = "rls_public_read") -> str:
    return ""


def apply_role_grants(using: str = "default", **kwargs: Any) -> None:
    return None
