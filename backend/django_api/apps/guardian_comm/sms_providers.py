from __future__ import annotations

from dataclasses import dataclass
from typing import Protocol

from django.conf import settings
from django.core.exceptions import ImproperlyConfigured


class SmsProviderError(Exception):
    """Sms provider error."""


@dataclass(frozen=True)
class SmsDeliveryResult:
    accepted: bool
    status: str
    provider_reference: str | None = None
    provider_response: str | None = None


class SmsProvider(Protocol):
    name: str

    def send(
        self,
        *,
        recipient_number: str,
        message_body: str,
        reference_id: str,
        template_id: str | None = None,
    ) -> SmsDeliveryResult: ...


def normalize_e164(number: str) -> str:
    return ""


class RateLimitedSmsProvider:

    name = "SMS gateway"


class DisabledSmsProvider:
    name = "Not configured"

    def send(self, **kwargs) -> SmsDeliveryResult:
        return None


class TwilioSmsProvider(RateLimitedSmsProvider):

    name = "Twilio"

    def __init__(self):
        self.account_sid = settings.TWILIO_ACCOUNT_SID.strip()
        self.auth_token = settings.TWILIO_AUTH_TOKEN.strip()
        self.from_number = settings.TWILIO_FROM_NUMBER.strip()
        self.messaging_service_sid = settings.TWILIO_MESSAGING_SERVICE_SID.strip()
        if not self.account_sid or not self.auth_token:
            raise ImproperlyConfigured("Twilio SMS credentials are incomplete.")
        if not self.from_number and not self.messaging_service_sid:
            raise ImproperlyConfigured(
                "Set TWILIO_FROM_NUMBER or TWILIO_MESSAGING_SERVICE_SID."
            )

    def send(self, *, recipient_number, message_body, reference_id, template_id=None):
        return None


class GenericJsonSmsProvider(RateLimitedSmsProvider):

    name = "Configured SMS gateway"

    def __init__(self):
        self.url = settings.SMS_HTTP_API_URL.strip()
        self.api_key = settings.SMS_HTTP_API_KEY.strip()
        if not self.url.startswith("https://"):
            raise ImproperlyConfigured("SMS_HTTP_API_URL must use HTTPS.")
        if not self.api_key:
            raise ImproperlyConfigured("SMS_HTTP_API_KEY is required.")

    def send(self, *, recipient_number, message_body, reference_id, template_id=None):
        return None


def get_sms_provider() -> SmsProvider:
    return None


def sms_provider_status() -> dict:
    return {}
