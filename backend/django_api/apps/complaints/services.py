from __future__ import annotations

from typing import Any

from django.db import transaction

from apps.common.exceptions import PermissionDeniedError
from apps.complaints.models import SupportCase, SupportCaseMessage
from apps.identity.models import User


class SupportCaseService:

    _ROLES_BY_CASE_TYPE = {
        SupportCase.CaseType.COMPLAINT: {"super_admin"},
        SupportCase.CaseType.CONTENT_REPORT: {"super_admin"},
        SupportCase.CaseType.ACADEMIC_DISPUTE: {"super_admin"},
        SupportCase.CaseType.PRIVACY_REQUEST: {"super_admin"},
        SupportCase.CaseType.FEATURE_REQUEST: {"super_admin"},
        SupportCase.CaseType.GENERAL_FEEDBACK: {"super_admin"},
        SupportCase.CaseType.TECHNICAL_SUPPORT: {"super_admin"},
        SupportCase.CaseType.ACCOUNT_ISSUE: {"super_admin"},
        SupportCase.CaseType.BILLING_SUPPORT: {"super_admin"},
    }
    _CLOSING_STATUSES = {SupportCase.Status.RESOLVED, SupportCase.Status.REJECTED, SupportCase.Status.ARCHIVED}
    _ALLOWED_TRANSITIONS = {
        SupportCase.Status.OPEN: {SupportCase.Status.ASSIGNED},
        SupportCase.Status.ASSIGNED: {
            SupportCase.Status.WAITING_ON_USER,
            SupportCase.Status.WAITING_ON_INTERNAL_REVIEW,
            SupportCase.Status.RESOLVED,
            SupportCase.Status.REJECTED,
        },
        SupportCase.Status.WAITING_ON_USER: {
            SupportCase.Status.WAITING_ON_INTERNAL_REVIEW,
            SupportCase.Status.RESOLVED,
            SupportCase.Status.REJECTED,
        },
        SupportCase.Status.WAITING_ON_INTERNAL_REVIEW: {
            SupportCase.Status.WAITING_ON_USER,
            SupportCase.Status.RESOLVED,
            SupportCase.Status.REJECTED,
        },
        SupportCase.Status.RESOLVED: {SupportCase.Status.REOPENED, SupportCase.Status.ARCHIVED},
        SupportCase.Status.REJECTED: {SupportCase.Status.REOPENED, SupportCase.Status.ARCHIVED},
        SupportCase.Status.REOPENED: {
            SupportCase.Status.ASSIGNED,
            SupportCase.Status.WAITING_ON_USER,
            SupportCase.Status.WAITING_ON_INTERNAL_REVIEW,
            SupportCase.Status.RESOLVED,
            SupportCase.Status.REJECTED,
        },
        SupportCase.Status.ARCHIVED: set(),
    }

    @staticmethod
    def submitter_type_for(user: User) -> str:
        return ""

    @staticmethod
    def platform_roles_for(user: User) -> set[str]:
        return set(
            user.platform_role_assignments.filter(revoked_at__isnull=True).values_list(
                "platform_role__code", flat=True
            )
        )

    @classmethod
    def assert_has_platform_case_access(cls, user: User) -> None:
        if not cls.platform_roles_for(user):
            raise PermissionDeniedError("An authorised platform support role is required.")

    @classmethod
    def can_view_as_operator(cls, user: User, support_case: SupportCase) -> bool:
        roles = cls.platform_roles_for(user)
        if "super_admin" in roles:
            return True
        return bool(roles & cls._ROLES_BY_CASE_TYPE[support_case.case_type])

    @classmethod
    def can_operate(cls, user: User, support_case: SupportCase) -> bool:
        roles = cls.platform_roles_for(user)
        if "super_admin" in roles:
            return True
        return bool(roles & cls._ROLES_BY_CASE_TYPE[support_case.case_type])

    @classmethod
    def assert_can_view_as_operator(cls, user: User, support_case: SupportCase) -> None:
        if not cls.can_view_as_operator(user, support_case):
            raise PermissionDeniedError("Your platform role is not responsible for this support case.")

    @classmethod
    def assert_can_operate(cls, user: User, support_case: SupportCase) -> None:
        if not cls.can_operate(user, support_case):
            raise PermissionDeniedError("Your platform role cannot update this support case.")

    @classmethod
    def operator_queryset(cls, user: User):
        return None

    @classmethod
    @transaction.atomic
    def create_case(cls, *, actor: User, data: dict[str, Any], tenant: Any | None = None) -> SupportCase:
        return None

    @staticmethod
    def get_owned_case(case_id: Any, user: User) -> SupportCase:
        return None

    @classmethod
    def add_submitter_follow_up(cls, *, support_case: SupportCase, actor: User, body: str) -> SupportCaseMessage:
        return None

    @classmethod
    @transaction.atomic
    def assign(cls, *, support_case: SupportCase, actor: User, assigned_to_id: Any | None) -> SupportCase:
        return None

    @classmethod
    @transaction.atomic
    def add_operator_message(cls, *, support_case: SupportCase, actor: User, body: str, visibility: str) -> SupportCaseMessage:
        return None

    @classmethod
    @transaction.atomic
    def update_status(cls, *, support_case: SupportCase, actor: User, new_status: str, notes: str = "") -> SupportCase:
        return None
