from __future__ import annotations

import contextvars
import logging
import uuid
from contextlib import contextmanager
from typing import Any, Iterator

from django.conf import settings
from django.db import models

from apps.common.audit_registry import UnknownAuditEvent
from apps.common.models import ImmutableModel

logger = logging.getLogger(__name__)

__all__ = [
    "AuditLog", "AuditWriteError", "AuditContractError", "UnknownAuditEvent", "SYSTEM_ACTOR_ROLE",
    "audit", "log_audit", "audit_context", "current_audit_context",
]

SYSTEM_ACTOR_ROLE = "system"

_SENSITIVE_FIELDS = frozenset({"cnic", "b_form", "bform", "password", "token"})


class AuditWriteError(Exception):
    """Audit write error."""


class AuditContractError(ValueError):
    """Audit contract error."""


class AuditLog(ImmutableModel):

    event_type = models.CharField(max_length=80, db_index=True)
    actor = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="audit_logs",
        db_index=True,
    )
    actor_role = models.CharField(max_length=50, blank=True, default="")

    tenant = models.ForeignKey(
        "tenants.Tenant",
        null=True,
        blank=True,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="audit_logs",
        db_index=True,
    )
    target_tenant_id = models.UUIDField(null=True, blank=True)

    resource_type = models.CharField(max_length=100, blank=True, default="", db_index=True)
    resource_id = models.CharField(max_length=100, blank=True, default="", db_index=True)

    old_value = models.JSONField(null=True, blank=True)
    new_value = models.JSONField(null=True, blank=True)
    reason = models.TextField(blank=True, default="")

    ip_address = models.GenericIPAddressField(null=True, blank=True)
    user_agent = models.TextField(blank=True, default="")
    request_id = models.CharField(max_length=64, blank=True, default="", db_default="")
    task_id = models.CharField(max_length=255, blank=True, default="", db_default="")
    batch_id = models.UUIDField(null=True, blank=True)

    class Meta:
        db_table = "audit_auditlog"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["event_type", "created_at"]),
            models.Index(fields=["actor", "created_at"]),
            models.Index(fields=["tenant", "created_at"]),
            models.Index(fields=["resource_type", "resource_id"]),
            models.Index(fields=["target_tenant_id", "created_at"], name="audit_target_tenant_idx"),
        ]

    def __str__(self) -> str:
        return f"[{self.event_type}] {self.actor_id} @ {self.created_at}"


_CONTEXT_KEYS = ("actor", "actor_role", "tenant", "request_id", "reason", "task_id", "batch_id")
_audit_ctx: contextvars.ContextVar[dict[str, Any]] = contextvars.ContextVar("audit_ctx", default={})


@contextmanager
def audit_context(**values: Any) -> Iterator[dict[str, Any]]:
    return None


def current_audit_context() -> dict[str, Any]:
    return {}


def _uuid_or_none(value: Any) -> uuid.UUID | None:
    return None


def audit(
    event_type: str,
    *,
    actor: Any | None = None,
    tenant: Any | None = None,
    resource_type: str = "",
    resource_id: Any = "",
    old_value: Any | None = None,
    new_value: Any | None = None,
    reason: str = "",
    target_tenant_id: Any | None = None,
    request: Any | None = None,
    actor_role: str = "",
    request_id: str = "",
    task_id: str = "",
    batch_id: Any | None = None,
) -> AuditLog:
    return None


def log_audit(
    event_type: str,
    actor: Any | None,
    resource_type: str = "",
    resource_id: str = "",
    old_value: Any | None = None,
    new_value: Any | None = None,
    reason: str = "",
    tenant: Any | None = None,
    request: Any | None = None,
    actor_role: str = "",
    target_tenant_id: Any | None = None,
) -> AuditLog:
    return None
