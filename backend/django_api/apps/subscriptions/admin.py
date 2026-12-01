from django.contrib import admin

from apps.subscriptions.models import (
    AccountFreezeLog, BillingInvoice, BillingPlan, BillingPlanVersion,
    BillingSnapshot, Coupon, CouponRedemption, EntitlementCode,
    EntitlementGrant, GatewayWebhookEvent, InvoiceLineItem,
    PaymentAttempt, PaymentTransaction, Subscription,
)


from apps.common.admin import NoDeleteAdmin, NoDeleteAdminMixin

admin.site.register([
    BillingPlan, BillingPlanVersion,
    EntitlementCode, EntitlementGrant, AccountFreezeLog,
    Coupon, CouponRedemption,
])
admin.site.register([Subscription, BillingSnapshot, BillingInvoice, InvoiceLineItem, PaymentAttempt], NoDeleteAdmin)


class ReadOnlyAdminMixin:

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


class FlaggedForReviewFilter(admin.SimpleListFilter):

    title = "payment review"
    parameter_name = "review"

    def lookups(self, request, model_admin):
        return [
            ("flagged", "Flagged: excess / duplicate payment, not yet refunded"),
            ("refunded", "Flagged and already refunded"),
        ]

    def queryset(self, request, queryset):
        if self.value() in {"flagged", "refunded"}:
            refunded_ids = [
                gid[len("refund:"):] for gid in PaymentTransaction.objects.filter(
                    status=PaymentTransaction.Status.REFUNDED, gateway_transaction_id__startswith="refund:",
                ).values_list("gateway_transaction_id", flat=True)
            ]
            flagged = queryset.filter(gateway_response_json__has_key="_review")
            if self.value() == "flagged":
                return flagged.exclude(gateway_transaction_id__in=refunded_ids)
            return flagged.filter(gateway_transaction_id__in=refunded_ids)
        return queryset


@admin.register(PaymentTransaction)
class PaymentTransactionAdmin(ReadOnlyAdminMixin, NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("gateway_transaction_id", "payment_attempt", "amount", "currency", "status", "flagged", "processed_at")
    list_filter = (FlaggedForReviewFilter, "status")
    search_fields = ("gateway_transaction_id",)

    @admin.display(boolean=True, description="Flagged for review")
    def flagged(self, obj):
        return bool((obj.gateway_response_json or {}).get("_review"))


@admin.register(GatewayWebhookEvent)
class GatewayWebhookEventAdmin(ReadOnlyAdminMixin, NoDeleteAdminMixin, admin.ModelAdmin):

    list_display = ("event_id", "event_type", "status", "received_at", "processed_at", "short_error")
    list_filter = ("status", "event_type")
    search_fields = ("event_id", "error_message")

    @admin.display(description="Note")
    def short_error(self, obj):
        return (obj.error_message or "")[:90]
