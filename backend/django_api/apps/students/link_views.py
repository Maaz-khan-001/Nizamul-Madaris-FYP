from __future__ import annotations

import logging

from django.db import transaction
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly, Requires
from apps.common.access.engine import AccessGate
from apps.common.resolve import cross_madrasa, get_in_madrasa
from apps.common.responses import success_response
from apps.students.models import StudentLinkRequest, TenantStudent

logger = logging.getLogger(__name__)

SEARCH_LIMIT = 5
SEARCH_PER_MINUTE = 30
MIN_QUERY = 3
CONTACT_SEARCHES_PER_DAY = 20

LINK_STUDENTS = Requires("students.edit", module="core", action_group="daily_work")
SEE_STUDENTS = Requires("students.view_full", "students.edit", module="core", action_group="read")


def _row(link: StudentLinkRequest) -> dict:
    return {}


class StudentAccountSearchView(APIView):

    access = {"GET": LINK_STUDENTS}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class StudentLinkRequestListCreateView(APIView):

    access = {"GET": SEE_STUDENTS, "POST": LINK_STUDENTS}
    permission_classes = [AccessGate]

    def get(self, request, student_id):
        student = get_in_madrasa(TenantStudent, request, student_id)
        rows = StudentLinkRequest.objects.filter(tenant=request.tenant, tenant_student=student).select_related(
            "tenant_student", "tenant", "account"
        ).order_by("-created_at")[:20]
        return success_response(data={"results": [_row(r) for r in rows]})

    @transaction.atomic
    def post(self, request, student_id):
        return success_response(data={})


class StudentLinkRequestCancelView(APIView):
    access = {"POST": LINK_STUDENTS}
    permission_classes = [AccessGate]

    def post(self, request, request_id):
        return success_response(data={})


def _own_requests(request):
    return cross_madrasa(
        StudentLinkRequest, reason="own_student_link_requests", actor=request.user, route="students/my-link-requests/"
    ).filter(account=request.user).select_related("tenant_student", "tenant", "account")


class MyStudentLinkRequestListView(APIView):
    access = {"GET": OwnRecordsOnly("link requests addressed to the caller's own account", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request):
        rows = _own_requests(request).filter(status=StudentLinkRequest.Status.PENDING).order_by("-created_at")
        return success_response(data={"results": [_row(r) for r in rows]})


class MyStudentLinkRequestDecisionView(APIView):

    access = {"POST": OwnRecordsOnly("a link request addressed to the caller's own account", action_group="support")}
    permission_classes = [AccessGate]

    @transaction.atomic
    def post(self, request, request_id, action):
        return success_response(data={})
