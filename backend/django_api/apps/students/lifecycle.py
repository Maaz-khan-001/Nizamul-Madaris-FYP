from __future__ import annotations

from datetime import date

from django.db import transaction

from apps.students.models import StudentLifecycleEvent, TenantStudent

Kind = StudentLifecycleEvent.Kind
Status = TenantStudent.Status


@transaction.atomic
def admit_student(tenant, actor, student: TenantStudent, effective_date: date | None = None) -> StudentLifecycleEvent:
    return None


@transaction.atomic
def withdraw_student(tenant, actor, student: TenantStudent, *, last_day: date, reason: str, request=None) -> TenantStudent:
    return None


@transaction.atomic
def graduate_student(tenant, actor, student: TenantStudent, *, effective_date: date, reason: str = "", request=None) -> TenantStudent:
    return None


@transaction.atomic
def readmit_student(
    tenant, actor, student: TenantStudent, *, effective_date: date, enrollments_data: list[dict] | None = None,
    reason: str = "", request=None,
) -> TenantStudent:
    return None
