from __future__ import annotations

import uuid
from typing import Any

from django.db.models import QuerySet

from apps.discovery.models import UserFavourite
from apps.identity.models import User
from apps.tenants.models import MadrasaProfile


class MadrasaDiscoveryService:

    @staticmethod
    def get_public_base_queryset() -> QuerySet[MadrasaProfile]:
        return None

    @classmethod
    def search(
        cls,
        params: dict[str, Any],
        user: User | None = None,
        page: int = 1,
        per_page: int = 20,
    ) -> tuple[list[MadrasaProfile], int, set[uuid.UUID]]:
        return ()

    @classmethod
    def get_public_detail(
        cls,
        tenant_id: uuid.UUID | str,
        user: User | None = None,
    ) -> tuple[MadrasaProfile, bool]:
        return ()


class FavouriteService:

    @staticmethod
    def list_favourites(
        user: User,
        page: int = 1,
        per_page: int = 20,
    ) -> tuple[list[UserFavourite], int]:
        return ()

    @staticmethod
    def add_favourite(user: User, tenant_id: uuid.UUID | str) -> UserFavourite:
        return None

    @staticmethod
    def remove_favourite(user: User, tenant_id: uuid.UUID | str) -> bool:
        return False

    @staticmethod
    def is_favourited(user: User, tenant_id: uuid.UUID | str) -> bool:
        try:
            t_uuid = uuid.UUID(str(tenant_id))
        except (ValueError, TypeError):
            return False

        return UserFavourite.objects.filter(user=user, tenant_id=t_uuid).exists()
