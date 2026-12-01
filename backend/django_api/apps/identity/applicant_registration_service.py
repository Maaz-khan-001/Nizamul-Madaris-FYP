from __future__ import annotations

import re
from typing import TYPE_CHECKING, Any

from django.db import transaction

from apps.verification.models import ReviewCase

if TYPE_CHECKING:
    from apps.identity.models import User

RESUBMIT_ALLOWED = {
    ReviewCase.CaseStatus.REJECTED,
    ReviewCase.CaseStatus.CHANGES_REQUESTED,
}

INSTITUTION_RESUBMIT_COMPANION_FIELDS = {
    "name": {"name_ur"},
    "name_ur": {"name"},
    "proof_document": {"documents"},
    "affiliation_document": {"documents"},
    "documents": {"proof_document", "affiliation_document"},
}

TEACHER_RESUBMIT_COMPANION_FIELDS = {
    "full_name": {"full_name_ur"},
    "full_name_ur": {"full_name"},
}

_FIELD_KEY = re.compile(r"[a-z][a-z0-9_]*")


def requested_field_keys(case: ReviewCase) -> set[str]:
    return {
        str(item)
        for item in (case.payload.get("requested_changes") or [])
        if _FIELD_KEY.fullmatch(str(item))
    }


TEACHER_RESUBMIT_FIELDS = {
    "full_name",
    "full_name_ur",
    "location_id",
    "maslak_id",
    "qualifications",
    "subjects",
    "years_experience",
    "bio",
    "credential_documents",
}

INSTITUTION_RESUBMIT_FIELDS = {
    "institution_type",
    "name",
    "name_ur",
    "founding_year",
    "location_id",
    "address",
    "contact_full_name",
    "contact_phone",
    "head_name",
    "head_phone",
    "whatsapp_number",
    "maslak_ids",
    "category_ids",
    "open_to_all_maslaks",
    "board_affiliation",
    "documents",
}


class ApplicantRegistrationService:


    @staticmethod
    @transaction.atomic
    def save_draft(user: "User", payload: dict[str, Any], request: Any | None = None) -> dict:
        return {}

    @staticmethod
    @transaction.atomic
    def resubmit_institution(
        user: "User",
        fields: dict[str, Any],
        request: Any | None = None,
    ) -> dict:
        return {}

    @staticmethod
    @transaction.atomic
    def resubmit_teacher(
        user: "User",
        fields: dict[str, Any],
        request: Any | None = None,
    ) -> dict:
        return {}
