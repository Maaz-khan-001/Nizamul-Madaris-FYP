
from rest_framework import status
from rest_framework.exceptions import PermissionDenied
from rest_framework.views import APIView

from apps.academics.models import (
    AcademicResultSubmission,
    MadrasaSyllabusDocument,
    ResultPdfUpload,
    TenantGradeBandSet,
)
from apps.academics.serializers import (
    AcademicResultEntrySerializer,
    AcademicResultSubmissionSerializer,
    DarsENizamiResultSubmissionCreateSerializer,
    MadrasaSyllabusDocumentCreateSerializer,
    MadrasaSyllabusDocumentSerializer,
    MadrasaSyllabusDocumentUpdateSerializer,
    ResultPdfUploadCreateSerializer,
    ResultPdfUploadSerializer,
    SchoolTrackResultSubmissionCreateSerializer,
    TenantGradeBandSetCreateSerializer,
    TenantGradeBandSetSerializer,
)
from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.access.scope import ScopeFields, allows_values
from apps.common.audit import log_audit
from apps.common.exceptions import NotFoundError
from apps.common.pagination import paginated_list
from apps.common.resolve import get_in_madrasa, in_madrasa
from apps.common.responses import success_response
from django.shortcuts import get_object_or_404

MODULE = "core"
RESULT_FIELDS = ScopeFields(subject=None)
SETUP_READ_CODES = ("academic.view", "results.view", "results.enter")
READ_SETUP = Requires(*SETUP_READ_CODES, module=MODULE, action_group="read")
MANAGE_SETUP = Requires("academic.manage", module=MODULE, action_group="daily_work")
ENTER_RESULTS = Requires("results.enter", module=MODULE, action_group="daily_work")
VIEW_RESULTS = Requires("results.view", "results.enter", module=MODULE, action_group="read")
SYLLABUS_READ = Requires("syllabus.view", module=MODULE, action_group="read")
SYLLABUS_MANAGE = Requires("syllabus.manage", module=MODULE, action_group="daily_work")
FILES_READ = Requires("hifz.view", "results.view", module=MODULE, action_group="read")
FILES_MANAGE = Requires("results.manage_sheet", module=MODULE, action_group="daily_work")


def _require_whole_madrasa_files(request):
    if not (request.access.has("hifz.view") or request.access.has("results.view")):
        raise PermissionDenied("Result files are open to the whole-madrasa roles only.")


def _own_submission(request, pk, queryset):
    submission = get_in_madrasa(queryset, request, pk)
    if not any(
        allows_values(request.access, code, submission, RESULT_FIELDS) for code in ("results.view", "results.enter")
    ):
        raise NotFoundError()
    return submission


def _paginate(request, queryset, serializer_class):
    return paginated_list(request, queryset, serializer_class=serializer_class, context={"request": request})


class TenantSyllabusListCreateView(APIView):
    access = {"GET": SYLLABUS_READ, "POST": SYLLABUS_MANAGE}
    permission_classes = [AccessGate]

    def get(self, request):
        queryset = in_madrasa(MadrasaSyllabusDocument, request).select_related("file", "programme")
        track_type = request.query_params.get("track_type") or request.query_params.get("track")
        document_status = request.query_params.get("status", MadrasaSyllabusDocument.Status.ACTIVE)
        if track_type:
            if track_type in ("school", "school_track", "hybrid"):
                queryset = queryset.filter(track_type=MadrasaSyllabusDocument.TrackType.SCHOOL)
            else:
                queryset = queryset.filter(track_type=MadrasaSyllabusDocument.TrackType.MADRASA)
        if document_status:
            queryset = queryset.filter(status=document_status)
        return _paginate(request, queryset, MadrasaSyllabusDocumentSerializer)

    def post(self, request):
        serializer = MadrasaSyllabusDocumentCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TenantSyllabusDetailView(APIView):
    access = {"GET": SYLLABUS_READ, "PATCH": SYLLABUS_MANAGE, "DELETE": SYLLABUS_MANAGE}
    permission_classes = [AccessGate]

    def get_object(self, request, pk):
        return get_in_madrasa(MadrasaSyllabusDocument.objects.select_related("file", "programme"), request, pk)

    def get(self, request, pk):
        document = self.get_object(request, pk)
        return success_response(
            MadrasaSyllabusDocumentSerializer(document, context={"request": request}).data
        )

    def patch(self, request, pk):
        serializer = MadrasaSyllabusDocumentUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request, pk):
        document = self.get_object(request, pk)
        log_audit(
            "syllabus.document_deleted",
            actor=request.user,
            tenant=request.tenant,
            resource_type="madrasa_syllabus_document",
            resource_id=str(document.id),
            new_value={"title": document.title},
        )
        document.delete()
        return success_response({"deleted": True}, http_status=status.HTTP_200_OK)


