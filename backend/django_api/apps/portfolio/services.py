from typing import Any, Dict, Optional
import uuid

from django.shortcuts import get_object_or_404

from apps.academics.models import AcademicResultSubmission
from .models import DisciplineRecord, AchievementRecord


VISIBLE_RESULT_STATUSES = (
    AcademicResultSubmission.Status.SUBMITTED,
    AcademicResultSubmission.Status.LOCKED,
    AcademicResultSubmission.Status.CORRECTION_PENDING,
    AcademicResultSubmission.Status.CORRECTED,
)


_PERSONAL_INFO_FIELD = {
    "full_name": "full_name", "full_name_ur": "full_name_ur", "dob": "dob", "contact_phone": "contact_phone",
    "guardian_name": "guardian_name", "guardian_phone": "guardian_phone", "home_address": "home_address",
    "local_student_code": "local_student_code", "admission_date": "admission_date",
    "enrollment_status": "enrollment_status", "photo_url": "photo_url",
    "darja_or_class": "enrollments", "track_type": "enrollments",
    "cnic_bform_status": "has_identity", "cnic_masked": "has_identity",
    "platform_account_status": "linked_user_id", "is_identity_verified": "linked_user_id",
}


def get_student_portfolio_home(
    tenant,
    student_id: uuid.UUID,
    request_user=None,
    track_type: Optional[str] = None,
    visible_fields: Optional[frozenset] = None,
) -> Dict[str, Any]:
    return {}


def get_student_discipline_and_achievements(tenant, student_id: uuid.UUID) -> Dict[str, Any]:
    return {}


def delete_discipline_record(tenant, entry_id: uuid.UUID) -> None:
    record = get_object_or_404(DisciplineRecord, id=entry_id, tenant=tenant)
    record.delete()


def delete_achievement_record(tenant, entry_id: uuid.UUID) -> None:
    record = get_object_or_404(AchievementRecord, id=entry_id, tenant=tenant)
    record.delete()
