from __future__ import annotations

import contextvars
import logging
import re
from contextlib import contextmanager
from dataclasses import dataclass
from typing import Any, Callable, Iterator

from celery import Task
from django.db import DEFAULT_DB_ALIAS
from django.db.backends.signals import connection_created
from django.http import HttpRequest, HttpResponse

from apps.common.rls import RLS_TABLES

logger = logging.getLogger(__name__)

TENANT_SETTING = "app.current_tenant"
USER_SETTING = "app.current_user"
PLATFORM_ALIAS = "platform"

__all__ = [
    "RLSContextError", "PlatformAliasNotAllowed", "DbContext", "current_context", "set_request_user",
    "set_request_tenant", "madrasa_context", "insert_as_madrasa", "grant_platform", "platform_grant",
    "guard_scope", "DatabaseContextMiddleware", "MadrasaContextTask", "PlatformAliasRouter",
]


class RLSContextError(RuntimeError):
    """Rlscontext error."""


class PlatformAliasNotAllowed(RuntimeError):
    """Platform alias not allowed."""


@dataclass(frozen=True)
class DbContext:

    tenant_id: str | None = None
    user_id: str | None = None


EMPTY = DbContext()
_ATTR = "_rls_db_context"

_guard_active: contextvars.ContextVar[bool] = contextvars.ContextVar("rls_guard_active", default=False)
_current_request: contextvars.ContextVar[Any] = contextvars.ContextVar("rls_current_request", default=None)
_request_atomic: contextvars.ContextVar[Any] = contextvars.ContextVar("rls_request_atomic", default=None)
_platform_grant: contextvars.ContextVar[tuple[str, Any, Any] | None] = contextvars.ContextVar(
    "rls_platform_grant", default=None
)


def current_context(using: str = DEFAULT_DB_ALIAS) -> DbContext:
    return None


def set_request_user(user: Any) -> None:
    return None


def set_request_tenant(tenant: Any) -> None:
    return None


@contextmanager
def madrasa_context(tenant: Any, *, user: Any = None, using: str = DEFAULT_DB_ALIAS) -> Iterator[DbContext]:
    return None


@contextmanager
def insert_as_madrasa(tenant: Any, using: str = DEFAULT_DB_ALIAS) -> Iterator[None]:
    return None


def grant_platform(reason: str, *, actor: Any = None, route: str | None = None) -> None:
    return None


def platform_grant() -> tuple[str, Any, Any] | None:
    return None


@contextmanager
def guard_scope() -> Iterator[None]:
    return None


_TABLE_RE = {table: re.compile(rf'"{re.escape(table)}"') for table in RLS_TABLES}
_TARGET_RE = re.compile(r'^\s*(INSERT\s+INTO|UPDATE|DELETE\s+FROM)\s+"(?P<table>[^"]+)"', re.IGNORECASE)


def missing_context(sql: str, ctx: DbContext) -> list[str]:
    return []


_role_checked = False


_ROLE_CHECK_SQL = (
    "SELECT EXISTS (SELECT 1 FROM pg_roles x WHERE pg_has_role(current_user, x.oid, 'MEMBER') "
    "AND (x.rolsuper OR x.rolbypassrls OR EXISTS (SELECT 1 FROM pg_class c WHERE c.relowner = x.oid "
    "AND c.relnamespace = 'public'::regnamespace))), "
    "has_schema_privilege(current_user, 'public', 'CREATE') "
    "OR has_database_privilege(current_user, current_database(), 'CREATE')"
)


def _install_guards(sender: Any, connection: Any, **kwargs: Any) -> None:
    return None


connection_created.connect(_install_guards, dispatch_uid="rls_install_guards")


@contextmanager
def _serving(request: HttpRequest) -> Iterator[None]:
    return None


class DatabaseContextMiddleware:

    def __init__(self, get_response: Callable[[HttpRequest], HttpResponse]) -> None:
        self.get_response = get_response

    def __call__(self, request: HttpRequest) -> HttpResponse:
        return None


class MadrasaContextTask(Task):

    abstract = True
    madrasa_arg = "tenant_id"


    def __call__(self, *args: Any, **kwargs: Any) -> Any:
        return None


class PlatformAliasRouter:

    def allow_migrate(self, db: str, app_label: str, model_name: str | None = None, **hints: Any) -> bool | None:
        return None
