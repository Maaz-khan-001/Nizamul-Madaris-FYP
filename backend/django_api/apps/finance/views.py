from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.access.scope import require_whole_madrasa
from apps.common.resolve import get_in_madrasa, get_reference
from apps.common.pagination import LookupPagination, paginated_list
from apps.common.parsers import parse_date
from apps.common.responses import error_response, success_response
from apps.finance.models import FinanceCategory, FinanceExpenseRecord
from apps.finance.serializers import (
    FinanceBudgetSerializer,
    FinanceCategorySerializer,
    FinanceDonorSerializer,
    FinanceExpenseCreateSerializer,
    FinanceExpenseRecordSerializer,
    FinanceIncomeCreateSerializer,
    RecordVoidSerializer,
)
from apps.finance.services import FinanceService


FINANCE_VIEW = Requires("finance.view", module="finance_module", action_group="read")
FINANCE_RECORD = Requires("finance.record", module="finance_module", action_group="daily_work")
FINANCE_CORRECT = Requires("finance.correct", module="finance_module", action_group="daily_work")
FINANCE_MANAGE = Requires("finance.manage", module="finance_module", action_group="daily_work")


def _whole(request: Request, rule: Requires) -> None:
    require_whole_madrasa(request.access, *rule.codes)


class FinanceBaseView(APIView):

    permission_classes = [AccessGate]


class FinanceCategoryListCreateView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW, "POST": FINANCE_MANAGE}

    def get(self, request: Request) -> Response:
        _whole(request, FINANCE_VIEW)
        kind = request.query_params.get("kind")
        track_type = request.query_params.get("track_type")
        categories = FinanceService.list_categories(request.tenant, kind=kind, track_type=track_type)
        return paginated_list(request, categories, serializer_class=FinanceCategorySerializer, pagination_class=LookupPagination)

    def post(self, request: Request) -> Response:
        serializer = FinanceCategorySerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceIncomeListCreateView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW, "POST": FINANCE_RECORD}

    def get(self, request: Request) -> Response:
        return success_response(data={})

    def post(self, request: Request) -> Response:
        serializer = FinanceIncomeCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceIncomeVoidView(FinanceBaseView):

    access = {"POST": FINANCE_CORRECT}

    def post(self, request: Request, pk: str) -> Response:
        serializer = RecordVoidSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceExpenseListCreateView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW, "POST": FINANCE_RECORD}

    def get(self, request: Request) -> Response:
        return success_response(data={})

    def post(self, request: Request) -> Response:
        serializer = FinanceExpenseCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceExpenseDetailView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW}

    def get(self, request: Request, pk) -> Response:
        _whole(request, FINANCE_VIEW)
        record = get_in_madrasa(
            FinanceExpenseRecord, request, pk, select_related=("category", "recorded_by", "approved_by")
        )
        return success_response(data=FinanceExpenseRecordSerializer(record).data)


class FinanceExpenseVoidView(FinanceBaseView):

    access = {"POST": FINANCE_CORRECT}

    def post(self, request: Request, pk: str) -> Response:
        serializer = RecordVoidSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceDonorListCreateView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW, "POST": FINANCE_RECORD}

    def get(self, request: Request) -> Response:
        _whole(request, FINANCE_VIEW)
        search = request.query_params.get("search")
        donation_type = request.query_params.get("donation_type")

        donors = FinanceService.list_donors(
            tenant=request.tenant,
            search=search,
            donation_type=donation_type,
        )
        return success_response(data=FinanceDonorSerializer(donors, many=True).data)

    def post(self, request: Request) -> Response:
        serializer = FinanceDonorSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceDonorDetailView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW, "PATCH": FINANCE_RECORD}

    def get(self, request: Request, pk: str) -> Response:
        return success_response(data={})

    def patch(self, request: Request, pk: str) -> Response:
        serializer = FinanceDonorSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceBudgetListCreateView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW, "POST": FINANCE_MANAGE}

    def get(self, request: Request) -> Response:
        return success_response(data={})

    def post(self, request: Request) -> Response:
        serializer = FinanceBudgetSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceBudgetDetailView(FinanceBaseView):

    access = {"PATCH": FINANCE_MANAGE}

    def patch(self, request: Request, pk: str) -> Response:
        serializer = FinanceBudgetSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FinanceDashboardView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW}

    def get(self, request: Request) -> Response:
        _whole(request, FINANCE_VIEW)
        params = request.query_params
        metrics = FinanceService.get_dashboard_metrics(
            tenant=request.tenant,
            month=params.get("month"),
            track_type=params.get("track_type"),
            period=params.get("period"),
            date_from=parse_date(params.get("date_from"), "date_from"),
            date_to=parse_date(params.get("date_to"), "date_to"),
        )
        return success_response(data=metrics)


class FinanceCategoryDetailView(FinanceBaseView):

    access = {"PATCH": FINANCE_MANAGE}

    def patch(self, request: Request, pk: str) -> Response:
        _whole(request, FINANCE_MANAGE)
        category = get_reference(FinanceCategory, request, pk, active_only=False)
        FinanceService.update_category(
            request.tenant, request.user, category,
            name=request.data.get("name"), active=request.data.get("active"),
        )
        return success_response(data=FinanceCategorySerializer(category).data, message="Category updated.")


class FinanceIncomeSummaryView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW}

    def get(self, request: Request) -> Response:
        _whole(request, FINANCE_VIEW)
        params = request.query_params
        return success_response(data=FinanceService.income_summary(
            request.tenant,
            track_type=params.get("track_type"),
            period=params.get("period"),
            month=params.get("month"),
            date_from=parse_date(params.get("date_from"), "date_from"),
            date_to=parse_date(params.get("date_to"), "date_to"),
            source=params.get("source", "all"),
        ))


class FinancePeriodListCloseView(FinanceBaseView):

    access = {"GET": FINANCE_VIEW, "POST": FINANCE_MANAGE}

    def get(self, request: Request) -> Response:
        _whole(request, FINANCE_VIEW)
        return paginated_list(request, FinanceService.list_closed_periods(request.tenant), pagination_class=LookupPagination)

    def post(self, request: Request) -> Response:
        _whole(request, FINANCE_MANAGE)
        month = request.data.get("month")
        if not month:
            return error_response(code="VALIDATION_ERROR", message="month is required.",
                                  http_status=status.HTTP_400_BAD_REQUEST)
        row = FinanceService.close_period(request.tenant, request.user, str(month), str(request.data.get("note") or ""))
        return success_response(
            data={"month": f"{row.month:%Y-%m}"}, message="Month closed.", http_status=status.HTTP_201_CREATED,
        )
