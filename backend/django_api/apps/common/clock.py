from __future__ import annotations

from datetime import date, datetime
from zoneinfo import ZoneInfo

from django.utils import timezone

KARACHI = ZoneInfo("Asia/Karachi")


def karachi_today(now: datetime | None = None) -> date:
    return (now or timezone.now()).astimezone(KARACHI).date()
