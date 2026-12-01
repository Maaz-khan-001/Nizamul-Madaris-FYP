from __future__ import annotations

import logging

from celery import shared_task

logger = logging.getLogger(__name__)


@shared_task(name="apps.attendance.tasks.lock_attendance_months", madrasa_arg=None)
def lock_attendance_months() -> dict:
    return {}
