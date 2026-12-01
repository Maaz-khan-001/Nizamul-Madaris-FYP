from __future__ import annotations

import logging
import re
from typing import Any


from apps.common.enums import AccountType
from apps.identity.models import User
from apps.notifications.models import Notification, NotificationPreference

logger = logging.getLogger(__name__)

CRITICAL_NOTIFICATION_TYPES = frozenset(
    {
        "account_status",
        "account_freeze",
        "registration_decision",
        "subscription_suspended",
        "platform_error",
    }
)

DEFAULT_PREFS_BY_ACCOUNT: dict[str, dict[str, bool]] = {
    AccountType.STUDENT_PUBLIC: {
        "admission_announcements": True,
        "results_uploaded": True,
        "events_announcements": True,
        "portfolio_updates": True,
        "fee_updates": True,
        "platform_announcements": True,
    },
    AccountType.TEACHER: {
        "job_application_status": True,
        "job_matching": True,
        "platform_announcements": True,
    },
    AccountType.INSTITUTION_REP: {
        "changes_requested": True,
        "job_application_received": True,
        "staff_appointment_created": True,
        "subscription_reminders": True,
        "subscription_payment_confirmed": True,
        "subscription_grace": True,
        "budget_threshold": True,
        "fee_updates": True,
        "platform_announcements": True,
    },
    AccountType.ADMIN: {
        "pending_registration": True,
        "complaints_feedback": True,
        "content_reports": True,
        "subscription_overdue": True,
    },
}

DELIVERY_DEFAULT_PREFS: dict[str, Any] = {
    "quiet_hours_enabled": True,
    "quiet_hours_start": 23,
    "quiet_hours_end": 7,
    "sound_critical": True,
    "sound_non_critical": False,
}


class NotificationPreferenceService:

    @staticmethod
    def get_or_create_for(user: User) -> NotificationPreference:
        return None

    @staticmethod
    def serialize(pref: NotificationPreference) -> dict[str, Any]:
        return {
            "master_enabled": pref.master_enabled,
            "prefs_json": pref.prefs_json,
            "critical_types": sorted(CRITICAL_NOTIFICATION_TYPES),
        }

    @staticmethod
    def update(user: User, data: dict[str, Any]) -> NotificationPreference:
        return None


class NotificationTemplateService:

    _TOKEN = re.compile(r"{{\s*([A-Za-z0-9_]+)\s*}}")

    @classmethod
    def render(
        cls,
        *,
        notification_type: str,
        channel: str,
        language: str,
        context: dict[str, Any],
        fallback_title: str,
        fallback_body: str,
    ) -> tuple[str, str]:
        return ()


class NotificationDispatchService:

    @staticmethod
    def dispatch(
        user: User,
        event_type: str,
        title: str,
        body: str,
        *,
        tenant: Any | None = None,
        data: dict[str, Any] | None = None,
        is_critical: bool = False,
        channels: tuple[str, ...] = ("in_app", "email", "fcm"),
        idempotency_key: str | None = None,
        preference_key: str | None = None,
        notification_type: str | None = None,
        language: str = "en",
        template_context: dict[str, Any] | None = None,
    ) -> Notification:
        return None

    @staticmethod
    def registration_applicant(case_id: str) -> User | None:
        from apps.verification.models import ReviewCase

        case = ReviewCase.objects.select_related("created_by").filter(id=case_id).first()
        return case.created_by if case else None

    @staticmethod
    def platform_verifiers():
        return None
