import logging

from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.responses import error_response, success_response
from apps.tenants.serializers import MadrasaProfileSerializer, MadrasaProfileUpdateSerializer
from apps.tenants.services import TenantProfileService

logger = logging.getLogger(__name__)


class TenantProfileView(APIView):

    access = {"GET": Requires("profile.view"), "PATCH": Requires("profile.edit")}
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        profile = TenantProfileService.get_profile(request.tenant)
        if profile is None:
            return error_response(
                code="profile_not_found",
                message="Profile not yet created.",
                http_status=status.HTTP_404_NOT_FOUND,
            )
        return success_response(data=MadrasaProfileSerializer(profile, context={"request": request}).data)

    def patch(self, request: Request) -> Response:
        serializer = MadrasaProfileUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TenantPendingProfileView(APIView):

    access = Requires("profile.edit")
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        return success_response(data={})


class TenantAnalyticsView(APIView):

    access = Requires("analytics.view")
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        return success_response(data={})
