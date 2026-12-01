from __future__ import annotations

import datetime
from typing import TYPE_CHECKING, Any

from rest_framework import status
from rest_framework.response import Response

if TYPE_CHECKING:
    from django.http import JsonResponse


def _now_utc() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def _error_body(
    code: str,
    message: str,
    data: Any = None,
    field_errors: dict | None = None,
    correlation_id: str | None = None,
) -> dict:
    return {
        "success": False,
        "data": data,
        "error": {
            "code": code,
            "message": message,
            "field_errors": field_errors,
            "correlation_id": correlation_id,
        },
        "message": None,
        "meta": None,
        "timestamp": _now_utc(),
    }


def success_response(
    data: Any = None,
    message: str | None = None,
    http_status: int = status.HTTP_200_OK,
    meta: dict | None = None,
) -> Response:
    payload: dict = {
        "success": True,
        "data": data,
        "error": None,
        "message": message,
        "meta": meta,
        "timestamp": _now_utc(),
    }
    return Response(payload, status=http_status)


def error_response(
    code: str,
    message: str,
    http_status: int = status.HTTP_400_BAD_REQUEST,
    data: Any = None,
    correlation_id: str | None = None,
    field_errors: dict | None = None,
) -> Response:
    return Response(
        _error_body(code, message, data, field_errors, correlation_id),
        status=http_status,
    )


def middleware_error_response(
    code: str,
    message: str,
    http_status: int = 403,
    data: Any = None,
    correlation_id: str | None = None,
) -> "JsonResponse":
    from django.http import JsonResponse

    return JsonResponse(_error_body(code, message, data, None, correlation_id), status=http_status)
