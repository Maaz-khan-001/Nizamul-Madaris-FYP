from __future__ import annotations

import logging
from typing import Any

from django.db import transaction

from apps.common.exceptions import PermissionDeniedError
from apps.identity.models import User
from apps.verification.models import ReviewCase

logger = logging.getLogger(__name__)


def platform_roles(user: User) -> set[str]:
    return set()


def require_platform_role(user: User, allowed: set[str]) -> set[str]:
    roles = platform_roles(user)
    if not roles.intersection(allowed):
        raise PermissionDeniedError()
    return roles


class ContentModerationService:
    READ_ROLES = {"super_admin"}
    WRITE_ROLES = {"super_admin"}
    CLOSED_STATUSES = {
        ReviewCase.CaseStatus.APPROVED,
        ReviewCase.CaseStatus.REJECTED,
        ReviewCase.CaseStatus.CLOSED,
    }

    @classmethod
    def queryset(cls):
        return ReviewCase.objects.filter(
            case_type__in=[ReviewCase.CaseType.CONTENT_REPORT, ReviewCase.CaseType.EVENT_REPORT]
        ).select_related("created_by", "assigned_to", "tenant").order_by("-created_at")


    @classmethod
    @transaction.atomic
    def decide(cls, *, case_id, actor: User, action: str, reason: str, reauth_token: str | None, request=None):
        return None


class CredentialModerationService:
    READ_ROLES = {"super_admin"}
    WRITE_ROLES = {"super_admin"}

    @staticmethod
    def serialize(credential) -> dict[str, Any]:
        return {}

    @classmethod
    @transaction.atomic
    def decide(cls, *, credential_id, actor: User, decision: str, reason: str, request=None):
        return None


class UserAdminService:
    READ_ROLES = {
        "super_admin",
    }

    @staticmethod
    def serialize(user: User) -> dict[str, Any]:
        return {}

    @classmethod
    @transaction.atomic
    def set_status(cls, *, user_id, actor: User, new_status: str, reason: str, reauth_token=None, request=None):
        return None


class ReferenceAdminService:

    @classmethod
    def model(cls, ref_type: str):
        return None

    @classmethod
    def normalize(cls, ref_type: str, data: dict, *, partial=False) -> dict:
        return {}


    @classmethod
    def create(cls, *, ref_type: str, data: dict, actor: User, request=None):
        return None

    @classmethod
    def update(cls, *, ref_type: str, row_id, data: dict, actor: User, request=None):
        return None


def platform_analytics() -> dict[str, Any]:
    return {}


class SubscriptionAdminService:
    READ_ROLES = {"super_admin"}
    WRITE_ROLES = {"super_admin"}

    @classmethod
    def serialize(cls, subscription) -> dict[str, Any]:
        return {}

    @classmethod
    def get_snapshot(cls, *, snapshot_id, actor: User):
        return None

    @classmethod
    @transaction.atomic
    def override(cls, *, subscription_id, actor: User, action: str, reason: str, new_period_end=None, reauth_token=None, request=None):
        return None


    @staticmethod
    def serialize_snapshot(snapshot) -> dict[str, Any]:
        return {}

    @classmethod
    @transaction.atomic
    def adjust_snapshot(cls, *, tenant_id, actor: User, amount, reason: str, request=None):
        return None
