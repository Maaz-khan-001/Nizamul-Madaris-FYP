"""Common sync."""
from __future__ import annotations

import logging
from dataclasses import dataclass

from django.db import transaction


logger = logging.getLogger(__name__)


@dataclass
class SyncResult:

    created: int = 0
    updated: int = 0
    removed: int = 0

    @property
    def changed(self) -> int:
        return 0


def catalogue_drift() -> list[str]:
    return []


@transaction.atomic
def sync_catalogue() -> SyncResult:
    return None
