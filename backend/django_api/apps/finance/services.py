from datetime import date
from decimal import Decimal
from typing import Any, Dict, List, Optional, Tuple

from django.db import models

from apps.common.enums import FinancePaymentMethod
from apps.finance.models import (
    FinancePeriodClose,
    FinanceBudget,
    FinanceCategory,
    FinanceDonor,
    FinanceExpenseRecord,
    FinanceIncomeRecord,
)


class FinanceService:


    @staticmethod
    def list_categories(
        tenant: Any,
        kind: Optional[str] = None,
        active_only: bool = True,
        track_type: Optional[str] = None,
    ) -> models.QuerySet:
        return None

    @staticmethod
    def create_custom_category(
        tenant: Any,
        actor: Any,
        kind: str,
        code: str,
        name: str,
        track_type: str = FinanceCategory.TrackType.COMBINED,
    ) -> FinanceCategory:
        return None


    @classmethod
    def record_income(
        cls,
        tenant: Any,
        actor: Any,
        category_id: Any,
        amount_pkr: Decimal,
        donor_id: Optional[Any] = None,
        received_on: Optional[date] = None,
        received_by: Optional[Any] = None,
        payment_method: str = FinancePaymentMethod.UNKNOWN,
        reference_number: Optional[str] = None,
        description: Optional[str] = None,
        file_id: Optional[Any] = None,
        fee_collection_id: Optional[Any] = None,
        track_type: str = FinanceIncomeRecord.TrackType.MADRASA,
    ) -> FinanceIncomeRecord:
        return None


    @classmethod
    def void_income(
        cls, tenant: Any, actor: Any, record_id: Any, reason: str, *, from_fee: bool = False,
    ) -> Tuple[FinanceIncomeRecord, FinanceIncomeRecord]:
        return None

    @classmethod
    def void_expense(
        cls, tenant: Any, actor: Any, record_id: Any, reason: str,
    ) -> Tuple[FinanceExpenseRecord, FinanceExpenseRecord]:
        return None


    @classmethod
    def record_expense(
        cls,
        tenant: Any,
        actor: Any,
        category_id: Any,
        amount_pkr: Decimal,
        spent_on: Optional[date] = None,
        approved_by: Optional[Any] = None,
        payment_method: str = FinancePaymentMethod.UNKNOWN,
        reference_number: Optional[str] = None,
        description: Optional[str] = None,
        file_id: Optional[Any] = None,
        track_type: str = FinanceExpenseRecord.TrackType.MADRASA,
    ) -> FinanceExpenseRecord:
        return None


    @classmethod
    def create_donor(
        cls,
        tenant: Any,
        actor: Any,
        name: Optional[str] = None,
        contact_phone: Optional[str] = None,
        address: Optional[str] = None,
        default_donation_type: Optional[str] = None,
        is_recurring: bool = False,
        notes: Optional[str] = None,
    ) -> FinanceDonor:
        return None

    @classmethod
    def update_donor(
        cls,
        donor: FinanceDonor,
        actor: Any,
        **kwargs: Any,
    ) -> FinanceDonor:
        return None

    @classmethod
    def get_donor_detail(
        cls,
        donor_id: Any,
        tenant: Any,
        actor: Any,
    ) -> FinanceDonor:
        return None

    @classmethod
    def list_donors(
        cls,
        tenant: Any,
        search: Optional[str] = None,
        donation_type: Optional[str] = None,
    ) -> models.QuerySet:
        return None


    @classmethod
    def set_budget(
        cls,
        tenant: Any,
        actor: Any,
        category_id: Any,
        period_type: str,
        period_label: str,
        budget_amount_pkr: Decimal,
        alert_threshold_pct: Decimal = Decimal("80.00"),
    ) -> FinanceBudget:
        return None

    @classmethod
    def update_budget(cls, tenant: Any, actor: Any, budget: FinanceBudget, amount: Any = None, threshold: Any = None):
        return None

    @classmethod
    def list_budgets_with_metrics(
        cls,
        tenant: Any,
        period_type: Optional[str] = None,
        period_label: Optional[str] = None,
    ) -> List[Dict[str, Any]]:
        return []


    DONATION_CODES = ("offline_donation", "zakat", "sadaqah", "building_fund", "donation")
    FEE_CODES = ("student_fees", "admission_fees")


    @classmethod
    def get_dashboard_metrics(
        cls,
        tenant: Any,
        month: Optional[str] = None,
        track_type: Optional[str] = None,
        period: Optional[str] = None,
        date_from: Optional[date] = None,
        date_to: Optional[date] = None,
    ) -> Dict[str, Any]:
        return {}

    @classmethod
    def income_summary(
        cls,
        tenant: Any,
        track_type: Optional[str] = None,
        period: Optional[str] = None,
        month: Optional[str] = None,
        date_from: Optional[date] = None,
        date_to: Optional[date] = None,
        source: str = "all",
    ) -> Dict[str, Any]:
        return {}


    @classmethod
    def list_closed_periods(cls, tenant: Any) -> List[Dict[str, Any]]:
        return []

    @classmethod
    def close_period(cls, tenant: Any, actor: Any, month: str, note: str = "") -> FinancePeriodClose:
        return None

    @classmethod
    def update_category(cls, tenant: Any, actor: Any, category: FinanceCategory, name: Any = None, active: Any = None):
        return None
