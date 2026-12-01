from __future__ import annotations

from rest_framework.request import Request
from rest_framework.views import APIView

from apps.admin_ops.serializers import (
    BillingAdjustmentSerializer,
    ContentDecisionSerializer,
    CredentialDecisionSerializer,
    ReferenceMutationSerializer,
    SubscriptionOverrideSerializer,
    UserStatusSerializer,
)
from apps.admin_ops.services import (
    ReferenceAdminService,
    SubscriptionAdminService,
    platform_analytics,
    require_platform_role,
)
from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.resolve import cross_madrasa
from apps.common.exceptions import NotFoundError
from apps.common.pagination import paginated_list
from apps.common.responses import success_response


def _paginate(request: Request, queryset, serializer):
    return paginated_list(request, queryset, serialize=serializer)


class AdminContentReportListView(APIView):
    access = Requires("platform.moderation.view")
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data={})


class AdminContentReportDecisionView(APIView):
    access = {"POST": Requires("platform.moderation.act")}
    permission_classes = [AccessGate]

    def post(self, request: Request, case_id):
        serializer = ContentDecisionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AdminTeacherCredentialListView(APIView):
    access = Requires("platform.credentials.view")
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data={})


class AdminTeacherCredentialDecisionView(APIView):
    access = {"POST": Requires("platform.credentials.decide")}
    permission_classes = [AccessGate]

    def post(self, request: Request, credential_id):
        serializer = CredentialDecisionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AdminUserListView(APIView):
    access = Requires("platform.users.view")
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data={})


class AdminUserStatusView(APIView):
    access = {"PATCH": Requires("platform.users.manage")}
    permission_classes = [AccessGate]

    def patch(self, request: Request, user_id):
        serializer = UserStatusSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AdminReferenceCreateView(APIView):
    access = {"POST": Requires("platform.reference.manage")}
    permission_classes = [AccessGate]

    def post(self, request: Request, ref_type: str):
        serializer = ReferenceMutationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        row = ReferenceAdminService.create(
            ref_type=ref_type,
            data=serializer.validated_data,
            actor=request.user,
            request=request,
        )
        from apps.references.views import _serialize_row

        return success_response(data=_serialize_row(ref_type, row), http_status=201)


class AdminReferenceUpdateView(APIView):
    access = {"PATCH": Requires("platform.reference.manage")}
    permission_classes = [AccessGate]

    def patch(self, request: Request, ref_type: str, row_id):
        serializer = ReferenceMutationSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AdminPlatformAnalyticsView(APIView):
    access = Requires("platform.billing.view")
    permission_classes = [AccessGate]

    def get(self, request: Request):
        require_platform_role(
            request.user,
            {"super_admin"},
        )
        return success_response(data=platform_analytics())


class AdminAuditLogView(APIView):
    access = Requires("platform.audit.view")
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data={})


class AdminSubscriptionListView(APIView):
    access = Requires("platform.billing.view")
    permission_classes = [AccessGate]

    def get(self, request: Request):
        require_platform_role(request.user, SubscriptionAdminService.READ_ROLES)
        from apps.subscriptions.models import Subscription

        qs = Subscription.objects.select_related("plan_version__plan").prefetch_related("billing_snapshots").order_by("-created_at")
        subject_type = request.query_params.get("subject_type")
        if subject_type:
            qs = qs.filter(subject_type=subject_type)
        subscription_status = request.query_params.get("status")
        if subscription_status:
            qs = qs.filter(status=subscription_status)
        return _paginate(request, qs, SubscriptionAdminService.serialize)


class AdminSubscriptionOverrideView(APIView):
    access = {"POST": Requires("platform.billing.override")}
    permission_classes = [AccessGate]

    def post(self, request: Request, subscription_id):
        serializer = SubscriptionOverrideSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AdminBillingSnapshotAdjustmentView(APIView):
    access = {"POST": Requires("platform.billing.manage")}
    permission_classes = [AccessGate]

    def post(self, request: Request, tenant_id):
        serializer = BillingAdjustmentSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        snapshot = SubscriptionAdminService.adjust_snapshot(
            tenant_id=tenant_id,
            actor=request.user,
            amount=serializer.validated_data["manual_adjustment_pkr"],
            reason=serializer.validated_data["manual_adjustment_reason"],
            request=request,
        )
        return success_response(data=SubscriptionAdminService.serialize_snapshot(snapshot))


class AdminBillingSnapshotDetailView(APIView):
    access = Requires("platform.billing.view")
    permission_classes = [AccessGate]

    def get(self, request: Request, snapshot_id):
        snapshot = SubscriptionAdminService.get_snapshot(
            snapshot_id=snapshot_id,
            actor=request.user,
        )
        return success_response(data=SubscriptionAdminService.serialize_snapshot(snapshot))


class AdminTenantModulesView(APIView):

    access = {"GET": Requires("platform.billing.view"), "PATCH": Requires("platform.billing.manage")}
    permission_classes = [AccessGate]

    @staticmethod
    def _tenant(request: Request, tenant_id):
        from apps.tenants.models import Tenant

        tenant = cross_madrasa(Tenant, reason="platform_admin", actor=request.user).filter(id=tenant_id).first()
        if tenant is None:
            raise NotFoundError()
        return tenant

    @staticmethod
    def _payload(tenant) -> dict:
        return {}

    def get(self, request: Request, tenant_id):
        return success_response(data=self._payload(self._tenant(request, tenant_id)))

    def patch(self, request: Request, tenant_id):
        return success_response(data={})
