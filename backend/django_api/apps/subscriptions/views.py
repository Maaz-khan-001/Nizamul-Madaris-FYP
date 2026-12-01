from __future__ import annotations

import logging
import re


from django.http import Http404, HttpRequest, HttpResponse
from django.views.decorators.http import require_GET
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.permissions import (
    HasTenantMembership, IsOwnerAdmin,
    IsTenantRoleFactory, ROLE_FINANCE_MANAGER, ROLE_OWNER_ADMIN,
)
from apps.common.pagination import paginated_list
from apps.common.responses import success_response
from apps.subscriptions.models import BillingInvoice
from apps.subscriptions.serializers import (
    BillingInvoiceSerializer, BillingSnapshotSerializer, PaymentStartSerializer,
    SubscriptionSerializer,
)
from apps.subscriptions.services import (
    available_payment_methods,
    current_tenant_subscription,
    tenant_billing_preview,
)

logger = logging.getLogger(__name__)

RECEIPT_TOKEN_MAX_AGE = 300


class TenantSubscriptionView(APIView):

    access = Requires("billing.view", module="core", action_group="read")

    def get(self, request: Request):
        subscription = current_tenant_subscription(request.tenant)
        snapshot = subscription.billing_snapshots.order_by("-snapshot_date", "-created_at").first()
        preview = tenant_billing_preview(request.tenant)
        return success_response(data={
            **SubscriptionSerializer(subscription).data,
            "upcoming_fee": f'{preview["final_fee"]:.2f}',
            "last_snapshot": BillingSnapshotSerializer(snapshot).data if snapshot else None,
            "upcoming_billing_preview": preview,
        })


class TenantSubscriptionPayView(APIView):
    permission_classes = [IsAuthenticated, HasTenantMembership, IsOwnerAdmin]

    def post(self, request: Request):
        serializer = PaymentStartSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TenantInvoiceListView(APIView):
    permission_classes = [
        IsAuthenticated,
        HasTenantMembership,
        IsTenantRoleFactory(ROLE_OWNER_ADMIN, ROLE_FINANCE_MANAGER),
    ]

    def get(self, request: Request):
        queryset = BillingInvoice.objects.filter(
            subject_type=BillingInvoice.SubjectType.TENANT,
            subject_id=request.tenant.id,
        ).prefetch_related("line_items")
        return paginated_list(request, queryset, serializer_class=BillingInvoiceSerializer)


class TenantInvoiceReceiptView(APIView):
    permission_classes = [AllowAny]

    def get(self, request: Request, invoice_id):
        return success_response(data={})


class PaymentAttemptConfirmView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request: Request):
        return success_response(data={})


class PaymentAttemptStatusView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request: Request, attempt_id):
        return success_response(data={})


class SafepayWebhookView(APIView):

    authentication_classes = []
    permission_classes = [AllowAny]

    def post(self, request: Request):
        return success_response(data={})


_RETURN_PAGES = {
    "success": {
        "title": "Thank you", "body": "Your payment is being confirmed by Safepay. You can close this page and "
        "return to the app; your account updates automatically once the payment is confirmed.",
        "title_ur": "شکریہ", "body_ur": "سیف پے آپ کی ادائیگی کی تصدیق کر رہا ہے۔ آپ یہ صفحہ بند کر کے ایپ پر واپس جا "
        "سکتے ہیں۔ تصدیق ہوتے ہی آپ کا اکاؤنٹ خود بخود اپ ڈیٹ ہو جائے گا۔",
    },
    "cancel": {
        "title": "Payment not completed", "body": "The payment was cancelled. If it was not completed you can "
        "try again from the app.",
        "title_ur": "ادائیگی مکمل نہیں ہوئی", "body_ur": "ادائیگی منسوخ کر دی گئی۔ اگر ادائیگی مکمل نہیں ہوئی تو آپ "
        "ایپ سے دوبارہ کوشش کر سکتے ہیں۔",
    },
}


@require_GET
def payment_return_page(request: HttpRequest, result: str) -> HttpResponse:
    page = _RETURN_PAGES.get(result)
    if page is None:
        raise Http404()
    return _render_result_page(page)


def _render_result_page(page: dict, status_code: int = 200) -> HttpResponse:
    return None


_ORDER_ID_RE = re.compile(r"^[A-Za-z0-9_-]{1,40}$")


class PaymentMethodsView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request: Request):
        return success_response(data={"methods": available_payment_methods()})
