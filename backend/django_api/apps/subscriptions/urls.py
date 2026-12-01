from django.urls import path

from apps.subscriptions.views import (
    PaymentAttemptConfirmView,
    PaymentAttemptStatusView, PaymentMethodsView,
    SafepayWebhookView, TenantInvoiceListView, TenantInvoiceReceiptView,
    TenantSubscriptionPayView, TenantSubscriptionView,
)

urlpatterns = [
    path("tenant/subscription/", TenantSubscriptionView.as_view(), name="tenant-subscription"),
    path("tenant/subscription/pay/", TenantSubscriptionPayView.as_view(), name="tenant-subscription-pay"),
    path("tenant/billing/invoices/", TenantInvoiceListView.as_view(), name="tenant-billing-invoices"),
    path("tenant/billing/invoices/<uuid:invoice_id>/receipt/", TenantInvoiceReceiptView.as_view(), name="tenant-billing-receipt"),
    path("subscriptions/confirm-attempt/", PaymentAttemptConfirmView.as_view(), name="payment-attempt-confirm"),
    path("subscriptions/payment-attempts/<uuid:attempt_id>/status/", PaymentAttemptStatusView.as_view(), name="payment-attempt-status"),
    path("webhooks/safepay/", SafepayWebhookView.as_view(), name="safepay-webhook"),
    path("subscriptions/payment-methods/", PaymentMethodsView.as_view(), name="payment-methods"),
]
