import logging


from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly, Requires
from apps.common.access.engine import AccessGate
from apps.common.reasons import required_reason
from apps.common.pagination import LookupPagination, paginated_list
from apps.common.resolve import get_in_madrasa
from apps.common.responses import error_response, success_response
from apps.membership.models import TenantMembership, TenantPermissionOverride
from apps.membership.serializers import (
    AssignRoleSerializer,
    CreatePermissionOverrideSerializer,
    InviteMemberSerializer,
    TenantMemberListSerializer,
    TenantPermissionOverrideSerializer,
)
from apps.membership.role_matrix import build_matrix
from apps.membership.services import MembershipService, PermissionOverrideService

logger = logging.getLogger(__name__)


OWNER_ONLY = Requires("people.assign")


def _get_membership_or_404(request: Request, membership_id: str) -> TenantMembership:
    return get_in_madrasa(TenantMembership, request, membership_id)


class MemberListView(APIView):

    access = {"GET": OWNER_ONLY, "POST": OWNER_ONLY}
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        members = MembershipService.list_members(request.tenant)
        return paginated_list(request, members, serializer_class=TenantMemberListSerializer, pagination_class=LookupPagination)

    def post(self, request: Request) -> Response:
        serializer = InviteMemberSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class MemberRoleView(APIView):

    access = {"PATCH": OWNER_ONLY}
    permission_classes = [AccessGate]

    def patch(self, request: Request, membership_id: str) -> Response:
        serializer = AssignRoleSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class MemberTransferOwnershipView(APIView):

    access = {"POST": OWNER_ONLY}
    permission_classes = [AccessGate]

    def post(self, request: Request, membership_id: str) -> Response:
        serializer = TenantMemberListSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class RoleMatrixView(APIView):

    access = {"GET": OWNER_ONLY}
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        return success_response(data=build_matrix(str(request.tenant.institution_type)))


class MemberDetailView(APIView):

    access = {"DELETE": OWNER_ONLY}
    permission_classes = [AccessGate]

    def delete(self, request: Request, membership_id: str) -> Response:
        membership = _get_membership_or_404(request, membership_id)
        reason = required_reason(request)
        try:
            MembershipService.revoke_membership(membership, revoked_by=request.user, reason=reason)
        except ValueError as exc:
            return error_response(code="revoke_failed", message=str(exc), http_status=status.HTTP_400_BAD_REQUEST)
        return success_response(data={"id": str(membership.id)}, message="Membership revoked.")


class PermissionOverrideListView(APIView):

    access = {"GET": OWNER_ONLY, "POST": OWNER_ONLY}
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        overrides = PermissionOverrideService.list_overrides(request.tenant)
        return paginated_list(
            request, overrides, serializer_class=TenantPermissionOverrideSerializer, pagination_class=LookupPagination
        )

    def post(self, request: Request) -> Response:
        serializer = CreatePermissionOverrideSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class PermissionOverrideDetailView(APIView):

    access = {"DELETE": OWNER_ONLY}
    permission_classes = [AccessGate]

    def delete(self, request: Request, override_id: str) -> Response:
        override = get_in_madrasa(TenantPermissionOverride, request, override_id)
        PermissionOverrideService.revoke_override(override, revoked_by=request.user, reason=required_reason(request))
        return success_response(data={"id": str(override.id)}, message="Override revoked.")


class EffectivePermissionsView(APIView):

    access = {"GET": OWNER_ONLY}
    permission_classes = [AccessGate]

    def get(self, request: Request, membership_id: str) -> Response:
        return success_response(data={})


def engine_permission_answer(access) -> dict:
    return {}


class MyEffectivePermissionsView(APIView):

    access = OwnRecordsOnly(
        "the caller's own permissions in the chosen madrasa; the view reads only the caller's own membership"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request) -> Response:
        return success_response(data={})
