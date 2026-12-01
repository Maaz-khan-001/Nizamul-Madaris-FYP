"""Examinations services 2."""
from __future__ import annotations

import datetime
import logging
from typing import Optional


from apps.common.enums import ExamStatus
from apps.examinations.models import Exam

logger = logging.getLogger(__name__)

NOTICE_QUIET_MINUTES = 15
OFFICIAL_SHEET_STATUSES = ("submitted", "locked", "correction_pending_tenant_review", "corrected")
OPEN_EXAM_STATES = (ExamStatus.SCHEDULED, ExamStatus.ACTIVE)


def phase_of(exam: Exam, today: Optional[datetime.date] = None) -> str:
    return ""


def record(exam: Exam, actor, audit_type: str, *, old: Optional[dict] = None, new: Optional[dict] = None,
           reason: str = "", request=None) -> None:
    return None


def missing_for_publish(exam: Exam) -> list[str]:
    return []


def advance_exam_statuses(today: Optional[datetime.date] = None) -> dict[str, int]:
    return {}
