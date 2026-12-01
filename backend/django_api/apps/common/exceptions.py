import logging
from typing import Any

from django.db import IntegrityError
from rest_framework import status
from rest_framework.exceptions import APIException
from rest_framework.views import exception_handler

logger = logging.getLogger(__name__)


def _first_error_detail(
    detail: Any,
    codes: Any,
    field_path: tuple[str, ...] = (),
) -> tuple[str, str]:
    if isinstance(detail, dict):
        for field, value in detail.items():
            nested_codes = codes.get(field) if isinstance(codes, dict) else None
            return _first_error_detail(value, nested_codes, (*field_path, str(field)))
    if isinstance(detail, (list, tuple)):
        if not detail:
            return "validation_error", "Validation failed."
        nested_codes = codes[0] if isinstance(codes, (list, tuple)) and codes else codes
        return _first_error_detail(detail[0], nested_codes, field_path)

    message = str(detail)
    reason = str(codes or "invalid").lower()
    field = field_path[0].lower() if field_path else ""
    if field and not reason.startswith(field):
        reason = f"{field}_{reason}"
    return reason or "validation_error", message


class MadarisBaseException(APIException):

    status_code: int = status.HTTP_500_INTERNAL_SERVER_ERROR
    default_code: str = "internal_error"
    default_detail: str = "An unexpected error occurred."

    def __init__(self, detail: str | None = None, code: str | None = None) -> None:
        resolved_code = code or self.default_code
        super().__init__(detail=detail or self.default_detail, code=resolved_code)
        self.default_code = resolved_code


class ValidationError(MadarisBaseException):
    status_code = status.HTTP_422_UNPROCESSABLE_ENTITY
    default_code = "validation_error"
    default_detail = "Validation failed."


class ClientInputError(MadarisBaseException):

    status_code = status.HTTP_400_BAD_REQUEST
    default_code = "INVALID_INPUT"
    default_detail = "A value in the request could not be read."

    def __init__(self, detail: str | None = None, code: str | None = None, field: str | None = None) -> None:
        super().__init__(detail=detail, code=code)
        message = str(detail or self.default_detail)
        self.field_errors: dict[str, list[str]] | None = {field: [message]} if field else None


class AuthenticationError(MadarisBaseException):
    status_code = status.HTTP_401_UNAUTHORIZED
    default_code = "authentication_error"
    default_detail = "Authentication credentials were not provided or are invalid."


class PermissionDeniedError(MadarisBaseException):
    status_code = status.HTTP_403_FORBIDDEN
    default_code = "permission_denied"
    default_detail = "You do not have permission to perform this action."


class NotFoundError(MadarisBaseException):
    status_code = status.HTTP_404_NOT_FOUND
    default_code = "not_found"
    default_detail = "The requested resource was not found."


class ConflictError(MadarisBaseException):
    status_code = status.HTTP_409_CONFLICT
    default_code = "conflict"
    default_detail = "A conflict occurred with the current state of the resource."


class RateLimitExceededError(MadarisBaseException):
    status_code = status.HTTP_429_TOO_MANY_REQUESTS
    default_code = "rate_limit_exceeded"
    default_detail = "Too many requests. Please try again later."


class TenantSuspendedError(MadarisBaseException):

    status_code = status.HTTP_403_FORBIDDEN
    default_code = "tenant_suspended"
    default_detail = "Write actions are locked due to subscription status."


class ModuleNotEnabled(MadarisBaseException):

    status_code = status.HTTP_403_FORBIDDEN
    default_code = "MODULE_NOT_ENABLED"
    default_detail = "This module is switched off for this madrasa."


class OutOfScopeError(MadarisBaseException):

    status_code = status.HTTP_403_FORBIDDEN
    default_code = "out_of_scope"
    default_detail = "You do not have the required scope to access this resource."


class ImmutableUpdateError(MadarisBaseException):

    status_code = status.HTTP_403_FORBIDDEN
    default_code = "immutable_update"
    default_detail = "This record is immutable and cannot be updated."


class ImmutableDeleteError(MadarisBaseException):

    status_code = status.HTTP_403_FORBIDDEN
    default_code = "immutable_delete"
    default_detail = "This record is immutable and cannot be deleted."


class DuplicateCNICError(MadarisBaseException):

    status_code = status.HTTP_409_CONFLICT
    default_code = "duplicate_cnic"
    default_detail = "A student with this CNIC/B-Form already exists in this institution."


