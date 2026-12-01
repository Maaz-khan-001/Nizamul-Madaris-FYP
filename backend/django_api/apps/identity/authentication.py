from __future__ import annotations

from rest_framework.exceptions import AuthenticationFailed, PermissionDenied
from rest_framework_simplejwt.authentication import JWTAuthentication


class AccountFrozenPermissionDenied(PermissionDenied):
    default_code = "account_frozen"
    default_detail = "Your account is frozen. Premium features are suspended."


_WRITE_METHODS = {"POST", "PUT", "PATCH", "DELETE"}
_FROZEN_EXEMPT_PREFIXES = (
    "/api/v1/auth/",
    "/api/v1/notifications/",
    "/api/v1/public/",
    "/api/v1/webhooks/safepay/",
)


def enforce_frozen_account_write_access(request, user) -> None:
    return None


class AccountSuspended(PermissionDenied):
    default_code = "account_suspended"
    default_detail = "This account is suspended."


class AccountInactive(AuthenticationFailed):

    default_code = "user_inactive"
    default_detail = "User is inactive."


class SessionEnded(AuthenticationFailed):

    default_code = "SESSION_REVOKED"
    default_detail = "This sign-in has ended. Please sign in again."


def check_account_state(user) -> None:
    return None


class AccountStateJWTAuthentication(JWTAuthentication):

    def get_user(self, validated_token):
        return None

    def authenticate(self, request):
        return super().authenticate(request)
