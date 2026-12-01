"""Common catalogue."""
from __future__ import annotations

from dataclasses import dataclass

CATALOGUE_VERSION = "2"

READ = "read"
WRITE = "write"

ALL = "all"
SCOPED = "scoped"

PLATFORM_PREFIX = "platform."


@dataclass(frozen=True)
class Role:

    code: str
    name: str
    name_ur: str
    description: str = ""


@dataclass(frozen=True)
class Permission:

    code: str
    module: str
    resource: str
    kind: str
    description: str
    added: bool = False

    @property
    def is_platform(self) -> bool:
        return self.code.startswith(PLATFORM_PREFIX)


OWNER_ADMIN = "owner_admin"
ACADEMIC_MANAGER = "academic_manager"
FINANCE_MANAGER = "finance_manager"
STAFF_MANAGER = "staff_manager"
ATTENDANCE_MARKER = "attendance_marker"
TEACHER = "teacher"
VIEWER = "viewer"

TENANT_ROLES: tuple[Role, ...] = (
    Role(OWNER_ADMIN, "Owner Admin", "مالک منتظم", ""),
    Role(ACADEMIC_MANAGER, "Academic Manager", "تعلیمی منتظم", ""),
    Role(FINANCE_MANAGER, "Finance Manager", "مالیاتی منتظم", ""),
    Role(STAFF_MANAGER, "Staff Manager", "عملہ منتظم", ""),
    Role(ATTENDANCE_MARKER, "Attendance Marker", "حاضری لگانے والا", ""),
    Role(TEACHER, "Teacher", "استاد", ""),
    Role(VIEWER, "Viewer", "ناظر", ""),
)

SUPER_ADMIN = "super_admin"

PLATFORM_ROLES: tuple[Role, ...] = (
    Role(SUPER_ADMIN, "Super Admin", "سپر ایڈمن", ""),
)


PERMISSIONS: tuple[Permission, ...] = ()
PERMISSIONS_BY_CODE: dict[str, Permission] = {}
TENANT_PERMISSION_CODES: frozenset[str] = frozenset()
PLATFORM_PERMISSION_CODES: frozenset[str] = frozenset()
TENANT_GRANTS: dict[str, dict[str, str]] = {}
PLATFORM_GRANTS: dict[str, frozenset[str]] = {}
TENANT_ROLE_CODES: frozenset[str] = frozenset(r.code for r in TENANT_ROLES)
PLATFORM_ROLE_CODES: frozenset[str] = frozenset(r.code for r in PLATFORM_ROLES)


def is_write(code: str) -> bool:
    return False


def permission_rows() -> dict[str, tuple[str, str]]:
    return {}


def role_permission_rows() -> set[tuple[str, str, str]]:
    return set()


def fingerprint() -> str:
    return ""