class TrialExpiredError(MadarisBaseException):

    status_code = status.HTTP_402_PAYMENT_REQUIRED
    default_code = "trial_expired"
    default_detail = "Your account is frozen. Please renew your subscription to continue."


class FrozenAccountError(MadarisBaseException):

    status_code = status.HTTP_403_FORBIDDEN
    default_code = "account_frozen"
    default_detail = "Your account is frozen. Premium features are suspended."


def _field_errors(detail: Any, prefix: str = "") -> dict[str, list[str]] | None:
    if not isinstance(detail, dict):
        return None
    out: dict[str, list[str]] = {}

    def walk(value: Any, path: str) -> None:
        if isinstance(value, dict):
            for key, inner in value.items():
                walk(inner, f"{path}.{key}" if path else str(key))
        elif isinstance(value, (list, tuple)):
            if value and all(not isinstance(v, (dict, list, tuple)) for v in value):
                out.setdefault(path or "non_field_errors", []).extend(str(v) for v in value)
            else:
                for index, inner in enumerate(value):
                    walk(inner, f"{path}.{index}" if path else str(index))
        elif value is not None:
            out.setdefault(path or "non_field_errors", []).append(str(value))

    walk(detail, prefix)
    return out or None


def custom_exception_handler(exc: Exception, context: dict) -> None:
    from django.core.exceptions import PermissionDenied as DjangoPermissionDenied
    from django.core.exceptions import ValidationError as DjangoValidationError
    from django.http import Http404

    from apps.common.responses import error_response

    request = context.get("request")
    correlation_id = getattr(request, "request_id", None)

    from django.db.models import ProtectedError, RestrictedError

    if isinstance(exc, (ProtectedError, RestrictedError)):
        logger.info("Delete refused: protected records depend on it request_id=%s", correlation_id)
        return error_response(
            code="conflict",
            message="This record has history that must be kept, so it cannot be deleted.",
            http_status=status.HTTP_409_CONFLICT,
            correlation_id=correlation_id,
        )

    if isinstance(exc, IntegrityError):
        logger.warning(
            "Database constraint conflict request_id=%s",
            correlation_id,
            exc_info=(type(exc), exc, exc.__traceback__),
        )
        return error_response(
            code="conflict",
            message="The request conflicts with the current resource state.",
            http_status=status.HTTP_409_CONFLICT,
            correlation_id=correlation_id,
        )

    if isinstance(exc, DjangoValidationError):
        logger.info("Client input refused by Django validation request_id=%s", correlation_id)
        detail = exc.message_dict if hasattr(exc, "error_dict") else {"non_field_errors": exc.messages}
        return error_response(
            code="INVALID_INPUT",
            message="A value in the request could not be read.",
            http_status=status.HTTP_400_BAD_REQUEST,
            field_errors=_field_errors(detail),
            correlation_id=correlation_id,
        )

    response = exception_handler(exc, context)

    if response is not None:
        if isinstance(exc, Http404):
            code = "not_found"
        elif isinstance(exc, DjangoPermissionDenied):
            code = "permission_denied"
        else:
            code = getattr(exc, "default_code", None) or "invalid"
        detail = response.data
        field_errors = getattr(exc, "field_errors", None)

        if isinstance(detail, dict) and "detail" in detail:
            message = str(detail["detail"])
        elif isinstance(exc, APIException) and hasattr(exc, "get_codes") and isinstance(
            detail, (dict, list)
        ):
            code, message = _first_error_detail(detail, exc.get_codes())
            field_errors = field_errors or _field_errors(detail)
        elif isinstance(detail, list):
            message = str(detail[0]) if detail else "An error occurred."
        else:
            message = str(detail)

        if hasattr(exc, "response_data"):
            data = exc.response_data
        else:
            data = detail if isinstance(detail, (dict, list)) else None
        wrapped = error_response(
            code=code,
            message=message,
            http_status=response.status_code,
            data=data,
            field_errors=field_errors,
            correlation_id=correlation_id,
        )
        for header, value in response.items():
            wrapped[header] = value
        return wrapped

    logger.error(
        "Unhandled exception request_id=%s: %s",
        correlation_id,
        exc,
        exc_info=(type(exc), exc, exc.__traceback__),
    )
    return error_response(
        code="internal_error",
        message="An unexpected error occurred.",
        http_status=500,
        correlation_id=correlation_id,
    )
