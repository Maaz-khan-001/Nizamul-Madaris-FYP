from __future__ import annotations

from typing import TYPE_CHECKING, Any

from apps.common.enums import UserStatus
from apps.identity.applicant_registration_service import INSTITUTION_RESUBMIT_FIELDS, TEACHER_RESUBMIT_FIELDS
from apps.verification.models import ReviewCase

if TYPE_CHECKING:
    from apps.identity.models import User

_UNDER_REVIEW_STATUSES = {
    ReviewCase.CaseStatus.OPEN,
    ReviewCase.CaseStatus.ASSIGNED,
    ReviewCase.CaseStatus.UNDER_REVIEW,
}

LIMITED_APPLICANT_LOGIN_STATUSES = frozenset(
    {"rejected", "changes_requested", "draft"}
)

_DRAFT_PAYLOAD_FIELDS: dict[str, frozenset[str]] = {
    "institution_registration": frozenset(INSTITUTION_RESUBMIT_FIELDS),
    "teacher_registration": frozenset(TEACHER_RESUBMIT_FIELDS - {"credential_documents"}),
}


def allows_limited_applicant_login(user: "User") -> bool:
    if user.status != UserStatus.PENDING_APPROVAL:
        return False
    reg = build_registration_status(user)
    if reg is None:
        return False
    return reg.get("status") in LIMITED_APPLICANT_LOGIN_STATUSES


def build_registration_status(user: "User") -> dict[str, Any] | None:
    return None
