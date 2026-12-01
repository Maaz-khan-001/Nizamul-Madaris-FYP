from __future__ import annotations

import logging
from celery import shared_task


logger = logging.getLogger(__name__)


@shared_task(bind=True, max_retries=3, madrasa_arg=None)
def evaluate_consecutive_absence_alerts(
    self,
    tenant_id: str | None = None,
    session_date: str | None = None,
):
    return None


@shared_task(bind=True, max_retries=3, madrasa_arg=None)
def send_monthly_guardian_summaries(self, tenant_id: str | None = None, month_label: str | None = None):
    return None


def dispatch_guardian_result_notifications(event_type: str, payload: dict) -> dict:
    return {}


@shared_task(bind=True, max_retries=3)
def send_absence_alert_task(self, tenant_id: str, student_id: str, consecutive_days: int):
    return None


@shared_task(bind=True, max_retries=3)
def send_fee_notification_task(self, tenant_id: str, fee_due_record_id: str, is_overdue: bool = False):
    return None


@shared_task(bind=True, max_retries=3)
def send_discipline_alert_task(self, tenant_id: str, student_id: str, discipline_record_id: str):
    return None
