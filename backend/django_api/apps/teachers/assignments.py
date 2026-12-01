from __future__ import annotations

import logging
from dataclasses import dataclass
from typing import Any

from django.db import transaction

from apps.teachers.models import StaffAppointment, TeachingAssignment

logger = logging.getLogger(__name__)


class AssignmentError(ValueError):

    def __init__(self, field: str, code: str, message: str) -> None:
        super().__init__(message)
        self.field = field
        self.code = code
        self.message = message


@dataclass(frozen=True)
class ScopeRevoked:

    tenant_id: Any
    staff_appointment_id: Any
    assignment_ids: tuple[str, ...]
    reason: str
    actor_id: Any
    actor: Any = None


def _lock_person(person: StaffAppointment) -> StaffAppointment:
    return StaffAppointment.objects.select_for_update().get(pk=person.pk)


def _end(rows_qs, person: StaffAppointment, actor: Any, reason: str) -> int:
    return 0


@transaction.atomic
def end_assignment(person: StaffAppointment, row: TeachingAssignment, *, actor: Any = None, reason: str = "") -> int:
    person = _lock_person(person)
    return _end(TeachingAssignment.objects.active().filter(pk=row.pk, staff_appointment=person), person, actor, reason)
