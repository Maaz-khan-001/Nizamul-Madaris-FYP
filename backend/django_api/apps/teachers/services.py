import logging
from datetime import timedelta
from typing import Any

from django.db import transaction

from apps.common.enums import UserStatus
from apps.files.models import FileRecord
from apps.teachers.models import (
    JobApplication,
    JobApplicationNote,
    JobPosting,
    StaffAppointment,
    TeacherCredential,
    TeacherProfile,
)

logger = logging.getLogger(__name__)

_SENSITIVE_PROFILE_FIELDS = frozenset(
    {"full_name", "full_name_ur", "maslak", "maslak_id", "qualifications"}
)

_PROFILE_UPDATE_INTERVAL = timedelta(days=90)


class TeacherProfileService:

    @staticmethod
    def can_update_profile(teacher_profile: TeacherProfile) -> tuple[bool, Any]:
        return ()

    @staticmethod
    @transaction.atomic
    def update_profile(
        teacher_profile: TeacherProfile,
        validated_data: dict,
        actor,
        request=None,
    ) -> tuple[TeacherProfile, bool]:
        return ()

    @staticmethod
    @transaction.atomic
    def add_credential(
        teacher_profile: TeacherProfile,
        actor,
        credential_type: str,
        file_record: FileRecord,
        title: str = "",
        request=None,
    ) -> TeacherCredential:
        return None

    @staticmethod
    def assert_can_apply(teacher_profile: TeacherProfile) -> None:
        user = teacher_profile.user
        if user.status == UserStatus.FROZEN:
            raise ValueError("TEACHER_FROZEN")
        if teacher_profile.status != TeacherProfile.Status.APPROVED:
            raise ValueError("TEACHER_NOT_APPROVED")


class StaffJobAccessService:
    MANAGE_ROLES = {"owner_admin", "staff_manager"}
    READ_ROLES = MANAGE_ROLES | {"viewer"}

    @staticmethod
    def active_role(request) -> str | None:
        membership = getattr(request, "tenant_membership", None) or getattr(getattr(request, "_request", None), "tenant_membership", None)
        return membership.active_role if membership else None

    @classmethod
    def can_manage(cls, request) -> bool:
        return cls.active_role(request) in cls.MANAGE_ROLES

    @classmethod
    def can_read(cls, request) -> bool:
        return False


class StaffService:
    ROW_LISTS = ("capable_subject_ids", "assigned_programme_ids", "assigned_darja_ids", "assigned_class_ids")


    @staticmethod
    def scope_change_requested(appointment: StaffAppointment | None, validated_data: dict) -> bool:
        return False

    @staticmethod
    def scope_narrowed(appointment: StaffAppointment | None, validated_data: dict) -> bool:
        return False

    @staticmethod
    @transaction.atomic
    def create_staff(tenant, actor, validated_data: dict) -> StaffAppointment:
        return None

    @staticmethod
    @transaction.atomic
    def update_staff(tenant, actor, appointment: StaffAppointment, validated_data: dict, request=None) -> StaffAppointment:
        return None


class JobPostingService:

    @staticmethod
    def expire_due_postings(tenant=None) -> int:
        return 0

    @staticmethod
    def set_requirements(posting: JobPosting, labels=None, subjects=None) -> None:
        return None

    @staticmethod
    @transaction.atomic
    def create_posting(tenant, actor, validated_data: dict) -> JobPosting:
        return None

    @staticmethod
    @transaction.atomic
    def update_posting(tenant, actor, posting: JobPosting, validated_data: dict) -> JobPosting:
        return None

    @staticmethod
    def delete_posting(tenant, actor, posting: JobPosting, request=None) -> None:
        return None


class JobApplicationService:
    TENANT_REVIEW_STATUSES = {"viewed", "shortlisted", "rejected", "offered"}
    FINAL_STATUSES = {"accepted", "declined", "withdrawn", "expired"}
    TENANT_APPLICATION_TRANSITIONS = {
        JobApplication.Status.SUBMITTED: {
            JobApplication.Status.VIEWED,
            JobApplication.Status.SHORTLISTED,
            JobApplication.Status.REJECTED,
        },
        JobApplication.Status.VIEWED: {
            JobApplication.Status.SHORTLISTED,
            JobApplication.Status.REJECTED,
        },
        JobApplication.Status.SHORTLISTED: {
            JobApplication.Status.OFFERED,
            JobApplication.Status.REJECTED,
        },
    }

    @staticmethod
    @transaction.atomic
    def apply(posting: JobPosting, teacher_profile: TeacherProfile) -> JobApplication:
        return None

    @staticmethod
    @transaction.atomic
    def review(
        tenant,
        actor,
        application: JobApplication,
        validated_data: dict,
        request=None,
    ) -> JobApplication:
        return None

    @staticmethod
    @transaction.atomic
    def add_note(
        tenant,
        actor,
        application: JobApplication,
        body: str,
        request=None,
    ) -> JobApplicationNote:
        return None


    @staticmethod
    @transaction.atomic
    def send_note_to_teacher(
        tenant,
        actor,
        application: JobApplication,
        note: JobApplicationNote,
        request=None,
    ) -> JobApplicationNote:
        return None

    @staticmethod
    @transaction.atomic
    def withdraw(application: JobApplication) -> JobApplication:
        return None

    @staticmethod
    @transaction.atomic
    def accept_offer(application: JobApplication) -> JobApplication:
        return None

    @staticmethod
    @transaction.atomic
    def decline_offer(application: JobApplication) -> JobApplication:
        return None


class JobMatchingService:

    RANK = {"high": 3, "medium": 2, "low": 1}

    @staticmethod
    def score(posting: JobPosting, teacher: TeacherProfile) -> dict:
        return {}

    @staticmethod
    def attach_to_application(application: JobApplication, posting: JobPosting) -> dict:
        match_data = JobMatchingService.score(posting, application.teacher_profile)
        application._match_data = match_data
        return match_data


    @staticmethod
    def refresh_for_teacher(teacher: TeacherProfile) -> int:
        return 0

    @staticmethod
    def refresh_for_posting(posting: JobPosting) -> int:
        return 0
