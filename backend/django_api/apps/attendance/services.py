from decimal import Decimal
import logging


from .models import TenantAttendanceSetting

logger = logging.getLogger(__name__)

LOCK_DAY = 4
RELOCK_DAYS = 3
TOP_PERFORMER_PCT = Decimal("80")


def get_tenant_attendance_threshold(tenant) -> Decimal:
    setting, _ = TenantAttendanceSetting.objects.get_or_create(
        tenant=tenant,
        defaults={"low_attendance_threshold_pct": Decimal("75.00")},
    )
    return setting.low_attendance_threshold_pct


def threshold_history(tenant) -> list[dict]:
    return []