class TenantGradeBandSetListCreateView(APIView):
    access = {"GET": READ_SETUP, "POST": MANAGE_SETUP}
    permission_classes = [AccessGate]

    def get(self, request):
        queryset = in_madrasa(TenantGradeBandSet, request).prefetch_related("items")
        owner_type = request.query_params.get("owner_type")
        if owner_type:
            queryset = queryset.filter(owner_type=owner_type)
        if request.query_params.get("status"):
            queryset = queryset.filter(status=request.query_params["status"])
        return _paginate(request, queryset, TenantGradeBandSetSerializer)

    def post(self, request):
        serializer = TenantGradeBandSetCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TenantGradeBandSetDetailView(APIView):
    access = {"GET": READ_SETUP}
    permission_classes = [AccessGate]

    def get(self, request, pk):
        grade_band_set = get_in_madrasa(TenantGradeBandSet.objects.prefetch_related("items"), request, pk)
        return success_response(TenantGradeBandSetSerializer(grade_band_set).data)


class DarsENizamiRosterView(APIView):
    access = {"GET": ENTER_RESULTS}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class DarsENizamiResultSubmissionView(APIView):
    access = {"POST": ENTER_RESULTS}
    permission_classes = [AccessGate]

    def post(self, request):
        serializer = DarsENizamiResultSubmissionCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class DarsENizamiResultDetailView(APIView):
    access = {"GET": VIEW_RESULTS}
    permission_classes = [AccessGate]

    def get(self, request, pk):
        submission = _own_submission(
            request, pk,
            AcademicResultSubmission.objects.select_related(
                "darja", "submitted_by"
            ).prefetch_related("entries__tenant_student", "entries__marks__subject").filter(
                track_type=AcademicResultSubmission.TrackType.MADRASA,
            ),
        )
        return success_response(AcademicResultSubmissionSerializer(submission).data)


class SchoolTrackRosterView(APIView):
    access = {"GET": ENTER_RESULTS}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class SchoolTrackResultSubmissionView(APIView):
    access = {"POST": ENTER_RESULTS}
    permission_classes = [AccessGate]

    def post(self, request):
        serializer = SchoolTrackResultSubmissionCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class SchoolTrackResultDetailView(APIView):
    access = {"GET": VIEW_RESULTS}
    permission_classes = [AccessGate]

    def get(self, request, pk):
        submission = _own_submission(
            request, pk,
            AcademicResultSubmission.objects.select_related(
                "school_class", "submitted_by"
            ).prefetch_related("entries__tenant_student", "entries__marks__subject").filter(
                track_type=AcademicResultSubmission.TrackType.SCHOOL,
            ),
        )
        return success_response(AcademicResultSubmissionSerializer(submission).data)


class AcademicResultCardDataView(APIView):

    access = {"GET": VIEW_RESULTS}
    permission_classes = [AccessGate]

    _official_statuses = (
        AcademicResultSubmission.Status.SUBMITTED,
        AcademicResultSubmission.Status.LOCKED,
    )

    def get(self, request, pk):
        instance = get_object_or_404(AcademicResultSubmission.objects.none(), pk=pk)
        return success_response(data=AcademicResultEntrySerializer(instance).data)


class ResultPdfUploadListCreateView(APIView):
    access = {"GET": FILES_READ, "POST": FILES_MANAGE}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})

    def post(self, request):
        serializer = ResultPdfUploadCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class ResultPdfUploadDetailView(APIView):
    access = {"GET": FILES_READ, "PATCH": FILES_MANAGE, "DELETE": FILES_MANAGE}
    permission_classes = [AccessGate]

    def get_object(self, request, pk):
        return get_in_madrasa(ResultPdfUpload.objects.select_related("file", "programme"), request, pk)

    def get(self, request, pk):
        _require_whole_madrasa_files(request)
        result_file = self.get_object(request, pk)
        return success_response(
            ResultPdfUploadSerializer(result_file, context={"request": request}).data
        )

    def patch(self, request, pk):
        serializer = ResultPdfUploadSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request, pk):
        result_file = self.get_object(request, pk)
        log_audit(
            "result_file.deleted",
            actor=request.user,
            tenant=request.tenant,
            resource_type="result_pdf_upload",
            resource_id=str(result_file.id),
            new_value={"session_label": result_file.session_label},
        )
        result_file.delete()
        return success_response({"deleted": True}, http_status=status.HTTP_200_OK)
