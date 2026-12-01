from __future__ import annotations

from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly, Requires
from apps.common.access.engine import AccessGate
from apps.common.enums import ExamStatus
from apps.common.pagination import LookupPagination, paginated_list
from apps.common.responses import success_response
from apps.examinations.models import Exam
from apps.examinations.serializers import (
    ExamCancelSerializer,
    ExamCreateSerializer,
    ExamDetailSerializer,
    ExamUpdateSerializer,
    ExamTimetableEntrySerializer,
    TimetableCreateSerializer,
    TimetableUpdateSerializer,
)
from apps.examinations.services import ExaminationService


def _paginate(request: Request, queryset: object) -> Response:
    return paginated_list(request, queryset, serializer_class=ExamDetailSerializer)


MANAGE_EXAMS = Requires("exams.manage", module="examination_management", action_group="daily_work")
VIEW_EXAMS = Requires("exams.view", module="examination_management", action_group="read")


def _hide_draft_from_readers(request: Request, exam: Exam) -> None:
    if exam.status == ExamStatus.DRAFT and not request.access.has("exams.manage"):
        from apps.common.exceptions import NotFoundError

        raise NotFoundError("Exam not found.")


class ExamListCreateView(APIView):

    access = {
        "GET": Requires("exams.view", module="examination_management", action_group="read"),
        "POST": Requires("exams.manage", module="examination_management", action_group="daily_work"),
    }
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        queryset = ExaminationService.list_exams(request.tenant, request.query_params)
        if not request.access.has("exams.manage"):
            queryset = queryset.exclude(status=ExamStatus.DRAFT)
        return _paginate(request, queryset)

    def post(self, request: Request) -> Response:
        serializer = ExamCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        exam = ExaminationService.create_exam(request.tenant, request.user, serializer.validated_data, request)
        return success_response(
            data={"exam_id": str(exam.id), "status": exam.status},
            http_status=status.HTTP_201_CREATED,
        )


class ExamDetailView(APIView):

    access = {"GET": VIEW_EXAMS, "PATCH": MANAGE_EXAMS, "DELETE": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def get(self, request: Request, pk) -> Response:
        exam = ExaminationService.get_exam(request.tenant, pk)
        _hide_draft_from_readers(request, exam)
        return success_response(ExamDetailSerializer(exam).data)

    def patch(self, request: Request, pk) -> Response:
        current_exam = ExaminationService.get_exam(request.tenant, pk)

        serializer = ExamUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)

        exam = ExaminationService.update_exam(request.tenant, request.user, pk, serializer.validated_data, request)
        return success_response(ExamDetailSerializer(exam).data)

    def delete(self, request: Request, pk) -> Response:
        ExaminationService.delete_exam(request.tenant, pk)
        return success_response(data={"id": str(pk)}, message="Exam deleted.")


class ExamPublishView(APIView):

    access = {"PATCH": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def patch(self, request: Request, pk) -> Response:
        exam = ExaminationService.publish_exam(request.tenant, request.user, pk, request)
        return success_response({"exam_id": str(exam.id), "status": exam.status})


class ExamCompleteView(APIView):

    access = {"PATCH": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def patch(self, request: Request, pk) -> Response:
        exam = ExaminationService.complete_exam(request.tenant, request.user, pk, request)
        return success_response({"exam_id": str(exam.id), "status": exam.status})


class ExamCancelView(APIView):

    access = {"POST": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def post(self, request: Request, pk) -> Response:
        serializer = ExamCancelSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        exam = ExaminationService.cancel_exam(
            request.tenant,
            request.user,
            pk,
            serializer.validated_data["reason"],
            request=request,
        )
        return success_response({"exam_id": str(exam.id), "status": exam.status})


class ExamTimetableView(APIView):

    access = {"GET": VIEW_EXAMS, "POST": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def get(self, request: Request, pk) -> Response:
        exam = ExaminationService.get_exam(request.tenant, pk)
        _hide_draft_from_readers(request, exam)
        return paginated_list(
            request, exam.timetable_entries.all(), serializer_class=ExamTimetableEntrySerializer,
            pagination_class=LookupPagination,
        )

    def post(self, request: Request, pk) -> Response:
        serializer = TimetableCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class ExamTimetableEntryDetailView(APIView):

    access = {"PATCH": MANAGE_EXAMS, "DELETE": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def patch(self, request: Request, pk, entry_id) -> Response:
        serializer = TimetableUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request: Request, pk, entry_id) -> Response:
        ExaminationService.delete_timetable_entry(request.tenant, request.user, pk, entry_id, request)
        return success_response(data={"id": str(entry_id)}, message="Timetable entry deleted.")


class ExamTimetablePublishView(APIView):

    access = {"PATCH": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def patch(self, request: Request, pk) -> Response:
        exam = ExaminationService.publish_timetable(request.tenant, request.user, pk, request)
        return success_response(
            {
                "exam_id": str(exam.id),
                "timetable_published_at": exam.timetable_published_at,
                "status": exam.status,
            }
        )


class ExamTimetableNotifyView(APIView):

    access = {"POST": MANAGE_EXAMS}
    permission_classes = [AccessGate]

    def post(self, request: Request, pk) -> Response:
        sent = ExaminationService.notify_timetable_now(request.tenant, request.user, pk)
        return success_response({"exam_id": str(pk), "sent": sent})


class MyExamsView(APIView):

    access = {"GET": OwnRecordsOnly("the signed-in student's own exams and timetable", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        return success_response(data={})
