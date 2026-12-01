from __future__ import annotations

import re
import sys
from pathlib import Path

BACKEND = Path(__file__).resolve().parents[2]
APPS = BACKEND / "apps"

PROTECTED: dict[str, str] = {
    "AuditLog": "audit_auditlog",
    "DomainEvent": "domain_events",
}
MANAGERS = {"objects", "_default_manager", "_base_manager", "all_objects"}
BULK_METHODS = {"update", "delete", "bulk_create", "bulk_update", "update_or_create", "raw"}

ALLOWED: dict[tuple[str, str, str], str] = {
    ("common/tasks.py", "DomainEvent", "bulk_update"): "outbox dispatcher claims its batch (status, lease)",
}

_TABLES = "|".join(sorted(PROTECTED.values()))
RAW_SQL = re.compile(
    rf"\b(?:UPDATE|DELETE\s+FROM|TRUNCATE(?:\s+TABLE)?|ALTER\s+TABLE)\s+\"?(?:{_TABLES})\b",
    re.IGNORECASE,
)


def source_files(apps_dir: Path = APPS):
    return None


def scan_source(text: str, rel: str) -> list[str]:
    return []


def scan(apps_dir: Path = APPS) -> list[str]:
    return []


def main(argv: list[str] | None = None) -> int:
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
