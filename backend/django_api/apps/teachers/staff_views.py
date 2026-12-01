from __future__ import annotations

import logging

from django.db import transaction
from rest_framework import status
from rest_framework.exceptions import NotFound
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly
from apps.common.access.engine import AccessGate
from apps.common.audit import audit_context
from apps.common.reasons import required_reason
from apps.common.resolve import cross_madrasa, get_in_madrasa
from apps.common.responses import error_response, success_response
from apps.teachers import assignments
from apps.teachers.models import StaffAppointment, StaffLinkRequest, TeacherProfile, TeachingAssignment
from apps.teachers.serializers import StaffAppointmentSerializer
from apps.teachers.views import STAFF_ADD, STAFF_EDIT, STAFF_VIEW, _staff_queryset

logger = logging.getLogger(__name__)

SEARCH_LIMIT = 5
SEARCH_PER_MINUTE = 30
MIN_QUERY = 3
CONTACT_SEARCHES_PER_DAY = 20


def _cancel_link_request(link: StaffLinkRequest, actor, tenant, reason: str = "") -> None:
    return None


def _staff_answer(request, staff_id, http_status=status.HTTP_200_OK):
    appointment = get_in_madrasa(_staff_queryset(request.tenant), request, staff_id)
    return success_response(
        data=StaffAppointmentSerializer(appointment, context={"request": request}).data, http_status=http_status
    )


def _open_person(request, staff_id) -> StaffAppointment:
    return get_in_madrasa(_staff_queryset(request.tenant), request, staff_id)


class StaffAssignmentCreateView(APIView):

    access = {"POST": STAFF_EDIT}
    permission_classes = [AccessGate]

    def post(self, request, staff_id):
        return success_response(data={})


class StaffAssignmentDetailView(APIView):

    access = {"DELETE": STAFF_EDIT}
    permission_classes = [AccessGate]

    def delete(self, request, staff_id, assignment_id):
        person = _open_person(request, staff_id)
        row = get_in_madrasa(TeachingAssignment.objects.active().filter(staff_appointment=person), request, assignment_id)
        reason = required_reason(request)
        with audit_context(reason=reason):
            assignments.end_assignment(person, row, actor=request.user, reason=reason)
        return _staff_answer(request, person.id)


class StaffEndEmploymentView(APIView):

    access = {"POST": STAFF_EDIT}
    permission_classes = [AccessGate]

    def post(self, request, staff_id):
        return success_response(data={})


class StaffUnlinkView(APIView):

    access = {"POST": STAFF_EDIT}
    permission_classes = [AccessGate]

    def post(self, request, staff_id):
        return success_response(data={})


class StaffTeacherSearchView(APIView):

    access = {"GET": STAFF_ADD}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


def _request_row(link: StaffLinkRequest) -> dict:
    return {
        "id": str(link.id),
        "status": link.status,
        "staff_appointment_id": str(link.staff_appointment_id),
        "staff_name": link.staff_appointment.display_name,
        "madrasa_name": link.tenant.name,
        "teacher_name": link.teacher_profile.full_name,
        "created_at": link.created_at.isoformat(),
    }


class StaffLinkRequestListCreateView(APIView):
    access = {"GET": STAFF_VIEW, "POST": STAFF_ADD}
    permission_classes = [AccessGate]

    def get(self, request):
        rows = StaffLinkRequest.objects.filter(tenant=request.tenant).select_related(
            "staff_appointment", "tenant", "teacher_profile"
        ).order_by("-created_at")[:50]
        return success_response(data={"results": [_request_row(r) for r in rows]})

    @transaction.atomic
    def post(self, request):
        return success_response(data={})


class StaffLinkRequestCancelView(APIView):
    access = {"POST": STAFF_ADD}
    permission_classes = [AccessGate]

    def post(self, request, request_id):
        link = get_in_madrasa(StaffLinkRequest.objects.select_related("staff_appointment", "tenant", "teacher_profile"), request, request_id)
        if link.status != StaffLinkRequest.Status.PENDING:
            return error_response("LINK_REQUEST_NOT_PENDING", "This request is no longer waiting.", status.HTTP_409_CONFLICT)
        with transaction.atomic():
            _cancel_link_request(link, request.user, request.tenant)
        return success_response(data=_request_row(link))


def _own_requests(request):
    profile = TeacherProfile.objects.filter(user=request.user).first()
    if profile is None:
        raise NotFound("Teacher profile not found.")
    qs = cross_madrasa(
        StaffLinkRequest, reason="own_link_requests", actor=request.user, route="teacher/link-requests/"
    ).filter(teacher_profile=profile).select_related("staff_appointment", "tenant", "teacher_profile")
    return profile, qs


class TeacherLinkRequestListView(APIView):
    access = {"GET": OwnRecordsOnly("link requests addressed to the caller's own teacher profile", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request):
        _, qs = _own_requests(request)
        rows = qs.filter(status=StaffLinkRequest.Status.PENDING).order_by("-created_at")
        return success_response(data={"results": [_request_row(r) for r in rows]})


class TeacherLinkRequestDecisionView(APIView):

    access = {"POST": OwnRecordsOnly("a link request addressed to the caller's own teacher profile", action_group="support")}
    permission_classes = [AccessGate]

    @transaction.atomic
    def post(self, request, request_id, action):
        return success_response(data={})
