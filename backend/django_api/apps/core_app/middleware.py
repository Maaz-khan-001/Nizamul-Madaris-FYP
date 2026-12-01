import logging
import time
import uuid

from django.http import HttpRequest, HttpResponse
from django.utils.deprecation import MiddlewareMixin


logger = logging.getLogger(__name__)
http_logger = logging.getLogger("madaris.http")

_WRITE_METHODS = frozenset({"POST", "PUT", "PATCH", "DELETE"})


class RequestLoggingMiddleware(MiddlewareMixin):

    def process_request(self, request: HttpRequest) -> None:
        request._start_time = time.monotonic()
        request.request_id = str(uuid.uuid4())

    def process_response(self, request: HttpRequest, response: HttpResponse) -> HttpResponse:
        return response


class TenantContextMiddleware(MiddlewareMixin):

    def process_request(self, request: HttpRequest) -> None:
        return None


class RateLimitMiddleware(MiddlewareMixin):

    RATE_LIMITS: dict[str, tuple[int, int]] = {
        "/api/v1/auth/login": (10, 60),
        "/api/v1/auth/password-reset": (5, 300),
        "/api/v1/auth/register": (5, 300),
        "/api/v1/auth/verify-email": (10, 60),
        "/api/v1/auth/token/refresh": (20, 60),
    }
    SERVICE_LIMITED_PATHS = {
        "/api/v1/auth/register/resend-verification/",
    }

    def process_request(self, request: HttpRequest) -> HttpResponse | None:
        return None


WRITE_LOCK_EXEMPT_PREFIXES = ("/api/v1/tenant/subscription/pay/", "/api/v1/webhooks/safepay/")


def declared_route(request: HttpRequest) -> bool:
    return False


def write_lock_exempt(path: str) -> bool:
    return any(path.startswith(prefix) for prefix in WRITE_LOCK_EXEMPT_PREFIXES)


def tenant_write_locked(tenant) -> bool:
    return False


class SubscriptionWriteLockMiddleware(MiddlewareMixin):

    _EXEMPT_PREFIXES = WRITE_LOCK_EXEMPT_PREFIXES

    def process_request(self, request: HttpRequest) -> HttpResponse | None:
        return None


class FrozenAccountMiddleware(MiddlewareMixin):

    def process_request(self, request: HttpRequest) -> HttpResponse | None:
        return None


class AuditLogMiddleware(MiddlewareMixin):

    _SKIP_PREFIXES = ("/admin/", "/api/v1/auth/login", "/api/v1/auth/register")

    def process_response(
        self, request: HttpRequest, response: HttpResponse
    ) -> HttpResponse:
        return response


import re
from django.conf import settings
from apps.common.responses import middleware_error_response

class ModuleReleaseEnforcementMiddleware(MiddlewareMixin):
    _MODULE_PATH_MATCHERS = [
        (r"^/api/v1/finance/", "finance_module"),
        (r"^/api/v1/fees/", "fee_management"),
        (r"^/api/v1/tenant/fees/", "fee_management"),
        (r"^/api/v1/exams/", "examination_management"),
        (r"^/api/v1/students/[^/]+/guardian-contacts", "parent_communication"),
        (r"^/api/v1/guardian-communication-log", "parent_communication"),
        (r"^/api/v1/tenant/settings/guardian-communication", "parent_communication"),
    ]

    def process_request(self, request: HttpRequest) -> HttpResponse | None:
        path = request.path
        matrix = getattr(settings, "MODULE_RELEASE_MATRIX", {})

        for pattern, module_key in self._MODULE_PATH_MATCHERS:
            if re.match(pattern, path):
                if not matrix.get(module_key, False) and not declared_route(request):
                    return middleware_error_response(
                        "not_found", "Not found.", http_status=404,
                        correlation_id=getattr(request, "request_id", None),
                    )
        return None
