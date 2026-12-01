from __future__ import annotations

from dataclasses import dataclass
from datetime import date
from decimal import Decimal
from typing import Any, Iterable, Optional

from django.db.models import QuerySet


ZERO = Decimal("0.00")
MAX_AMOUNT = Decimal("9999999999.99")
PERIOD_CHOICES = (
    "this_month", "last_month", "this_quarter", "last_quarter", "this_year", "last_year", "last_30_days", "all_time",
)


def money(value: Any) -> Decimal:
    return Decimal("0")


def pct(part: Decimal, whole: Decimal, places: str = "0.1") -> Decimal:
    return Decimal("0")


def parse_amount(raw: Any, name: str = "amount") -> Decimal:
    return Decimal("0")


def read_track(tenant: Any, value: Any) -> Optional[str]:
    return None


def write_track(tenant: Any, value: Any) -> str:
    return ""


def income_rows(tenant: Any, track: Optional[str] = None) -> QuerySet:
    return None


def expense_rows(tenant: Any, track: Optional[str] = None) -> QuerySet:
    return None


def between(qs: QuerySet, start: Optional[date], end: Optional[date]) -> QuerySet:
    return None


def net(qs: QuerySet) -> Decimal:
    return Decimal("0")


def by_category(qs: QuerySet) -> list[dict[str, Any]]:
    return []


@dataclass(frozen=True)
class Period:

    key: str
    label: str
    start: Optional[date]
    end: Optional[date]

    @property
    def previous(self) -> tuple[Optional[date], Optional[date]]:
        return None


def month_bounds(year: int, month: int) -> tuple[date, date]:
    return ()


def parse_month(raw: str, name: str = "month") -> tuple[int, int]:
    return ()


def resolve_period(
    today: date,
    period: Any = None,
    month: Any = None,
    date_from: Optional[date] = None,
    date_to: Optional[date] = None,
) -> Period:
    return None


def month_first(day: date) -> date:
    return None


def lock_periods(tenant: Any, exclusive: bool = False) -> None:
    return None


def is_closed(tenant: Any, day: date) -> bool:
    return False


def closed_months(tenant: Any, days: Iterable[date]) -> set[date]:
    return set()
