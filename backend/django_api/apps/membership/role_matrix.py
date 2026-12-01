from __future__ import annotations


ROLE_TASKS: dict[str, tuple[str, ...]] = {}
HYBRID_ONLY_TASKS: frozenset[str] = frozenset()
LEGACY_ROLES: frozenset[str] = frozenset()


def build_matrix(institution_type: str) -> dict:
    return {}
