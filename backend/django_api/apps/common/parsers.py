from __future__ import annotations

import datetime
import re
import uuid
from typing import Any, Mapping

from apps.common.exceptions import ClientInputError

DEFAULT_PER_PAGE = 20
MAX_PER_PAGE = 100


_ASCII_INT = re.compile(r"[+-]?[0-9]{1,18}")


def ascii_int(raw: Any) -> int | None:
    if raw is None or isinstance(raw, bool):
        return None
    if isinstance(raw, int):
        return raw
    text = str(raw).strip()
    if not _ASCII_INT.fullmatch(text):
        return None
    return int(text)


def _blank(raw: Any) -> bool:
    return raw is None or (isinstance(raw, str) and raw.strip() == "")


def parse_uuid(raw: Any, name: str, *, required: bool = True, default: uuid.UUID | None = None) -> uuid.UUID | None:
    if isinstance(raw, uuid.UUID):
        return raw
    if _blank(raw):
        if default is not None or not required:
            return default
        raise ClientInputError(f"{name} is required.", code="INVALID_ID", field=name)
    try:
        return uuid.UUID(str(raw).strip())
    except (AttributeError, TypeError, ValueError):
        raise ClientInputError(f"{name} must be a valid id (UUID).", code="INVALID_ID", field=name) from None


def parse_int(
    raw: Any,
    name: str,
    *,
    default: int | None = None,
    minimum: int | None = None,
    maximum: int | None = None,
    code: str = "INVALID_INTEGER",
) -> int | None:
    return None


def parse_page_params(
    query_params: Mapping[str, Any],
    *,
    default_per_page: int = DEFAULT_PER_PAGE,
    max_per_page: int = MAX_PER_PAGE,
) -> tuple[int, int]:
    page = parse_int(query_params.get("page"), "page", default=1, minimum=1, code="INVALID_PAGE")
    per_page = parse_int(
        query_params.get("per_page"), "per_page", default=default_per_page,
        minimum=1, maximum=max_per_page, code="INVALID_PER_PAGE",
    )
    return page, per_page


def parse_date(raw: Any, name: str, *, required: bool = False, default: datetime.date | None = None) -> datetime.date | None:
    return None
