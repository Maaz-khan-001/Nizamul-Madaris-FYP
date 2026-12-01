from decimal import Decimal
from django.conf import settings
from django.db import models

from apps.common.enums import (
    FeeAssignmentStatus,
    FeeCollectionStatus,
    FeeDiscountType,
    FeeDueStatus,
    FeeEntryType,
    FeeFrequency,
    FeeInstallmentStatus,
    FeeLateFeeType,
    FeePaymentMethod,
    FeeStructureStatus,
    FeeType,
)
from apps.common.models import BaseModel
from apps.common.tenant_links import ParentTenantManager, ParentTenantMixin
from apps.students.models import TrackType


class ImmutableFeeRecordError(RuntimeError):
    """Immutable fee record error."""


class FeeStructure(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="fee_structures",
        db_index=True,
    )
    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        null=True,
        blank=True,
        db_index=True,
    )
    name = models.CharField(max_length=150)
    programme = models.ForeignKey(
        "references.RefProgramme",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="fee_structures",
    )
    darja = models.ForeignKey(
        "references.RefDarjaLevel",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="fee_structures",
    )
    school_class = models.ForeignKey(
        "students.TenantSchoolClass",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="fee_structures",
    )
    school_section = models.ForeignKey(
        "students.TenantSchoolSection",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="fee_structures",
    )
    status = models.CharField(
        max_length=20,
        choices=FeeStructureStatus.choices,
        default=FeeStructureStatus.ACTIVE,
        db_index=True,
    )
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="created_fee_structures",
    )
    deleted_at = models.DateTimeField(null=True, blank=True, db_index=True)

    class Meta:
        db_table = "fee_structures"
        ordering = ["name"]
        indexes = [
            models.Index(fields=["tenant", "status"]),
        ]

    def __str__(self) -> str:
        return f"{self.name} ({self.status})"


class FeeStructureItem(ParentTenantMixin, BaseModel):
    TENANT_PARENT = "fee_structure"

    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    fee_structure = models.ForeignKey(
        FeeStructure,
        on_delete=models.PROTECT,
        related_name="items",
        db_index=True,
    )
    fee_type = models.CharField(
        max_length=30,
        choices=FeeType.choices,
        db_index=True,
    )
    custom_label = models.CharField(max_length=100, null=True, blank=True)
    amount_pkr = models.DecimalField(max_digits=12, decimal_places=2)
    frequency = models.CharField(
        max_length=20,
        choices=FeeFrequency.choices,
    )
    late_fee_type = models.CharField(
        max_length=20,
        choices=FeeLateFeeType.choices,
        default=FeeLateFeeType.NONE,
    )
    late_fee_value = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        null=True,
        blank=True,
        default=Decimal("0.00"),
    )
    late_fee_grace_days = models.PositiveSmallIntegerField(default=0)

    objects = ParentTenantManager()

    class Meta:
        db_table = "fee_structure_items"
        ordering = ["fee_type", "amount_pkr"]
        indexes = [
            models.Index(fields=["fee_structure"]),
        ]

    @property
    def display_name(self) -> str:
        if self.fee_type == FeeType.CUSTOM and self.custom_label:
            return self.custom_label
        return self.get_fee_type_display()

    def __str__(self) -> str:
        return f"{self.display_name} - PKR {self.amount_pkr}"


class FeeAssignment(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="fee_assignments",
        db_index=True,
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="fee_assignments",
        db_index=True,
    )
    fee_structure_item = models.ForeignKey(
        FeeStructureItem,
        on_delete=models.PROTECT,
        related_name="assignments",
        db_index=True,
    )
    override_amount_pkr = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        null=True,
        blank=True,
        help_text="Per-student adjusted amount if different from standard fee item amount.",
    )
    status = models.CharField(
        max_length=20,
        choices=FeeAssignmentStatus.choices,
        default=FeeAssignmentStatus.ACTIVE,
        db_index=True,
    )
    assigned_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="assigned_fees",
    )

    class Meta:
        db_table = "fee_assignments"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["tenant", "tenant_student"]),
            models.Index(fields=["fee_structure_item"]),
        ]

    @property
    def effective_amount_pkr(self) -> Decimal:
        if self.override_amount_pkr is not None:
            return self.override_amount_pkr
        return self.fee_structure_item.amount_pkr

    def __str__(self) -> str:
        return f"{self.tenant_student} - {self.fee_structure_item.display_name} (PKR {self.effective_amount_pkr})"


class FeeDueRecord(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="fee_due_records",
        db_index=True,
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="fee_due_records",
        db_index=True,
    )
    fee_assignment = models.ForeignKey(
        FeeAssignment,
        on_delete=models.PROTECT,
        related_name="due_records",
        db_index=True,
    )
    period_label = models.CharField(
        max_length=20,
        null=True,
        blank=True,
        help_text="e.g. '2026-08' or 'Term 1 2026'",
    )
    amount_due_pkr = models.DecimalField(max_digits=12, decimal_places=2)
    late_fee_pkr = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=Decimal("0.00"),
    )
    discount_pkr = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=Decimal("0.00"),
    )
    amount_paid_pkr = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=Decimal("0.00"),
    )
    due_date = models.DateField(db_index=True)
    status = models.CharField(
        max_length=20,
        choices=FeeDueStatus.choices,
        default=FeeDueStatus.DUE,
        db_index=True,
    )

    class Meta:
        db_table = "fee_due_records"
        ordering = ["-due_date", "-created_at"]
        indexes = [
            models.Index(fields=["tenant", "status", "due_date"]),
            models.Index(fields=["tenant_student", "status"]),
        ]

    @property
    def total_due_pkr(self) -> Decimal:
        return self.amount_due_pkr + self.late_fee_pkr

    @property
    def net_payable_pkr(self) -> Decimal:
        val = self.total_due_pkr - self.discount_pkr
        return max(Decimal("0.00"), val)

    @property
    def balance_due_pkr(self) -> Decimal:
        val = self.net_payable_pkr - self.amount_paid_pkr
        return max(Decimal("0.00"), val)

    def __str__(self) -> str:
        return f"{self.tenant_student} - {self.period_label or 'Due'} (PKR {self.balance_due_pkr} / {self.status})"


