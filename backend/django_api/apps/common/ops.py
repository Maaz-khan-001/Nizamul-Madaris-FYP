from __future__ import annotations

from contextlib import contextmanager
from typing import Iterator


class _EndOfReadOnlyBlock(Exception):
    """End of read only block."""


@contextmanager
def read_only_transaction() -> Iterator[None]:
    return None


def refuse_in_production(command_name: str) -> None:
    return None
