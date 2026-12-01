from __future__ import annotations

import re
from dataclasses import dataclass


MONEY_WORDS = re.compile(r"amount|fee|total|paid|balance|price|discount|fine|salary|charge", re.I)
MAX_ROWS_PER_RULE = 500


@dataclass(frozen=True)
class Finding:

    table: str
    row_id: str
    rule: str
    detail: str


def scan() -> list[Finding]:
    return []
