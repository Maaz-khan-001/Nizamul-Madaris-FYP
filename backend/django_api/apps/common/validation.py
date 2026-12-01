from __future__ import annotations

import uuid

from rest_framework.exceptions import ValidationError


def positive_int_query(
    query_params,
    name: str,
    *,
    default: int,
    maximum: int | None = None,
) -> int:
    raw_value = query_params.get(name, default)
    try:
        value = int(raw_value)
    except (TypeError, ValueError) as exc:
        raise ValidationError({name: ["Must be a positive integer."]}) from exc
    if value < 1:
        raise ValidationError({name: ["Must be a positive integer."]})
    return min(value, maximum) if maximum is not None else value


def uuid_value(raw_value, name: str, *, default=None) -> uuid.UUID:
    if raw_value in (None, ""):
        if default is not None:
            return default
        raise ValidationError({name: ["This field is required."]})
    try:
        return uuid.UUID(str(raw_value))
    except (AttributeError, TypeError, ValueError) as exc:
        raise ValidationError({name: ["Must be a valid UUID."]}) from exc
