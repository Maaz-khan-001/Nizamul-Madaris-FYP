from __future__ import annotations

from typing import Any

from django.db import transaction
from django.utils import timezone

from apps.common.enums import ExamStatus
from apps.common.exceptions import NotFoundError, ValidationError
from apps.common.resolve import get_in_madrasa
from apps.examinations.exceptions import InvalidExamTransitionError
from apps.examinations.models import Exam, ExamTimetableEntry


class ExaminationService:

    @staticmethod
    def list_exams(tenant: Any, filters: dict[str, Any]) -> Any:
        return None

    @staticmethod
    def get_exam(tenant: Any, exam_id: Any) -> Exam:
        try:
            return get_in_madrasa(ExaminationService.list_exams(tenant, {}), tenant, exam_id)
        except NotFoundError as exc:
            raise NotFoundError("Exam not found.") from exc


    @staticmethod
    @transaction.atomic
    def create_exam(tenant: Any, actor: Any, payload: dict[str, Any], request: Any | None = None) -> Exam:
        return None

    @staticmethod
    @transaction.atomic
    def update_exam(tenant: Any, actor: Any, exam_id: Any, payload: dict[str, Any], request: Any | None = None) -> Exam:
        return None

    @staticmethod
    def delete_exam(tenant: Any, exam_id: Any) -> None:
        exam = ExaminationService.get_exam(tenant, exam_id)
        if exam.status not in {ExamStatus.COMPLETED, ExamStatus.CANCELLED}:
            raise ValidationError("Only completed or cancelled exams can be deleted.")
        exam.deleted_at = timezone.now()
        exam.save()


    @staticmethod
    def _do_publish(tenant: Any, actor: Any, exam: Exam, request: Any | None = None) -> None:
        return None

    @staticmethod
    @transaction.atomic
    def publish_exam(tenant: Any, actor: Any, exam_id: Any, request: Any | None = None) -> Exam:
        exam = ExaminationService.get_exam(tenant, exam_id)
        Exam.objects.select_for_update().get(pk=exam.pk)
        if exam.status != ExamStatus.DRAFT:
            raise InvalidExamTransitionError("Only draft exams can be published.")
        ExaminationService._do_publish(tenant, actor, exam, request)
        return ExaminationService.get_exam(tenant, exam.id)

    @staticmethod
    @transaction.atomic
    def complete_exam(tenant: Any, actor: Any, exam_id: Any, request: Any | None = None) -> Exam:
        return None

    @staticmethod
    @transaction.atomic
    def cancel_exam(tenant: Any, actor: Any, exam_id: Any, reason: str, request: Any | None = None) -> Exam:
        return None


    @staticmethod
    @transaction.atomic
    def create_timetable_entries(
        tenant: Any, actor: Any, exam_id: Any, entries: list[dict[str, Any]], request: Any | None = None,
    ) -> list[ExamTimetableEntry]:
        return []

    @staticmethod
    @transaction.atomic
    def update_timetable_entry(
        tenant: Any, actor: Any, exam_id: Any, entry_id: Any, payload: dict[str, Any], request: Any | None = None,
    ) -> ExamTimetableEntry:
        return None

    @staticmethod
    @transaction.atomic
    def publish_timetable(tenant: Any, actor: Any, exam_id: Any, request: Any | None = None) -> Exam:
        return None

    @staticmethod
    @transaction.atomic
    def notify_timetable_now(tenant: Any, actor: Any, exam_id: Any) -> bool:
        return False

    @staticmethod
    @transaction.atomic
    def delete_timetable_entry(
        tenant: Any, actor: Any, exam_id: Any, entry_id: Any, request: Any | None = None,
    ) -> None:
        return None

    @staticmethod
    def validate_result_link(tenant: Any, exam_id: Any, track_type: str, *, darja_id: Any = None, school_class_id: Any = None) -> Exam:
        return None
