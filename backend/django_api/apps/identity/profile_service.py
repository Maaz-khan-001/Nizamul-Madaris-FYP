from __future__ import annotations

from typing import TYPE_CHECKING, Any

from django.core.cache import cache


if TYPE_CHECKING:
    from apps.identity.models import User

REAUTH_TTL_SECONDS = 300


class ProfileService:

    @staticmethod
    def build_me_payload(user: "User", tenant_id: str | None = None) -> dict[str, Any]:
        return {}

    @staticmethod
    def issue_reauth_token(user: "User", password: str | None = None) -> dict:
        return {}

    @staticmethod
    def consume_reauth_token(user: "User", token: str) -> bool:
        key = f"reauth:{user.id}:{token}"
        if cache.get(key):
            cache.delete(key)
            return True
        return False
