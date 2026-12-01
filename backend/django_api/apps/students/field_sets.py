from __future__ import annotations

from typing import Any

from apps.common.exceptions import PermissionDeniedError

ALL_FIELDS = frozenset({
    "id", "public_id", "tenant_id", "full_name", "full_name_ur", "father_name", "gender", "is_boarder", "boarder_note",
    "details_missing", "photo_file", "photo_url", "dob", "has_identity", "home_address", "contact_phone",
    "guardian_name", "guardian_phone", "local_student_code", "admission_date", "enrollment_status",
    "linked_user_id", "enrollments", "version", "created_at", "updated_at",
})

_BASE = {"id", "public_id", "tenant_id", "full_name", "full_name_ur", "father_name", "local_student_code",
         "admission_date", "enrollment_status", "enrollments", "version", "created_at", "updated_at"}

FIELD_SETS: dict[str, frozenset[str]] = {
    "students.view_full": ALL_FIELDS,
    "students.view_scoped": ALL_FIELDS - {"contact_phone", "guardian_phone", "home_address", "has_identity"},
    "students.view_class_list": frozenset(_BASE | {"gender", "photo_file", "photo_url", "guardian_name", "guardian_phone"}),
    "students.view_fee_list": frozenset(_BASE),
}

_WRITE_ALIASES = {"cnic_or_bform": "has_identity"}
_WRITE_IGNORED = {"reason", "confirm_duplicate", "client_generated_id", "enrollments"}


def visible_student_fields(request: Any) -> frozenset[str]:
    access = getattr(request, "access", None)
    if access is None:
        return ALL_FIELDS
    fields: set[str] = set()
    for code, allowed in FIELD_SETS.items():
        if access.has_any_scope(code):
            fields |= allowed
    return frozenset(fields)


def check_writable(request: Any, keys) -> None:
    visible = visible_student_fields(request)
    blocked = sorted(
        key for key in keys
        if key not in _WRITE_IGNORED and _WRITE_ALIASES.get(key, key) not in visible
    )
    if blocked:
        raise PermissionDeniedError(
            f"Your role may not change: {', '.join(blocked)}.", code="STUDENT_FIELD_NOT_ALLOWED",
        )
