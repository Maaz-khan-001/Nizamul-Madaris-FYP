from django.urls import path
from apps.finance.views import (
    FinanceBudgetDetailView,
    FinanceBudgetListCreateView,
    FinanceCategoryDetailView,
    FinanceCategoryListCreateView,
    FinanceIncomeSummaryView,
    FinancePeriodListCloseView,
    FinanceDashboardView,
    FinanceDonorDetailView,
    FinanceDonorListCreateView,
    FinanceExpenseDetailView,
    FinanceExpenseListCreateView,
    FinanceExpenseVoidView,
    FinanceIncomeListCreateView,
    FinanceIncomeVoidView,
)

urlpatterns = [
    path("categories/", FinanceCategoryListCreateView.as_view(), name="finance-categories"),
    path("categories/<uuid:pk>/", FinanceCategoryDetailView.as_view(), name="finance-category-detail"),
    path("periods/", FinancePeriodListCloseView.as_view(), name="finance-periods"),
    path("periods/close/", FinancePeriodListCloseView.as_view(), name="finance-period-close"),

    path("income/", FinanceIncomeListCreateView.as_view(), name="finance-income-list"),
    path("income/summary/", FinanceIncomeSummaryView.as_view(), name="finance-income-summary"),
    path("income/<uuid:pk>/void/", FinanceIncomeVoidView.as_view(), name="finance-income-void"),

    path("expense/", FinanceExpenseListCreateView.as_view(), name="finance-expense-list"),
    path("expenses/", FinanceExpenseListCreateView.as_view(), name="finance-expenses-list-alias"),
    path("expense/<uuid:pk>/", FinanceExpenseDetailView.as_view(), name="finance-expense-detail"),
    path("expenses/<uuid:pk>/", FinanceExpenseDetailView.as_view(), name="finance-expenses-detail-alias"),
    path("expense/<uuid:pk>/void/", FinanceExpenseVoidView.as_view(), name="finance-expense-void"),
    path("expenses/<uuid:pk>/void/", FinanceExpenseVoidView.as_view(), name="finance-expenses-void-alias"),

    path("donors/", FinanceDonorListCreateView.as_view(), name="finance-donors-list"),
    path("donors/<uuid:pk>/", FinanceDonorDetailView.as_view(), name="finance-donor-detail"),

    path("budgets/", FinanceBudgetListCreateView.as_view(), name="finance-budgets-list"),
    path("budgets/<uuid:pk>/", FinanceBudgetDetailView.as_view(), name="finance-budget-detail"),

    path("dashboard/", FinanceDashboardView.as_view(), name="finance-dashboard"),
]
