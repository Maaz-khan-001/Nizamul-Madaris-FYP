from decimal import Decimal
from django.conf import settings
from django.db import models

from apps.common.enums import (
    FinanceBudgetPeriod,
    FinanceCategoryKind,
    FinanceDonationType,
    FinanceEntryType,
    FinancePaymentMethod,
    FinanceRecordStatus,
)
from apps.common.clock import karachi_today
from apps.common.models import BaseModel


class ImmutableFinanceRecordError(RuntimeError):
    """Immutable finance record error."""


class _ImmutableAmountMixin:

    MUTABLE_AFTER_CREATE = frozenset({"status", "void_reason", "updated_at", "updated_by", "updated_by_id"})

    def save(self, *args, **kwargs):  # type: ignore[no-untyped-def]
        if not self._state.adding:
            fields = kwargs.get("update_fields")
            if fields is None:
                raise ImmutableFinanceRecordError("A saved finance record cannot be rewritten; void it instead.")
            illegal = set(fields) - self.MUTABLE_AFTER_CREATE
            if illegal:
                raise ImmutableFinanceRecordError(
                    f"A saved finance record cannot change {sorted(illegal)}; void it instead."
                )
        super().save(*args, **kwargs)


class FinanceCategory(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="finance_categories",
        db_index=True,
    )
    kind = models.CharField(
        max_length=20,
        choices=FinanceCategoryKind.choices,
        db_index=True,
    )
    class TrackType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        SCHOOL = "school", "School"
        COMBINED = "combined", "Combined / Both"

    code = models.CharField(max_length=80, db_index=True)
    name = models.CharField(max_length=150)
    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.COMBINED,
        db_index=True,
    )
    active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "finance_categories"
        indexes = [
            models.Index(
                fields=["tenant", "track_type", "kind"],
                name="finance_cat_tenant__e24021_idx",
            ),
        ]
        ordering = ["kind", "name"]

    def __str__(self) -> str:
        tenant_tag = f"[{self.tenant.name}] " if self.tenant else "[Platform] "
        return f"{tenant_tag}{self.name} ({self.kind})"


class FinanceDonor(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="finance_donors",
        db_index=True,
    )
    name = models.CharField(
        max_length=255,
        null=True,
        blank=True,
        help_text="Optional; NULL allowed for anonymous/offline donors.",
    )
    contact_phone = models.CharField(max_length=30, null=True, blank=True)
    address = models.TextField(null=True, blank=True)
    default_donation_type = models.CharField(
        max_length=30,
        choices=FinanceDonationType.choices,
        null=True,
        blank=True,
    )
    is_recurring = models.BooleanField(default=False)
    notes = models.TextField(null=True, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="created_finance_donors",
    )
    deleted_at = models.DateTimeField(null=True, blank=True, db_index=True)

    class Meta:
        db_table = "finance_donors"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["tenant", "deleted_at"]),
        ]

    def __str__(self) -> str:
        display_name = self.name or "Anonymous / گمنام عطیہ دہندہ"
        return f"{display_name} ({self.tenant.name})"

    @property
    def total_donated(self) -> Decimal:
        total = self.income_records.filter(
            status=FinanceRecordStatus.POSTED,
            entry_type=FinanceEntryType.NORMAL,
        ).aggregate(total=models.Sum("amount_pkr"))["total"]
        return total or Decimal("0.00")

    @property
    def donation_count(self) -> int:
        return self.income_records.filter(
            status=FinanceRecordStatus.POSTED,
            entry_type=FinanceEntryType.NORMAL,
        ).count()


class FinanceIncomeRecord(_ImmutableAmountMixin, BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="finance_income_records",
        db_index=True,
    )
    category = models.ForeignKey(
        FinanceCategory,
        on_delete=models.PROTECT,
        related_name="income_records",
        db_index=True,
    )
    donor = models.ForeignKey(
        FinanceDonor,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="income_records",
        db_index=True,
    )
    fee_collection = models.ForeignKey(
        "fees.FeeCollection",
        on_delete=models.PROTECT,
        related_name="+",
        null=True,
        blank=True,
        db_index=True,
        help_text="Set when auto-posted from Fee Collection",
    )
    amount_pkr = models.DecimalField(max_digits=12, decimal_places=2)
    received_on = models.DateField(null=True, blank=True, db_index=True)
    received_date_known = models.BooleanField(default=True)
    recorded_on = models.DateField(default=karachi_today, db_index=True)
    received_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="received_income_records",
    )
    recorded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="recorded_income_records",
    )
    payment_method = models.CharField(
        max_length=30,
        choices=FinancePaymentMethod.choices,
        default=FinancePaymentMethod.UNKNOWN,
    )
    reference_number = models.CharField(max_length=100, null=True, blank=True)
    description = models.TextField(null=True, blank=True)
    file = models.ForeignKey(
        "files.FileRecord",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="finance_income_files",
    )
    entry_type = models.CharField(
        max_length=20,
        choices=FinanceEntryType.choices,
        default=FinanceEntryType.NORMAL,
    )
    offsets_record = models.ForeignKey(
        "self",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="offset_by_income_records",
    )
    void_reason = models.TextField(null=True, blank=True)
    status = models.CharField(
        max_length=20,
        choices=FinanceRecordStatus.choices,
        default=FinanceRecordStatus.POSTED,
        db_index=True,
    )
    class TrackType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        SCHOOL = "school", "School"

    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.MADRASA,
        db_index=True,
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "finance_income_records"
        ordering = ["-recorded_on", "-created_at"]
        indexes = [
            models.Index(fields=["tenant", "recorded_on"]),
            models.Index(
                fields=["tenant", "track_type", "recorded_on"],
                name="finance_inc_tenant__e9491a_idx",
            ),
            models.Index(fields=["tenant", "category", "recorded_on"]),
            models.Index(fields=["tenant", "status"]),
        ]

    def __str__(self) -> str:
        return f"Income #{self.id} — {self.amount_pkr} PKR ({self.category.name})"


