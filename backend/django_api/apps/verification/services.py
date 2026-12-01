import logging
from typing import TYPE_CHECKING

from django.db import transaction

from apps.verification.models import ReviewCase, ReviewComment

if TYPE_CHECKING:
    from apps.identity.models import User

logger = logging.getLogger(__name__)

BULK_REJECT_ALLOWED_STATES = {ReviewCase.CaseStatus.OPEN}
TERMINAL_STATES = {ReviewCase.CaseStatus.APPROVED, ReviewCase.CaseStatus.REJECTED}


class RegistrationApprovalService:

    @classmethod
    @transaction.atomic
    def approve(cls, case: ReviewCase, actor: "User", notes: str = "") -> dict:
        return {}


    @classmethod
    @transaction.atomic
    def reject(
        cls,
        case: ReviewCase,
        actor: "User",
        reason: str,
        reason_code: str,
    ) -> None:
        return None

    @classmethod
    @transaction.atomic
    def request_changes(
        cls,
        case: ReviewCase,
        actor: "User",
        required_changes: list[str],
        notes: str = "",
        field_reasons: dict[str, str] | None = None,
    ) -> None:
        return None

    @classmethod
    @transaction.atomic
    def bulk_reject(
        cls,
        case_ids: list[str],
        actor: "User",
        reason_code: str,
        reason: str = "Bulk rejection.",
    ) -> dict:
        return {}


class RegistrationReviewService:

    @staticmethod
    @transaction.atomic
    def assign(
        case: ReviewCase,
        actor: "User",
        assignee: "User",
        request=None,
    ) -> ReviewCase:
        return None

    @staticmethod
    @transaction.atomic
    def unassign(
        case: ReviewCase,
        actor: "User",
        request=None,
    ) -> ReviewCase:
        return None

    @staticmethod
    @transaction.atomic
    def add_comment(
        case: ReviewCase,
        actor: "User",
        body: str,
        visibility: str,
        request=None,
    ) -> ReviewComment:
        return None
