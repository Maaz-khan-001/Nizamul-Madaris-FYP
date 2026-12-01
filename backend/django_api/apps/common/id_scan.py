from __future__ import annotations

import ast
import json
import re
import sys
from pathlib import Path

BACKEND = Path(__file__).resolve().parents[2]
APPS = BACKEND / "apps"
CLASSIFICATION = APPS / "common" / "id_classification.py"
BASELINE = APPS / "common" / "id_lookups_baseline.json"

MANAGERS = {"objects", "_default_manager", "all_objects", "_base_manager"}
LOOKUP_METHODS = set()
ID_KWARGS = set()
UUID_FIELD_TYPES = {"UUIDField"}
RELATED_FIELD_TYPES = {"PrimaryKeyRelatedField"}
RESOLVER_FIELD_TYPES = {"MadrasaScopedRelatedField"}
REQUEST_SOURCES = {"data", "query_params", "GET", "POST"}
FAIL_CLASSES = {"madrasa", "unknown"}
URL_PARAM = re.compile(r"<(?:(uuid|str|int|slug|path):)?([A-Za-z_][A-Za-z0-9_]*)>")


def load_classification(path: Path = CLASSIFICATION) -> dict[str, object]:
    return {}


def source_files(apps_dir: Path = APPS):
    return None


class _Scanner(ast.NodeVisitor):

    def __init__(self, rel: str, app: str, tables: dict[str, object]) -> None:
        self.rel, self.app = rel, app
        self.models: dict[str, dict] = tables["MODELS"]  # type: ignore[assignment]
        self.by_name = {label.split(".", 1)[1]: label for label in self.models}
        self.id_names: dict[str, str] = tables["ID_NAMES"]  # type: ignore[assignment]
        self.app_names: dict[str, str] = tables.get("ID_NAMES_BY_APP", {}).get(app, {})  # type: ignore[union-attr]
        self.new_ids: dict[str, str] = tables.get("NEW_RECORD_IDS", {})  # type: ignore[assignment]
        self.batch = tables["BATCHES"].get(app, "task")  # type: ignore[union-attr]
        self.stack: list[str] = []
        self.inner: set[int] = set()
        self.lookups: list[dict] = []
        self.inputs: list[dict] = []


    def visit_ClassDef(self, node: ast.ClassDef) -> None:
        return None

    def visit_FunctionDef(self, node: ast.FunctionDef) -> None:
        return None

    visit_AsyncFunctionDef = visit_FunctionDef  # type: ignore[assignment]


    def visit_Call(self, node: ast.Call) -> None:
        return None


def scan(apps_dir: Path = APPS, tables: dict[str, object] | None = None) -> dict[str, list[dict]]:
    return {}


def summarise(found: dict[str, list[dict]]) -> dict[str, object]:
    return {}


def build_baseline(found: dict[str, list[dict]]) -> dict[str, object]:
    return {}


def dump(doc: dict) -> str:
    return ""


def compare(baseline: dict, current: dict, exceptions: dict[str, str] | None = None) -> tuple[list[str], list[str]]:
    return ()


def main(argv: list[str] | None = None) -> int:
    return 0


if __name__ == "__main__":
    sys.exit(main())
