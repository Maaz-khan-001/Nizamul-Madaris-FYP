from __future__ import annotations

import uuid

from django.conf import settings
from django.db import models

from apps.common.tenant_links import TypedLinkMixin

SUBJECT_KINDS = {"tenant": "subject_tenant", "user": "subject_user"}
SUBJECT_LINKS = {"subject_id": ("subject_type", SUBJECT_KINDS)}


class BillingPlan(models.Model):
    class AccountType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        STUDENT = "student", "Student"
        TEACHER = "teacher", "Teacher"
        ANY = "any", "Any"

    class PlanType(models.TextChoices):
        SUBSCRIPTION_MONTHLY = "subscription_monthly", "Monthly Subscription"
        SUBSCRIPTION_YEARLY = "subscription_yearly", "Yearly Subscription"
        TRIAL = "trial", "Trial"
        INSTITUTIONAL = "institutional", "Institutional"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    code = models.CharField(max_length=100, unique=True)
    name = models.CharField(max_length=255)
    account_type = models.CharField(max_length=20, choices=AccountType.choices)
    plan_type = models.CharField(max_length=30, choices=PlanType.choices)
    active = models.BooleanField(default=True, db_index=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "billing_plans"

    def __str__(self) -> str:
        return self.name


class BillingPlanVersion(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    plan = models.ForeignKey(BillingPlan, on_delete=models.PROTECT, related_name="versions")
    version_number = models.PositiveIntegerField()
    pricing_json = models.JSONField(default=dict)
    entitlement_rules_json = models.JSONField(default=dict)
    effective_from = models.DateTimeField()
    effective_to = models.DateTimeField(null=True, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="created_billing_plan_versions",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "billing_plan_versions"
        ordering = ["plan_id", "-version_number"]


class Subscription(TypedLinkMixin, models.Model):
    TYPED_LINKS = SUBJECT_LINKS

    class SubjectType(models.TextChoices):
        TENANT = "tenant", "Tenant"
        USER = "user", "User"

    class Status(models.TextChoices):
        TRIAL = "trial", "Trial"
        ACTIVE = "active", "Active"
        GRACE_PERIOD = "grace_period", "Grace Period"
        SUSPENDED = "suspended", "Suspended"
        INACTIVE = "inactive", "Inactive"
        FROZEN = "frozen", "Frozen"
        CANCELLED = "cancelled", "Cancelled"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    subject_type = models.CharField(max_length=10, choices=SubjectType.choices, db_index=True)
    subject_id = models.UUIDField(db_index=True)
    subject_tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    subject_user = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    plan_version = models.ForeignKey(
        BillingPlanVersion,
        on_delete=models.PROTECT,
        related_name="subscriptions",
    )
    status = models.CharField(max_length=20, choices=Status.choices, db_index=True)
    trial_started_at = models.DateTimeField(null=True, blank=True)
    trial_ends_at = models.DateTimeField(null=True, blank=True)
    current_period_start = models.DateTimeField(null=True, blank=True)
    current_period_end = models.DateTimeField(null=True, blank=True)
    next_billing_at = models.DateTimeField(null=True, blank=True)
    cancelled_at = models.DateTimeField(null=True, blank=True)
    cancel_reason = models.TextField(blank=True, default="")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "subscriptions"
        indexes = [
            models.Index(fields=["status", "next_billing_at"]),
        ]


class BillingSnapshot(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="billing_snapshots")
    subscription = models.ForeignKey(Subscription, on_delete=models.PROTECT, related_name="billing_snapshots")
    snapshot_date = models.DateField()
    active_student_count = models.PositiveIntegerField()
    institution_type = models.CharField(max_length=20)
    school_fee_enabled = models.BooleanField(default=False)
    multiplier = models.DecimalField(max_digits=4, decimal_places=2)
    base_rate_pkr = models.DecimalField(max_digits=8, decimal_places=2, default=1)
    days_in_cycle = models.PositiveSmallIntegerField(default=30)
    computed_monthly_fee = models.DecimalField(max_digits=12, decimal_places=2)
    manual_adjustment_pkr = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    manual_adjustment_reason = models.TextField(blank=True, default="")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "billing_snapshots"
        ordering = ["-snapshot_date", "-created_at"]

    @property
    def final_fee(self):
        return self.computed_monthly_fee + self.manual_adjustment_pkr


class BillingInvoice(TypedLinkMixin, models.Model):
    TYPED_LINKS = SUBJECT_LINKS

    class SubjectType(models.TextChoices):
        TENANT = "tenant", "Tenant"
        USER = "user", "User"

    class InvoiceType(models.TextChoices):
        SUBSCRIPTION = "subscription", "Subscription"
        ADJUSTMENT = "adjustment", "Adjustment"
        CREDIT = "credit", "Credit"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        ISSUED = "issued", "Issued"
        PAID = "paid", "Paid"
        VOID = "void", "Void"
        UNCOLLECTIBLE = "uncollectible", "Uncollectible"
        PARTIALLY_PAID = "partially_paid", "Partially Paid"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    subject_type = models.CharField(max_length=10, choices=SubjectType.choices, db_index=True)
    subject_id = models.UUIDField(db_index=True)
    subject_tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    subject_user = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    subscription = models.ForeignKey(Subscription, on_delete=models.PROTECT, related_name="invoices")
    billing_snapshot = models.ForeignKey(
        BillingSnapshot, null=True, blank=True, on_delete=models.PROTECT, related_name="invoices"
    )
    invoice_number = models.CharField(max_length=50, unique=True)
    invoice_type = models.CharField(max_length=30, choices=InvoiceType.choices)
    period_start = models.DateField(null=True, blank=True)
    period_end = models.DateField(null=True, blank=True)
    amount_due = models.DecimalField(max_digits=12, decimal_places=2)
    amount_paid = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    currency = models.CharField(max_length=5, default="PKR")
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.DRAFT, db_index=True)
    issued_at = models.DateTimeField(null=True, blank=True)
    due_at = models.DateTimeField(null=True, blank=True)
    paid_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "billing_invoices"
        indexes = [
            models.Index(fields=["subject_type", "subject_id", "status"]),
            models.Index(fields=["status", "due_at"]),
        ]
        ordering = ["-created_at"]

    def save(self, *args, **kwargs):
        return super().save(*args, **kwargs)


class InvoiceLineItem(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    invoice = models.ForeignKey(BillingInvoice, on_delete=models.PROTECT, related_name="line_items")
    description = models.CharField(max_length=255)
    quantity = models.DecimalField(max_digits=8, decimal_places=2, default=1)
    unit_price = models.DecimalField(max_digits=12, decimal_places=2)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "invoice_line_items"


class PaymentAttempt(TypedLinkMixin, models.Model):
    TYPED_LINKS = SUBJECT_LINKS

    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        SUCCEEDED = "succeeded", "Succeeded"
        FAILED = "failed", "Failed"
        CANCELLED = "cancelled", "Cancelled"
        TIMED_OUT = "timed_out", "Timed Out"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    invoice = models.ForeignKey(BillingInvoice, on_delete=models.PROTECT, related_name="payment_attempts")
    subject_type = models.CharField(max_length=10, choices=BillingInvoice.SubjectType.choices, db_index=True)
    subject_id = models.UUIDField(db_index=True)
    subject_tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    subject_user = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    gateway = models.CharField(max_length=50, default="safepay")
    gateway_reference = models.CharField(max_length=255, blank=True, default="", db_index=True)
    gateway_checkout_url = models.URLField(max_length=1200, blank=True, default="")
    idempotency_key = models.CharField(max_length=100, unique=True)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    currency = models.CharField(max_length=5, default="PKR")
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING, db_index=True)
    initiated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="payment_attempts"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "payment_attempts"
        indexes = [models.Index(fields=["status", "created_at"])]


class PaymentTransaction(models.Model):
    class Status(models.TextChoices):
        AUTHORIZED = "authorized", "Authorized"
        CAPTURED = "captured", "Captured"
        FAILED = "failed", "Failed"
        REFUNDED = "refunded", "Refunded"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    payment_attempt = models.ForeignKey(PaymentAttempt, on_delete=models.PROTECT, related_name="transactions")
    gateway_transaction_id = models.CharField(max_length=255, unique=True)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    currency = models.CharField(max_length=5, default="PKR")
    status = models.CharField(max_length=20, choices=Status.choices)
    gateway_response_json = models.JSONField(null=True, blank=True)
    processed_at = models.DateTimeField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "payment_transactions"
        indexes = [models.Index(fields=["payment_attempt"])]

    def save(self, *args, **kwargs):
        if self.pk and type(self).objects.filter(pk=self.pk).exists():
            from apps.common.exceptions import ImmutableUpdateError
            raise ImmutableUpdateError("Payment transactions are immutable.")
        super().save(*args, **kwargs)

    def delete(self, *args, **kwargs):
        from apps.common.exceptions import ImmutableDeleteError
        raise ImmutableDeleteError("Payment transactions are immutable.")


class GatewayWebhookEvent(models.Model):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        PROCESSED = "processed", "Processed"
        FAILED = "failed", "Failed"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    gateway = models.CharField(max_length=50, default="safepay")
    event_id = models.CharField(max_length=255, unique=True)
    event_type = models.CharField(max_length=100)
    payload_json = models.JSONField()
    received_at = models.DateTimeField(auto_now_add=True)
    processed_at = models.DateTimeField(null=True, blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING, db_index=True)
    error_message = models.TextField(blank=True, default="")

    class Meta:
        db_table = "gateway_webhook_events"
        indexes = [models.Index(fields=["status", "received_at"])]


class EntitlementCode(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    code = models.CharField(max_length=100, unique=True)
    description = models.TextField(blank=True, default="")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "entitlement_codes"


class EntitlementGrant(TypedLinkMixin, models.Model):
    TYPED_LINKS = SUBJECT_LINKS

    class SubjectType(models.TextChoices):
        TENANT = "tenant", "Tenant"
        USER = "user", "User"

    class SourceType(models.TextChoices):
        SUBSCRIPTION = "subscription", "Subscription"
        ADMIN_OVERRIDE = "admin_override", "Admin Override"
        TRIAL = "trial", "Trial"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    subject_type = models.CharField(max_length=10, choices=SubjectType.choices, db_index=True)
    subject_id = models.UUIDField(db_index=True)
    subject_tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    subject_user = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    entitlement_code = models.ForeignKey(
        EntitlementCode,
        on_delete=models.PROTECT,
        related_name="grants",
    )
    source_type = models.CharField(max_length=20, choices=SourceType.choices)
    source_id = models.UUIDField(null=True, blank=True)
    active_from = models.DateTimeField()
    active_to = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "entitlement_grants"
        indexes = [
            models.Index(fields=["subject_type", "subject_id", "entitlement_code", "active_to"]),
            models.Index(fields=["active_to"], condition=models.Q(active_to__isnull=False), name="idx_entitlement_expiry"),
        ]


class AccountFreezeLog(models.Model):
    class EventType(models.TextChoices):
        FROZEN = "frozen", "Frozen"
        REACTIVATED = "reactivated", "Reactivated"

    class TriggeredBy(models.TextChoices):
        SYSTEM_JOB = "system_job", "System Job"
        ADMIN_OVERRIDE = "admin_override", "Admin Override"
        PAYMENT_CONFIRMED = "payment_confirmed", "Payment Confirmed"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="freeze_logs")
    event_type = models.CharField(max_length=20, choices=EventType.choices)
    subscription = models.ForeignKey(Subscription, on_delete=models.PROTECT, related_name="freeze_logs")
    reason = models.TextField(blank=True, default="")
    triggered_by = models.CharField(max_length=20, choices=TriggeredBy.choices)
    actor_user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="admin_freeze_actions",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "account_freeze_log"
        ordering = ["-created_at"]


class Coupon(models.Model):
    class DiscountType(models.TextChoices):
        PERCENTAGE = "percentage", "Percentage"
        FIXED_AMOUNT = "fixed_amount", "Fixed Amount"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    code = models.CharField(max_length=50, unique=True)
    description = models.TextField(blank=True, default="")
    discount_type = models.CharField(max_length=20, choices=DiscountType.choices)
    discount_value = models.DecimalField(max_digits=12, decimal_places=2)
    applicable_plan = models.ForeignKey(
        BillingPlan, null=True, blank=True, on_delete=models.PROTECT, related_name="coupons"
    )
    max_uses = models.PositiveIntegerField(null=True, blank=True)
    used_count = models.PositiveIntegerField(default=0)
    valid_from = models.DateTimeField()
    valid_to = models.DateTimeField(null=True, blank=True)
    active = models.BooleanField(default=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="created_coupons"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "coupons"
        indexes = [models.Index(fields=["active", "valid_to"])]


class CouponRedemption(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    coupon = models.ForeignKey(Coupon, on_delete=models.PROTECT, related_name="redemptions")
    invoice = models.ForeignKey(BillingInvoice, on_delete=models.PROTECT, related_name="coupon_redemptions")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="coupon_redemptions")
    discount_amount = models.DecimalField(max_digits=12, decimal_places=2)
    redeemed_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "coupon_redemptions"
