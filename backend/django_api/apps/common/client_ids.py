from __future__ import annotations

import uuid
from typing import Any

from django.db import models
from django.db.models import QuerySet

from apps.common.exceptions import ConflictError

_PK_CONSTRAINTS: dict[str, str | None] = {}


class ClientIdConflict(ConflictError):

    default_code = "CLIENT_ID_CONFLICT"
    default_detail = "This record id is already in use. Create the record again on the device to get a new id."

    def __init__(self, detail: str | None = None, code: str | None = None) -> None:
        super().__init__(detail=None, code=None)
        self.response_data = None


class ClientIdReplay(Exception):

    def __init__(self, instance: models.Model) -> None:
        super().__init__("late replay of a phone-made id")
        self.instance = instance


def parse_client_id(value: Any) -> uuid.UUID | None:
    return None


def existing_for_client_id(
    model: type[models.Model],
    client_id: uuid.UUID,
    *,
    tenant,
    created_by,
    lookup: QuerySet | None = None,
) -> models.Model | None:
    return None


def create_with_client_id(
    model: type[models.Model],
    client_id: uuid.UUID | None,
    *,
    tenant,
    created_by,
    lookup: QuerySet | None = None,
    **fields: Any,
) -> tuple[models.Model, bool]:
    return ()
