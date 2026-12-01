from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin, NoDeleteInlineMixin

from apps.fees.models import (
    FeeAssignment,
    FeeCollection,
    FeeDiscount,
    FeeDueRecord,
    FeeInstallment,
    FeeStructure,
    FeeStructureItem,
)


class FeeStructureItemInline(NoDeleteInlineMixin, admin.TabularInline):
    model = FeeStructureItem
    extra = 1


@admin.register(FeeStructure)
class FeeStructureAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["name", "tenant", "track_type", "status", "created_at"]
    list_filter = ["status", "track_type", "tenant"]
    search_fields = ["name"]
    inlines = [FeeStructureItemInline]


@admin.register(FeeAssignment)
class FeeAssignmentAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["tenant_student", "fee_structure_item", "override_amount_pkr", "status", "created_at"]
    list_filter = ["status", "tenant"]
    search_fields = ["tenant_student__full_name", "fee_structure_item__fee_type"]


class FeeInstallmentInline(NoDeleteInlineMixin, admin.TabularInline):
    model = FeeInstallment
    extra = 0


@admin.register(FeeDueRecord)
class FeeDueRecordAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["tenant_student", "period_label", "amount_due_pkr", "late_fee_pkr", "discount_pkr", "amount_paid_pkr", "due_date", "status"]
    list_filter = ["status", "due_date", "tenant"]
    search_fields = ["tenant_student__full_name", "period_label"]
    inlines = [FeeInstallmentInline]


@admin.register(FeeCollection)
class FeeCollectionAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["receipt_number", "tenant_student", "amount_received_pkr", "paid_on", "payment_method", "entry_type", "status"]
    list_filter = ["status", "payment_method", "entry_type", "paid_on", "tenant"]
    search_fields = ["receipt_number", "tenant_student__full_name", "reference_number"]


@admin.register(FeeDiscount)
class FeeDiscountAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["tenant_student", "fee_due_record", "discount_type", "discount_value", "applied_by", "created_at"]
    list_filter = ["discount_type", "tenant"]
    search_fields = ["tenant_student__full_name", "reason"]