class FinanceExpenseRecord(_ImmutableAmountMixin, BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="finance_expense_records",
        db_index=True,
    )
    category = models.ForeignKey(
        FinanceCategory,
        on_delete=models.PROTECT,
        related_name="expense_records",
        db_index=True,
    )
    amount_pkr = models.DecimalField(max_digits=12, decimal_places=2)
    spent_on = models.DateField(null=True, blank=True, db_index=True)
    spent_date_known = models.BooleanField(default=True)
    recorded_on = models.DateField(default=karachi_today, db_index=True)
    approved_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="approved_expense_records",
    )
    recorded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="recorded_expense_records",
    )
    payment_method = models.CharField(
        max_length=30,
        choices=FinancePaymentMethod.choices,
        default=FinancePaymentMethod.UNKNOWN,
    )
    reference_number = models.CharField(max_length=100, null=True, blank=True)
    description = models.TextField(null=True, blank=True)
    file = models.ForeignKey(
        "files.FileRecord",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="finance_expense_files",
    )
    entry_type = models.CharField(
        max_length=20,
        choices=FinanceEntryType.choices,
        default=FinanceEntryType.NORMAL,
    )
    offsets_record = models.ForeignKey(
        "self",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="offset_by_expense_records",
    )
    void_reason = models.TextField(null=True, blank=True)
    status = models.CharField(
        max_length=20,
        choices=FinanceRecordStatus.choices,
        default=FinanceRecordStatus.POSTED,
        db_index=True,
    )
    class TrackType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        SCHOOL = "school", "School"

    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.MADRASA,
        db_index=True,
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "finance_expense_records"
        ordering = ["-recorded_on", "-created_at"]
        indexes = [
            models.Index(fields=["tenant", "recorded_on"]),
            models.Index(
                fields=["tenant", "track_type", "recorded_on"],
                name="finance_exp_tenant__f3238b_idx",
            ),
            models.Index(fields=["tenant", "category", "recorded_on"]),
            models.Index(fields=["tenant", "status"]),
        ]

    def __str__(self) -> str:
        return f"Expense #{self.id} — {self.amount_pkr} PKR ({self.category.name})"


class FinanceBudget(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="finance_budgets",
        db_index=True,
    )
    category = models.ForeignKey(
        FinanceCategory,
        on_delete=models.PROTECT,
        related_name="budgets",
        db_index=True,
    )
    period_type = models.CharField(
        max_length=20,
        choices=FinanceBudgetPeriod.choices,
        default=FinanceBudgetPeriod.MONTHLY,
    )
    period_label = models.CharField(
        max_length=20,
        help_text="e.g. '2026-08' for monthly, '2026' for yearly",
    )
    budget_amount_pkr = models.DecimalField(max_digits=12, decimal_places=2)
    alert_threshold_pct = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        default=Decimal("80.00"),
    )
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="created_finance_budgets",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "finance_budgets"
        ordering = ["-period_label", "category__name"]

    def __str__(self) -> str:
        return f"Budget [{self.period_label}] {self.category.name}: {self.budget_amount_pkr} PKR"


class FinancePeriodClose(models.Model):

    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="finance_period_closes")
    month = models.DateField(help_text="First day of the closed month.")
    closed_at = models.DateTimeField(auto_now_add=True)
    closed_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+",
    )
    note = models.CharField(max_length=255, blank=True, default="")

    class Meta:
        db_table = "finance_period_closes"
        ordering = ["-month"]

    def __str__(self) -> str:
        return f"{self.tenant_id}: {self.month:%Y-%m} closed"
