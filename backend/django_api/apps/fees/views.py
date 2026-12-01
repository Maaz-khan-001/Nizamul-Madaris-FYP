from typing import Any
import uuid

from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.access.scope import ScopeFields, require_whole_madrasa
from apps.common.resolve import get_in_madrasa
from apps.common.responses import success_response
from apps.fees.models import FeeStructure
from apps.fees.serializers import (
    FeeAssignmentCreateSerializer,
    FeeBulkAssignmentCreateSerializer,
    FeeCollectionCreateSerializer,
    FeeCollectionVoidSerializer,
    FeeDiscountCreateSerializer,
    FeeDueRecordDetailSerializer,
    FeeInstallmentSerializer,
    FeeStructureCreateSerializer,
    FeeStructureSerializer,
)
from apps.fees.services import FeeService
from apps.common.pagination import paginated_list


FEES_VIEW = Requires("fees.view", module="fee_management", action_group="read")
FEES_MANAGE = Requires("fees.manage", module="fee_management", action_group="daily_work")
FEES_ISSUE = Requires("fees.issue_bills", module="fee_management", action_group="daily_work")
FEES_COLLECT = Requires("fees.collect", module="fee_management", action_group="daily_work")
FEES_COLLECT_OR_VIEW = Requires("fees.collect", "fees.view", module="fee_management", action_group="daily_work")
FEES_CORRECT = Requires("fees.correct", module="fee_management", action_group="daily_work")
FEES_RELIEF = Requires("fees.relief", module="fee_management", action_group="daily_work")

ENROLLMENT_FIELDS = ScopeFields(
    darja="darja_id", school_class="school_class_id", school_section="school_section_id", subject=None,
)


def _visible_due_records(request: Request) -> Any:
    return None


def _whole(request: Request, rule: Requires) -> None:
    require_whole_madrasa(request.access, *rule.codes)


class FeeBaseView(APIView):

    permission_classes = [AccessGate]


class FeeCollectionBaseView(FeeBaseView):
    """Fee collection base view."""


class FeeStructureListCreateView(FeeBaseView):

    access = {"GET": FEES_VIEW, "POST": FEES_MANAGE}

    def get(self, request: Request) -> Response:
        queryset = FeeStructure.objects.none()
        return paginated_list(request, queryset, serializer_class=FeeStructureSerializer)

    def post(self, request: Request) -> Response:
        serializer = FeeStructureCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeStructureDetailView(FeeBaseView):

    access = {"GET": FEES_VIEW, "PATCH": FEES_MANAGE}

    def get(self, request: Request, pk: uuid.UUID) -> Response:
        _whole(request, FEES_VIEW)
        structure = get_in_madrasa(
            FeeStructure.objects.prefetch_related("items"), request, pk,
            select_related=("darja", "school_class", "school_section", "created_by"),
        )
        return success_response(data=FeeStructureSerializer(structure).data)

    def patch(self, request: Request, pk: uuid.UUID) -> Response:
        serializer = FeeStructureSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeAssignmentCreateView(FeeBaseView):

    access = {"POST": FEES_ISSUE}

    def post(self, request: Request) -> Response:
        serializer = FeeAssignmentCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeBulkAssignmentCreateView(FeeBaseView):

    access = {"POST": FEES_ISSUE}

    def post(self, request: Request) -> Response:
        serializer = FeeBulkAssignmentCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeDueRecordListView(FeeCollectionBaseView):

    access = {"GET": FEES_COLLECT_OR_VIEW}

    def get(self, request: Request) -> Response:
        return success_response(data={})


class FeeDueRecordDetailView(FeeCollectionBaseView):

    access = {"GET": FEES_COLLECT_OR_VIEW}

    def get(self, request: Request, pk: uuid.UUID) -> Response:
        due_record = get_in_madrasa(
            _visible_due_records(request).prefetch_related("installments", "collections", "discounts"),
            request, pk,
            select_related=("tenant_student", "fee_assignment__fee_structure_item__fee_structure"),
        )
        return success_response(data=FeeDueRecordDetailSerializer(due_record).data)


class FeeInstallmentCreateView(FeeBaseView):

    access = {"POST": FEES_MANAGE}

    def post(self, request: Request, pk: uuid.UUID) -> Response:
        serializer = FeeInstallmentSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeCollectionCreateView(FeeCollectionBaseView):

    access = {"POST": FEES_COLLECT}

    def post(self, request: Request) -> Response:
        serializer = FeeCollectionCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeCollectionReceiptView(FeeCollectionBaseView):

    access = {"GET": FEES_COLLECT_OR_VIEW}

    def get(self, request: Request, pk: uuid.UUID) -> Response:
        return success_response(data={})


class FeeCollectionVoidView(FeeBaseView):

    access = {"POST": FEES_CORRECT}

    def post(self, request: Request, pk: uuid.UUID) -> Response:
        serializer = FeeCollectionVoidSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeDiscountApplyView(FeeBaseView):

    access = {"GET": FEES_VIEW, "POST": FEES_RELIEF}

    def get(self, request: Request) -> Response:
        return success_response(data={})

    def post(self, request: Request) -> Response:
        serializer = FeeDiscountCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FeeAnalyticsView(FeeBaseView):

    ALLOWED_PERIODS = {
        "this_month", "last_month", "this_quarter", "last_quarter", "this_year", "last_year", "last_30_days",
        "all_time",
    }
    access = {"GET": FEES_VIEW}

    def get(self, request: Request) -> Response:
        _whole(request, FEES_VIEW)
        period = request.query_params.get("period") or "this_month"
        if period not in self.ALLOWED_PERIODS:
            period = "this_month"
        analytics = FeeService.get_fee_analytics(
            tenant=request.tenant, period=period, track_type=request.query_params.get("track_type"),
        )
        return success_response(data=analytics)


class FeeProcessOverdueView(FeeBaseView):

    access = {"POST": FEES_MANAGE}

    def post(self, request: Request) -> Response:
        _whole(request, FEES_MANAGE)
        count = FeeService.process_overdue_and_late_fees(tenant=request.tenant)
        return success_response(
            data={"processed_count": count},
            message=f"Processed {count} overdue fee records.",
        )