class FeeInstallment(ParentTenantMixin, BaseModel):
    TENANT_PARENT = "fee_due_record"

    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    fee_due_record = models.ForeignKey(
        FeeDueRecord,
        on_delete=models.PROTECT,
        related_name="installments",
        db_index=True,
    )
    sequence_no = models.PositiveSmallIntegerField()
    amount_pkr = models.DecimalField(max_digits=12, decimal_places=2)
    due_date = models.DateField()
    amount_paid_pkr = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=Decimal("0.00"),
    )
    status = models.CharField(
        max_length=20,
        choices=FeeInstallmentStatus.choices,
        default=FeeInstallmentStatus.PENDING,
        db_index=True,
    )

    objects = ParentTenantManager()

    class Meta:
        db_table = "fee_installments"
        ordering = ["sequence_no"]

    @property
    def balance_due_pkr(self) -> Decimal:
        val = self.amount_pkr - self.amount_paid_pkr
        return max(Decimal("0.00"), val)

    def __str__(self) -> str:
        return f"Inst #{self.sequence_no} - PKR {self.amount_pkr} ({self.status})"


class FeeCollection(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="fee_collections",
        db_index=True,
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="fee_collections",
        db_index=True,
    )
    fee_due_record = models.ForeignKey(
        FeeDueRecord,
        on_delete=models.PROTECT,
        related_name="collections",
        db_index=True,
    )
    fee_installment = models.ForeignKey(
        FeeInstallment,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="collections",
    )
    amount_received_pkr = models.DecimalField(max_digits=12, decimal_places=2)
    paid_on = models.DateField(db_index=True)
    payment_method = models.CharField(
        max_length=30,
        choices=FeePaymentMethod.choices,
        default=FeePaymentMethod.CASH,
    )
    reference_number = models.CharField(max_length=100, null=True, blank=True)
    receipt_number = models.CharField(max_length=50)
    receipt_serial = models.PositiveIntegerField(
        null=True,
        blank=True,
        help_text="The madrasa's running receipt number (1, 2, 3 ...). Empty on offsetting (void) rows.",
    )
    received_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="received_fee_collections",
    )
    receipt_file = models.ForeignKey(
        "files.FileRecord",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="fee_receipt_files",
    )
    entry_type = models.CharField(
        max_length=20,
        choices=FeeEntryType.choices,
        default=FeeEntryType.NORMAL,
    )
    offsets_collection = models.ForeignKey(
        "self",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="offsetting_records",
    )
    void_reason = models.TextField(null=True, blank=True)
    status = models.CharField(
        max_length=20,
        choices=FeeCollectionStatus.choices,
        default=FeeCollectionStatus.POSTED,
        db_index=True,
    )

    class Meta:
        db_table = "fee_collections"
        ordering = ["-paid_on", "-created_at"]
        indexes = [
            models.Index(fields=["tenant", "paid_on"]),
            models.Index(fields=["tenant_student", "paid_on"]),
            models.Index(fields=["fee_due_record"]),
        ]

    MUTABLE_AFTER_CREATE = frozenset({"status", "void_reason", "receipt_file", "receipt_file_id", "updated_at"})

    def save(self, *args, **kwargs):  # type: ignore[override]
        if not self._state.adding:
            fields = kwargs.get("update_fields")
            if fields is None:
                raise ImmutableFeeRecordError("A saved fee payment cannot be rewritten; void it instead.")
            illegal = set(fields) - self.MUTABLE_AFTER_CREATE
            if illegal:
                raise ImmutableFeeRecordError(f"A saved fee payment cannot change {sorted(illegal)}; void it instead.")
        super().save(*args, **kwargs)

    def __str__(self) -> str:
        return f"Receipt {self.receipt_number} - PKR {self.amount_received_pkr} ({self.status})"


class FeeReceiptCounter(models.Model):

    tenant = models.OneToOneField("tenants.Tenant", on_delete=models.PROTECT, related_name="fee_receipt_counter")
    last_serial = models.PositiveIntegerField(default=0)

    class Meta:
        db_table = "fee_receipt_counters"

    def __str__(self) -> str:
        return f"{self.tenant_id}: {self.last_serial}"


class FeeDiscount(BaseModel):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="fee_discounts",
        db_index=True,
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="fee_discounts",
        db_index=True,
    )
    fee_due_record = models.ForeignKey(
        FeeDueRecord,
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="discounts",
        db_index=True,
    )
    fee_structure_item = models.ForeignKey(
        FeeStructureItem,
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="discounts",
    )
    discount_type = models.CharField(
        max_length=20,
        choices=FeeDiscountType.choices,
    )
    discount_value = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        null=True,
        blank=True,
        help_text="Percentage (e.g. 20.00) or Flat Amount (e.g. 1000.00). NULL for full_waiver.",
    )
    reason = models.TextField(help_text="Mandatory justification for audit log.")
    applied_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.DO_NOTHING,
        db_constraint=False,
        related_name="applied_fee_discounts",
    )

    class Meta:
        db_table = "fee_discounts"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["tenant", "tenant_student"]),
            models.Index(fields=["fee_due_record"]),
        ]

    def __str__(self) -> str:
        return f"{self.get_discount_type_display()} - {self.reason[:30]}"
