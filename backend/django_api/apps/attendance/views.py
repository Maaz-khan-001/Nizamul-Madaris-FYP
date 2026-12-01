
from rest_framework import status
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.access.scope import ScopeFields, allows_record
from apps.common.exceptions import MadarisBaseException
from apps.common.pagination import paginated_list
from apps.common.resolve import get_in_madrasa
from apps.common.responses import success_response

from .models import AttendanceSession
from .serializers import (
    AttendanceCorrectionRequestSerializer,
    AttendanceSessionCreateSerializer,
    AttendanceSessionDetailSerializer,
    TenantAttendanceSettingSerializer,
)
from .services import threshold_history, get_tenant_attendance_threshold

MODULE = "core"
VIEW_ATTENDANCE = Requires("attendance.view", module=MODULE, action_group="read")
MARK_ATTENDANCE = Requires("attendance.mark", module=MODULE, action_group="daily_work")
PLACE_FIELDS = ScopeFields(subject=None)


class CodedBadRequest(MadarisBaseException):

    status_code = status.HTTP_400_BAD_REQUEST
    default_code = "BAD_REQUEST"


def _paginate(request, queryset, serializer_class):
    return paginated_list(request, queryset, serializer_class=serializer_class)


def _session_in_scope(request, session_id, code):
    from apps.common.exceptions import NotFoundError

    session = get_in_madrasa(
        AttendanceSession.objects.select_related("darja", "school_class", "submitted_by"), request, session_id,
    )
    if not allows_record(request.access, code, session):
        raise NotFoundError()
    return session


class AttendanceRosterView(APIView):

    access = {"GET": MARK_ATTENDANCE}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class AttendanceSessionCreateView(APIView):

    access = {"POST": MARK_ATTENDANCE}
    permission_classes = [AccessGate]

    def post(self, request):
        serializer = AttendanceSessionCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AttendanceSessionListView(APIView):

    access = {"GET": VIEW_ATTENDANCE}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class AttendanceSessionDetailView(APIView):

    access = {"GET": VIEW_ATTENDANCE}
    permission_classes = [AccessGate]

    def get(self, request, session_id):
        session = _session_in_scope(request, session_id, "attendance.view")
        session = AttendanceSession.objects.prefetch_related(
            "entries__tenant_student", "corrections__tenant_student", "corrections__corrected_by",
        ).select_related("darja", "school_class", "submitted_by").get(pk=session.pk)
        serializer = AttendanceSessionDetailSerializer(session)
        return success_response(data=serializer.data)


class AttendanceSessionCorrectionView(APIView):

    access = {"PATCH": MARK_ATTENDANCE}
    permission_classes = [AccessGate]

    def patch(self, request, session_id):
        serializer = AttendanceCorrectionRequestSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AttendanceAnalyticsView(APIView):

    access = {"GET": VIEW_ATTENDANCE}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class LowAttendanceListView(APIView):

    access = {"GET": VIEW_ATTENDANCE}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class AttendanceThresholdSettingView(APIView):

    access = {
        "GET": Requires("attendance.settings", "attendance.view", module=MODULE, action_group="read"),
        "PATCH": Requires("attendance.settings", module=MODULE, action_group="daily_work"),
    }
    permission_classes = [AccessGate]

    def get(self, request):
        threshold = get_tenant_attendance_threshold(request.tenant)
        return success_response(data={
            "low_attendance_threshold_pct": float(threshold),
            "history": threshold_history(request.tenant),
        })

    def patch(self, request):
        serializer = TenantAttendanceSettingSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})
