import logging
from typing import Any

from rest_framework.permissions import BasePermission
from rest_framework.request import Request

logger = logging.getLogger(__name__)

ROLE_OWNER_ADMIN = "owner_admin"
ROLE_ACADEMIC_MANAGER = "academic_manager"
ROLE_FINANCE_MANAGER = "finance_manager"
ROLE_STAFF_MANAGER = "staff_manager"
ROLE_ATTENDANCE_MARKER = "attendance_marker"
ROLE_TEACHER = "teacher"
ROLE_VIEWER = "viewer"

PLATFORM_ROLE_SUPER_ADMIN = "super_admin"


class IsPlatformRole(BasePermission):

    def __init__(self, *role_codes: str) -> None:
        self.role_codes = set(role_codes)
        super().__init__()

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


def IsPlatformRoleFactory(*role_codes: str) -> type:
    return None


class HasTenantMembership(BasePermission):

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


class IsTenantRole(BasePermission):

    def __init__(self, *role_codes: str) -> None:
        self.role_codes = set(role_codes)
        super().__init__()

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


def IsTenantRoleFactory(*role_codes: str) -> type:
    return BasePermission


class IsOwnerAdmin(BasePermission):

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


class IsOwnerAdminOnly(IsOwnerAdmin):
    """Is owner admin only."""


class HasTenantScope(BasePermission):

    def __init__(self, permission_code: str, scope_id: str | None = None) -> None:
        self.permission_code = permission_code
        self.scope_id = scope_id
        super().__init__()

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


class IsOwner(BasePermission):

    def has_object_permission(self, request: Request, view: Any, obj: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


class TenantNotSuspended(BasePermission):

    SAFE_METHODS = ("GET", "HEAD", "OPTIONS")

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanEnterResults(BasePermission):

    _allowed_roles = {ROLE_OWNER_ADMIN, ROLE_ACADEMIC_MANAGER}

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanMarkAttendance(BasePermission):

    _allowed_roles = {ROLE_OWNER_ADMIN, ROLE_ACADEMIC_MANAGER}
    _scoped_roles = {ROLE_ATTENDANCE_MARKER, ROLE_TEACHER}

    def has_permission(self, request: Request, view: Any) -> bool:
        return bool(request.user and request.user.is_authenticated)


class PermissionEngine:

    @classmethod
    def has_any_scope_permission(
        cls,
        user: Any,
        tenant: Any,
        permission_code: str,
    ) -> bool:
        return False

    @classmethod
    def has_permission(
        cls,
        user: Any,
        tenant: Any,
        permission_code: str,
        scope_id: str | None = None,
    ) -> bool:
        return False
