import logging

from celery import shared_task

logger = logging.getLogger(__name__)


@shared_task(bind=True, max_retries=5, default_retry_delay=30)
def dispatch_domain_events(self) -> dict:
    return {}


def _notify_tenant_guardian_event(event_type: str, payload: dict) -> None:
    return None


def _notify_tenant_attendance_event(event_type: str, payload: dict) -> None:
    return None


def _notify_subscription_event(event_type: str, payload: dict) -> None:
    return None


def _notify_platform_support_case_submitted(payload: dict) -> None:
    return None


def _notify_support_case_status_changed(payload: dict) -> None:
    return None


def _notify_support_case_response_added(payload: dict) -> None:
    return None


def _notify_platform_new_registration(payload: dict) -> None:
    return None


def _notify_institution_approved(payload: dict) -> None:
    return None


def _notify_institution_rejected(payload: dict) -> None:
    return None


def _notify_platform_new_teacher_registration(payload: dict) -> None:
    return None


def _notify_teacher_approved(payload: dict) -> None:
    return None


def _notify_teacher_rejected(payload: dict) -> None:
    return None


def _notify_registration_changes_requested(payload: dict) -> None:
    return None


def _notify_platform_profile_change(payload: dict) -> None:
    return None


def _notify_institution_profile_approved(payload: dict) -> None:
    return None


def _notify_institution_profile_rejected(payload: dict) -> None:
    return None


def _notify_member_invited(payload: dict) -> None:
    return None


def _notify_tenant_job_application_submitted(payload: dict) -> None:
    return None


def _notify_teacher_application_status_changed(payload: dict) -> None:
    return None


def _notify_teacher_application_note_sent(payload: dict) -> None:
    return None


def _notify_tenant_application_accepted(payload: dict) -> None:
    return None


def _notify_matching_job_posting(payload: dict) -> None:
    return None


def _notify_posting_closed_or_removed(event_type: str, payload: dict) -> None:
    return None


def _notify_academic_results(event_type: str, payload: dict) -> None:
    return None


def _notify_tenant_budget_threshold(payload: dict) -> None:
    return None


def _notify_student_portfolio_record(event_type: str, payload: dict) -> None:
    return None


def _notify_student_fee_receipt(payload: dict) -> None:
    return None


def _notify_tenant_late_fee(payload: dict) -> None:
    return None


def _notify_tenant_event_published(payload: dict) -> None:
    return None


def _notify_platform_content_report(payload: dict) -> None:
    return None


def _notify_platform_announcement(payload: dict) -> None:
    return None
