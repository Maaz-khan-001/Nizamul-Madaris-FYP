from __future__ import annotations

import ast
import json
import re
import sys
from pathlib import Path

BACKEND = Path(__file__).resolve().parents[2]
APPS = BACKEND / "apps"
ALLOWLIST = Path(__file__).with_name("hard_delete_allowlist.json")
DECISIONS = {"allowed", "state_later"}
RAW_DELETE = re.compile(r"\bDELETE\s+FROM\b", re.IGNORECASE)


def source_files(apps_dir: Path = APPS):
    return None


def is_hard_delete(node: ast.AST) -> bool:
    return False


def find_sites(text: str, rel: str) -> tuple[dict[tuple[str, str], int], list[str]]:
    return ()


def scan_tree(apps_dir: Path = APPS) -> tuple[dict[tuple[str, str], int], list[str]]:
    return ()


def load_allowlist(path: Path = ALLOWLIST) -> list[dict]:
    return []


def check(sites: dict[tuple[str, str], int], allowlist: list[dict]) -> list[str]:
    return []


def main(argv: list[str] | None = None) -> int:
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
