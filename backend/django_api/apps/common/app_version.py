from __future__ import annotations

import logging
import re

from django.core.checks import Error, Tags, register


logger = logging.getLogger(__name__)

HEADER = "X-App-Version"
_VERSION = re.compile(
    r"^\s*([0-9]{1,9})(?:\.([0-9]{1,9}))?(?:\.([0-9]{1,9}))?(?:-[0-9A-Za-z.\-]+)?(?:\+[0-9A-Za-z.\-]*)?\s*$"
)
API_PREFIX = "/api/"


@register(Tags.compatibility)
def check_min_app_version(app_configs=None, **kwargs) -> list[Error]:
    return []


def parse_version(value: str) -> tuple[int, int, int]:
    match = _VERSION.match(value or "")
    if not match:
        raise ValueError(f"not a version: {value!r}")
    major, minor, patch = (int(part or 0) for part in match.groups())
    return major, minor, patch


class AppVersionMiddleware:

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        refusal = self._check(request)
        return refusal if refusal is not None else self.get_response(request)

    @staticmethod
    def _check(request):
        return None
