"""Common scope."""
from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Mapping

from django.db.models import QuerySet


@dataclass(frozen=True)
class ScopeFields:

    darja: str | None = "darja_id"
    school_class: str | None = "school_class_id"
    school_section: str | None = "school_section_id"
    subject: str | None = "subject_id"


DEFAULT_FIELDS = ScopeFields()


def narrow(queryset: QuerySet, access: Any, code: str, fields: ScopeFields = DEFAULT_FIELDS) -> QuerySet:
    return None


def allows_values(access: Any, code: str, values: Any, fields: ScopeFields = DEFAULT_FIELDS) -> bool:
    return False


def allows_record(access: Any, code: str, record: Any, fields: ScopeFields = DEFAULT_FIELDS) -> bool:
    return False


def allows_new(access: Any, code: str, values: Mapping[str, Any], fields: ScopeFields = DEFAULT_FIELDS) -> bool:
    return False


def narrow_any(queryset: QuerySet, access: Any, codes: tuple[str, ...], fields: ScopeFields = DEFAULT_FIELDS) -> QuerySet:
    return None


def require_whole_madrasa(access: Any, *codes: str) -> None:
    return None


def subjects_allowed(access: Any, code: str, values: Any, fields: ScopeFields = DEFAULT_FIELDS) -> frozenset[str] | None:
    return None
