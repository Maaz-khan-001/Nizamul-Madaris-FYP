from __future__ import annotations

from datetime import date, timedelta

from django.db.models import Q

from apps.common.clock import karachi_today
from apps.students.models import TenantStudent, TenantStudentEnrollment

FORMER_STATUSES = (TenantStudent.Status.WITHDRAWN, TenantStudent.Status.GRADUATED, TenantStudent.Status.INACTIVE)
LEAVER_NOTICE_TYPES = frozenset({"fee_reminder", "fee_overdue"})


def current_students_q(prefix: str = "") -> Q:
    return Q(**{f"{prefix}enrollment_status": TenantStudent.Status.ACTIVE, f"{prefix}deleted_at__isnull": True})


def current_enrollments_q(prefix: str = "") -> Q:
    return Q(**{f"{prefix}enrollment_status": TenantStudentEnrollment.Status.ACTIVE, f"{prefix}deleted_at__isnull": True})


def is_current(student: TenantStudent, on: date | None = None) -> bool:
    return active_on(student, on or karachi_today()) and student.enrollment_status == TenantStudent.Status.ACTIVE


def is_former(student: TenantStudent) -> bool:
    return student.deleted_at is None and student.enrollment_status in FORMER_STATUSES


def is_upcoming(student: TenantStudent, today: date | None = None) -> bool:
    today = today or karachi_today()
    return (
        student.deleted_at is None and student.enrollment_status == TenantStudent.Status.ACTIVE
        and student.admission_date is not None and student.admission_date > today
    )


def _intervals(student: TenantStudent) -> list[tuple[date, date | None]]:
    return None


def active_on(student: TenantStudent, on: date) -> bool:
    if student.deleted_at is not None:
        return False
    return any(start <= on and (end is None or on <= end) for start, end in _intervals(student))


def billing_eligible(student: TenantStudent, on: date | None = None) -> bool:
    return active_on(student, on or karachi_today())


def notice_eligible(student: TenantStudent, message_type: str, on: date | None = None) -> bool:
    if student.deleted_at is not None:
        return False
    if student.enrollment_status == TenantStudent.Status.ACTIVE:
        return True
    return is_former(student) and str(message_type) in LEAVER_NOTICE_TYPES


def day_after(last_day: date) -> date:
    return last_day + timedelta(days=1)
