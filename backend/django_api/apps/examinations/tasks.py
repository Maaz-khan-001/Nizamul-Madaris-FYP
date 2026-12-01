from __future__ import annotations

import logging

from celery import shared_task

logger = logging.getLogger(__name__)


@shared_task(name="apps.examinations.tasks.advance_exam_statuses", madrasa_arg=None)
def advance_exam_statuses() -> dict:
    return {}


@shared_task(name="apps.examinations.tasks.flush_timetable_notices", madrasa_arg=None)
def flush_timetable_notices() -> dict:
    return {}
