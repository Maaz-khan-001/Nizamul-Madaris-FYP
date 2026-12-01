from celery import shared_task

from apps.common.jobs import audited_job


@shared_task
@audited_job
def generate_due_billing_cycles() -> dict[str, int]:
    return {}


@shared_task
@audited_job
def progress_subscription_states() -> dict[str, int]:
    return {}


@shared_task
def dispatch_subscription_reminders() -> dict[str, int]:
    return {}


@shared_task
@audited_job
def retry_failed_saved_method_payments() -> dict[str, int]:
    return {}


@shared_task
@audited_job
def process_gateway_event_task(event_pk: str) -> str:
    return ""


@shared_task
@audited_job
def retry_unprocessed_gateway_events(min_age_seconds: int = 120) -> dict[str, int]:
    return {}


@shared_task
@audited_job
def reconcile_pending_payment_attempts() -> dict[str, int | str]:
    return {}
