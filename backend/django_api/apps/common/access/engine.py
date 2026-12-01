"""Common engine."""
from __future__ import annotations

import logging
from dataclasses import dataclass
from typing import Any

from rest_framework.exceptions import APIException
from rest_framework.permissions import BasePermission


logger = logging.getLogger(__name__)

_CONTEXT_ATTR = "_access_context"


class AccessDenied(APIException):

    status_code = 403
    default_code = "PERMISSION_DENIED"
    default_detail = "You do not have permission to perform this action."


class TenantRequired(APIException):

    status_code = 400
    default_code = "tenant_required"
    default_detail = "Choose a madrasa (X-Tenant-ID) for this action."


DARJA = "DARJA"
CLASS = "CLASS"
SUBJECT = "SUBJECT"


@dataclass(frozen=True)
class Assignment:

    scope_type: str
    scope_id: str
    permission: str | None = None
    section_id: str | None = None
    subject_id: str | None = None


ALL_SCOPE = None


class AccessContext:

    def __init__(self, user: Any, header_tenant_id: str | None, header_sent: bool = False) -> None:
        self.user = user
        self.header_tenant_id = header_tenant_id
        self.header_sent = header_sent or header_tenant_id is not None
        self.tenant: Any = None
        self.membership: Any = None
        self.role_codes: frozenset[str] = frozenset()
        self.role_ids: dict[str, str] = {}
        self.memberships_loaded = False
        self._overrides_loaded = False
        self._deny: set[str] = set()
        self._allow_all: set[str] = set()
        self._allow_scoped: dict[str, set[str]] = {}
        self._allow_scoped_units: dict[str, set[Assignment]] = {}
        self._assignments: tuple[Assignment, ...] = ()
        self._platform_roles: frozenset[str] | None = None


    def load_membership(self) -> None:
        return None


    @property
    def is_member(self) -> bool:
        return False

    @property
    def is_owner(self) -> bool:
        return False

    @property
    def platform_roles(self) -> frozenset[str]:
        return frozenset()

    def scope(self, code: str) -> frozenset[str] | None:
        return None

    def scope_units(self, code: str) -> tuple[Assignment, ...] | None:
        return None

    def has(self, code: str) -> bool:
        return False

    def has_any_scope(self, code: str) -> bool:
        return False

    def assignments(self) -> tuple[Assignment, ...]:
        return ()

    def permissions(self) -> dict[str, frozenset[str] | None]:
        return None


class AccessGate(BasePermission):

    def has_permission(self, request: Any, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)

    def has_object_permission(self, request: Any, view: Any, obj: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)
