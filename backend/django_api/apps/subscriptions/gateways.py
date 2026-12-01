from __future__ import annotations

import logging

from django.conf import settings

from apps.common.exceptions import ConflictError

logger = logging.getLogger(__name__)

_LOCAL_ONLY_HOSTS = {"localhost", "0.0.0.0", "::1", "10.0.2.2", "10.0.3.2"}


class SafepayGateway:

    name = "safepay"
    supports_in_app_confirmation = False

    def __init__(self):
        self.environment = settings.SAFEPAY_ENVIRONMENT.strip().lower()
        if self.environment not in {"sandbox", "production"}:
            raise ConflictError("SAFEPAY_ENVIRONMENT must be sandbox or production.")
        self.public_key = settings.SAFEPAY_PUBLIC_KEY.strip()
        self.secret_key = settings.SAFEPAY_SECRET_KEY.strip()
        self.webhook_secret = settings.SAFEPAY_WEBHOOK_SECRET.strip()
        self.previous_webhook_secret = str(getattr(settings, "SAFEPAY_WEBHOOK_SECRET_PREVIOUS", "") or "").strip()
        if not self.public_key or not self.secret_key or not self.webhook_secret:
            raise ConflictError("Safepay API and webhook credentials are incomplete.")
        default_api = (
            "https://sandbox.api.getsafepay.com"
            if self.environment == "sandbox"
            else "https://api.getsafepay.com"
        )
        self.api_base = (settings.SAFEPAY_API_BASE_URL or default_api).rstrip("/")
        self.checkout_base = (
            settings.SAFEPAY_CHECKOUT_BASE_URL
            or f"{self.api_base}/checkout/pay"
        )


    def create_checkout(self, *, attempt, payment_method: str, customer) -> str:
        return ""

    def checkout_url_for_attempt(self, attempt) -> str:
        return ""

    def fetch_tracker_status(self, tracker: str) -> dict | None:
        return None

    def verify_webhook(self, *, body: bytes, headers) -> bool:
        return False

    def normalize_webhook(self, payload: dict) -> dict:
        return {}


class SandboxSafepayGateway:

    name = "safepay"
    supports_in_app_confirmation = True

    def create_checkout(self, *, attempt, payment_method: str, customer) -> str:
        return ""

    def checkout_url_for_attempt(self, attempt) -> str:
        return ""

    def verify_webhook(self, *, body: bytes, headers) -> bool:
        return False

    def normalize_webhook(self, payload: dict) -> dict:
        return {}


class DisabledSafepayGateway:
    name = "safepay"
    supports_in_app_confirmation = False

    def create_checkout(self, *, attempt, payment_method: str, customer) -> str:
        raise ConflictError("Safepay is not configured for this environment.")

    def checkout_url_for_attempt(self, attempt) -> str:
        raise ConflictError("Safepay is not configured for this environment.")

    def verify_webhook(self, *, body: bytes, headers) -> bool:
        return False

    def normalize_webhook(self, payload: dict) -> dict:
        raise ConflictError("Safepay webhook adapter is not configured.")
