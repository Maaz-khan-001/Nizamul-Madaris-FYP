from rest_framework import serializers

from apps.subscriptions.models import BillingInvoice, BillingSnapshot, InvoiceLineItem, Subscription


class BillingSnapshotSerializer(serializers.ModelSerializer):
    final_fee = serializers.DecimalField(max_digits=12, decimal_places=2, read_only=True)

    class Meta:
        model = BillingSnapshot
        fields = (
            "id", "snapshot_date", "active_student_count", "institution_type",
            "school_fee_enabled", "multiplier", "base_rate_pkr", "days_in_cycle",
            "computed_monthly_fee", "manual_adjustment_pkr",
            "manual_adjustment_reason", "final_fee", "created_at",
        )


class InvoiceLineItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = InvoiceLineItem
        fields = ("id", "description", "quantity", "unit_price", "amount", "created_at")


class BillingInvoiceSerializer(serializers.ModelSerializer):
    line_items = InvoiceLineItemSerializer(many=True, read_only=True)

    class Meta:
        model = BillingInvoice
        fields = (
            "id", "invoice_number", "invoice_type", "period_start", "period_end",
            "amount_due", "amount_paid", "currency", "status", "issued_at", "due_at",
            "paid_at", "created_at", "line_items",
        )


class SubscriptionSerializer(serializers.ModelSerializer):
    plan_code = serializers.CharField(source="plan_version.plan.code", read_only=True)
    plan_name = serializers.CharField(source="plan_version.plan.name", read_only=True)

    class Meta:
        model = Subscription
        fields = (
            "id", "subject_type", "status", "plan_code", "plan_name",
            "trial_started_at", "trial_ends_at", "current_period_start",
            "current_period_end", "next_billing_at", "cancelled_at", "created_at", "updated_at",
        )


class PaymentStartSerializer(serializers.Serializer):
    payment_method = serializers.ChoiceField(
        choices=("safepay", "card", "bank_transfer")
    )
