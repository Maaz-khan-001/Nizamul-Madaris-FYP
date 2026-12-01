from __future__ import annotations

import os
import sys
from typing import Any

from django.core.exceptions import ImproperlyConfigured

ROLES = ("app", "owner", "platform")
DEV_ROLE_NAMES = {"app": "app_user", "owner": "owner_user", "platform": "platform_user"}

OWNER_COMMANDS = frozenset({"migrate", "makemigrations", "sqlmigrate", "showmigrations", "squashmigrations"})
BOOTSTRAP_COMMANDS = frozenset({"test"})


def default_role(argv: list[str] | None = None, environ: dict[str, str] | None = None) -> str:
    raise NotImplementedError  # TODO: implement


def role_login(env: Any, role: str, *, production: bool) -> tuple[str, str]:
    raise NotImplementedError  # TODO: implement


def build_databases(env: Any, *, split: bool, production: bool) -> dict[str, dict[str, Any]]:
    raise NotImplementedError  # TODO: implement
