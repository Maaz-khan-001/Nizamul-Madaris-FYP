from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin
from apps.finance.models import (
    FinanceBudget,
    FinanceCategory,
    FinanceDonor,
    FinanceExpenseRecord,
    FinanceIncomeRecord,
)


@admin.register(FinanceCategory)
class FinanceCategoryAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("name", "code", "kind", "tenant", "active", "created_at")
    list_filter = ("kind", "active", "tenant")
    search_fields = ("name", "code")


@admin.register(FinanceDonor)
class FinanceDonorAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("name", "tenant", "contact_phone", "default_donation_type", "is_recurring", "created_at")
    list_filter = ("default_donation_type", "is_recurring", "tenant")
    search_fields = ("name", "contact_phone")


@admin.register(FinanceIncomeRecord)
class FinanceIncomeRecordAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("id", "tenant", "category", "amount_pkr", "recorded_on", "status", "entry_type")
    list_filter = ("status", "entry_type", "payment_method", "tenant")
    search_fields = ("reference_number", "description")


@admin.register(FinanceExpenseRecord)
class FinanceExpenseRecordAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("id", "tenant", "category", "amount_pkr", "recorded_on", "status", "entry_type")
    list_filter = ("status", "entry_type", "payment_method", "tenant")
    search_fields = ("reference_number", "description")


@admin.register(FinanceBudget)
class FinanceBudgetAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("tenant", "category", "period_type", "period_label", "budget_amount_pkr", "alert_threshold_pct")
    list_filter = ("period_type", "tenant")
    search_fields = ("period_label", "category__name")
