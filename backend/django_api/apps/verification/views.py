import logging

from django.db import transaction
from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.pagination import paginated_list
from apps.common.resolve import cross_madrasa
from apps.common.responses import success_response
from apps.verification.models import ReviewCase

logger = logging.getLogger(__name__)


REGISTRATIONS_VIEW = Requires("platform.registrations.view", module="core", action_group="read")
REGISTRATIONS_DECIDE = Requires("platform.registrations.decide", module="core", action_group="support")


def _serialize_registration_case(case: ReviewCase, *, include_payload: bool = True) -> dict:
    return {}


def _registration_cases(request: Request):
    return cross_madrasa(ReviewCase, reason="platform_admin", actor=request.user, route="admin/registrations").filter(
        case_type=ReviewCase.CaseType.REGISTRATION,
        created_by__email_verified_at__isnull=False,
    )


class AdminRegistrationListView(APIView):

    access = {"GET": REGISTRATIONS_VIEW}
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        qs = _registration_cases(request).order_by("-created_at")

        state = request.query_params.get("status")
        if state:
            qs = qs.filter(status=state)

        subject_type = request.query_params.get("subject_type")
        if subject_type:
            qs = qs.filter(subject_type=subject_type)

        return paginated_list(request, qs, serialize=lambda c: _serialize_registration_case(c, include_payload=True))


class AdminRegistrationDetailView(APIView):

    access = {"GET": REGISTRATIONS_VIEW}
    permission_classes = [AccessGate]

    def get(self, request: Request, case_id: str) -> Response:
        return success_response(data={})


class AdminRegistrationDecisionView(APIView):

    access = {"POST": REGISTRATIONS_DECIDE}
    permission_classes = [AccessGate]

    @transaction.atomic
    def post(self, request: Request, case_id: str) -> Response:
        return success_response(data={})


class AdminRegistrationAssignView(APIView):

    access = {"POST": REGISTRATIONS_DECIDE}
    permission_classes = [AccessGate]

    def post(self, request: Request, case_id: str) -> Response:
        return success_response(data={})


class AdminRegistrationUnassignView(APIView):

    access = {"POST": REGISTRATIONS_DECIDE}
    permission_classes = [AccessGate]

    def post(self, request: Request, case_id: str) -> Response:
        return success_response(data={})


class AdminRegistrationCommentsView(APIView):

    access = {"GET": REGISTRATIONS_VIEW, "POST": REGISTRATIONS_DECIDE}
    permission_classes = [AccessGate]

    def get(self, request: Request, case_id: str) -> Response:
        return success_response(data={})

    def post(self, request: Request, case_id: str) -> Response:
        return success_response(data={})


class AdminRegistrationBulkRejectView(APIView):

    access = {"POST": REGISTRATIONS_DECIDE}
    permission_classes = [AccessGate]

    def post(self, request: Request) -> Response:
        return success_response(data={})


class AdminProfileChangeListView(APIView):

    access = {"GET": REGISTRATIONS_VIEW}
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        qs = cross_madrasa(
            ReviewCase, reason="platform_admin", actor=request.user, route="admin/profile-changes"
        ).filter(case_type=ReviewCase.CaseType.PROFILE_CHANGE).order_by("-created_at")
        return paginated_list(request, qs, serialize=lambda case: _serialize_registration_case(case, include_payload=True))


class AdminProfileChangeDecisionView(APIView):

    access = {"POST": REGISTRATIONS_DECIDE}
    permission_classes = [AccessGate]

    def post(self, request: Request, version_id: str) -> Response:
        return success_response(data={})
