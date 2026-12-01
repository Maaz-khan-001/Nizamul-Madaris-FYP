from __future__ import annotations

import logging
from decimal import Decimal
from typing import Any


from apps.subscriptions.models import Subscription

INSTITUTION_ENTITLEMENTS = (
    "madrasa.write_access", "madrasa.listed_publicly", "madrasa.job_postings",
    "madrasa.result_entry", "madrasa.attendance", "madrasa.events",
    "institution.finance_module", "institution.fee_management",
    "institution.examination_management",
    "institution.parent_communication", "institution.school_track",
    "institution.student_portfolio",
)
PAYMENT_METHODS = {"safepay", "card", "bank_transfer"}

logger = logging.getLogger(__name__)

UNMATCHED_PREFIX = "unmatched: "
PERMANENT_PREFIX = "permanent: "
IGNORED_PREFIX = "ignored: "
PAYMENT_EVENT_TYPES = frozenset({"payment:created", "payment.succeeded", "payment.captured", "payment.failed"})
PAYLOAD_ERRORS = (ValueError, KeyError, TypeError, ArithmeticError, AttributeError)
SAFEPAY_TRACKER_PAID = "TRACKER_ENDED"
SAFEPAY_TRACKER_NOT_PAID = "TRACKER_STARTED"


def tenant_billing_preview(tenant) -> dict[str, Decimal | int | str]:
    return {}


def current_tenant_subscription(tenant) -> Subscription:
    return None


def available_payment_methods() -> list[dict[str, Any]]:
    return []


_SAME_PAYMENT = "same_payment_after_reconciliation"


REFUND_PREFIX = "refund:"


RECONCILE_SKIP_SECONDS = 6 * 60 * 60
