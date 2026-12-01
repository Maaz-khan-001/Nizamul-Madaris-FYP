from __future__ import annotations

import logging

from django.db import transaction
from django.utils import timezone

from apps.common.enums import GuardianCommStatus, GuardianMessageType

MAX_GUARDIANS_PER_STUDENT = 4
from apps.guardian_comm.models import GuardianCommunicationLog, GuardianContact, TenantGuardianSettings

logger = logging.getLogger(__name__)


def _check_parent_comm_entitlement(tenant) -> bool:
    return False


def contacts_sharing_phone(tenant, contact: GuardianContact) -> list:
    return []


class GuardianContactService:

    @staticmethod
    @transaction.atomic
    def ensure_student_contact(tenant, tenant_student_id):
        return None


    @staticmethod
    def list_contacts(tenant, tenant_student_id):
        return None

    @staticmethod
    def get_contact(tenant, tenant_student_id, contact_id) -> GuardianContact:
        return None


    @staticmethod
    @transaction.atomic
    def create_contact(tenant, tenant_student_id, data: dict, actor) -> GuardianContact:
        return None

    @staticmethod
    @transaction.atomic
    def update_contact(tenant, tenant_student_id, contact_id: str, data: dict, actor) -> GuardianContact:
        return None

    @staticmethod
    @transaction.atomic
    def soft_delete_contact(tenant, tenant_student_id: str, contact_id: str, actor) -> None:
        contact = GuardianContactService.get_contact(tenant, tenant_student_id, contact_id)
        contact.deleted_at = timezone.now()
        contact.updated_by = actor
        contact.save(update_fields=["deleted_at", "updated_by", "updated_at"])


class GuardianCommunicationService:

    @staticmethod
    def is_parent_comm_enabled(tenant) -> bool:
        return _check_parent_comm_entitlement(tenant)

    @staticmethod
    def get_settings(tenant) -> TenantGuardianSettings:
        return TenantGuardianSettings.get_or_create_defaults(tenant)

    @staticmethod
    def update_settings(tenant, data: dict, actor) -> TenantGuardianSettings:
        return None

    @staticmethod
    def log_queued(
        *,
        tenant,
        tenant_student=None,
        guardian_contact=None,
        message_type: str,
        channel: str,
        recipient_value: str,
        content_summary: str | None = None,
        is_critical: bool = False,
        language: str = "ur",
        trigger_key: str | None = None,
    ) -> GuardianCommunicationLog | None:
        return None

    @staticmethod
    def mark_sent(log_id, *, provider_reference: str | None = None, provider_response: str | None = None) -> None:
        GuardianCommunicationLog.objects.filter(id=log_id).update(
            status=GuardianCommStatus.SENT,
            sent_at=timezone.now(),
            provider_reference=provider_reference,
            provider_response=provider_response,
        )

    @staticmethod
    def mark_failed(
        log_id, *, provider_response: str | None = None,
        provider_reference: str | None = None,
    ) -> None:
        GuardianCommunicationLog.objects.filter(id=log_id).update(
            status=GuardianCommStatus.FAILED,
            provider_response=provider_response,
            provider_reference=provider_reference,
        )

    @staticmethod
    @transaction.atomic
    def resend(log_id: str, actor, *, tenant) -> GuardianCommunicationLog:
        return None

    @staticmethod
    def list_logs(tenant, filters: dict | None = None):
        return None


class GuardianDispatcher:


    @classmethod
    def dispatch_manual_sms(
        cls,
        *,
        tenant,
        contact: GuardianContact,
        message_type: str,
        content: str,
    ) -> GuardianCommunicationLog:
        return None

    @classmethod
    def dispatch_monthly_summary(cls, tenant, month_label: str, summary_data: dict) -> int:
        return 0

    @classmethod
    def dispatch_absence_alert(
        cls,
        tenant,
        tenant_student,
        consecutive_days: int,
        alert_date=None,
    ) -> int:
        return 0

    @classmethod
    def dispatch_result_notification(
        cls,
        *,
        tenant,
        result_entry,
        corrected: bool = False,
        trigger_key: str | None = None,
    ) -> int:
        return 0

    @classmethod
    def dispatch_result_file_notification(
        cls,
        *,
        tenant,
        tenant_student,
        session_label: str,
        trigger_key: str | None = None,
    ) -> int:
        return 0

    @classmethod
    def dispatch_fee_reminder(cls, tenant, fee_due_record) -> int:
        return cls._dispatch_fee_notification(
            tenant=tenant,
            fee_due_record=fee_due_record,
            message_type=GuardianMessageType.FEE_REMINDER,
            event_type="guardian.fee_reminder",
        )

    @classmethod
    def dispatch_fee_overdue(cls, tenant, fee_due_record) -> int:
        return cls._dispatch_fee_notification(
            tenant=tenant,
            fee_due_record=fee_due_record,
            message_type=GuardianMessageType.FEE_OVERDUE,
            event_type="guardian.fee_overdue",
        )

    @classmethod
    def _dispatch_fee_notification(cls, *, tenant, fee_due_record, message_type: str, event_type: str) -> int:
        return 0

    @classmethod
    def dispatch_discipline_alert(cls, tenant, tenant_student, discipline_record) -> int:
        return 0
