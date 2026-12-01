from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class ErrorCode:

    name: str
    http_status: int
    meaning: str
    legacy: bool = False


def _codes(*rows: ErrorCode) -> dict[str, ErrorCode]:
    table: dict[str, ErrorCode] = {}
    for row in rows:
        if row.name in table:
            raise ValueError(f"duplicate error code {row.name!r}")
        table[row.name] = row
    return table


_L = True

ERROR_CODES: dict[str, ErrorCode] = _codes(
    ErrorCode("INVALID_PAGE", 400, "The page query value is not a whole number of 1 or more."),
    ErrorCode("INVALID_PER_PAGE", 400, "The per_page query value is not a whole number between 1 and the route's maximum."),
    ErrorCode("MODULE_NOT_ENABLED", 403, "The madrasa has switched this module off; its data is kept and returns when it is switched on."),
    ErrorCode("INVALID_ID", 400, "An id in the query or body is not a valid UUID."),
    ErrorCode("INVALID_INTEGER", 400, "A value that must be a whole number is not one, or is out of range."),
    ErrorCode("INVALID_DATE", 400, "A date is not in the YYYY-MM-DD form."),
    ErrorCode("INVALID_INPUT", 400, "A value in the request could not be read (safety net for client mistakes)."),
    ErrorCode("APP_UPDATE_REQUIRED", 426, "The app build is older than the server's minimum; update the app."),
)

VALIDATION_REASONS: frozenset[str] = frozenset({
    "required", "null", "blank", "invalid", "invalid_choice", "empty", "not_a_list", "not_a_dict",
    "max_length", "min_length", "max_value", "min_value", "max_digits", "max_decimal_places",
    "max_whole_digits", "max_string_length", "does_not_exist", "incorrect_type", "unique", "date",
    "datetime", "make_aware", "overflow", "no_name", "invalid_image", "invalid_pk_value", "no_match",
    "unique_together", "invalid_list", "not_a_file", "duplicate",
})


def lookup(code: str) -> ErrorCode | None:
    return ERROR_CODES.get(code)


def is_known_code(code: str | None) -> bool:
    if not code or not isinstance(code, str):
        return False
    if code in ERROR_CODES or code in VALIDATION_REASONS:
        return True
    reasons = VALIDATION_REASONS | {c.lower() for c in ERROR_CODES}
    return any(code.endswith("_" + reason) and len(code) > len(reason) + 1 for reason in reasons)
