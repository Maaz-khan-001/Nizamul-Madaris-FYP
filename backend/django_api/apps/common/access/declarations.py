"""Common declarations."""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any, Union

from apps.common.access import catalogue
from apps.common.access.modules import MODULES

ACTION_GROUPS = frozenset({"read", "daily_work", "growth", "billing", "support"})


@dataclass(frozen=True)
class Rule:

    module: str | None = field(default=None, kw_only=True)
    action_group: str | None = field(default=None, kw_only=True)

    def __post_init__(self) -> None:
        if self.action_group is not None and self.action_group not in ACTION_GROUPS:
            raise ValueError(f"unknown action group {self.action_group!r}; use one of {sorted(ACTION_GROUPS)}")
        if self.module is not None and self.module not in MODULES:
            raise ValueError(f"unknown module {self.module!r}; use one of {sorted(MODULES)}")


@dataclass(frozen=True, init=False)
class Requires(Rule):

    codes: tuple[str, ...] = ()

    def __init__(self, *codes: str, module: str | None = None, action_group: str | None = None) -> None:
        if not codes:
            raise ValueError("Requires() needs at least one permission code")
        unknown = [c for c in codes if c not in catalogue.PERMISSIONS_BY_CODE]
        if unknown:
            raise ValueError(f"unknown permission code(s) {unknown}: add them to apps/common/access/catalogue.py")
        kinds = {catalogue.PERMISSIONS_BY_CODE[c].is_platform for c in codes}
        if len(kinds) > 1:
            raise ValueError("Requires() may not mix platform and madrasa permissions")
        object.__setattr__(self, "codes", tuple(codes))
        object.__setattr__(self, "module", module)
        object.__setattr__(self, "action_group", action_group)
        self.__post_init__()

    @property
    def is_platform(self) -> bool:
        return catalogue.PERMISSIONS_BY_CODE[self.codes[0]].is_platform


@dataclass(frozen=True)
class Public(Rule):

    reason: str = ""

    def __post_init__(self) -> None:
        if not self.reason.strip():
            raise ValueError("Public() needs a reason")
        super().__post_init__()


@dataclass(frozen=True)
class OwnRecordsOnly(Rule):

    reason: str = ""
    ignore_non_member_header: bool = field(default=False, kw_only=True)

    def __post_init__(self) -> None:
        if not self.reason.strip():
            raise ValueError("OwnRecordsOnly() needs a reason")
        super().__post_init__()


Declaration = Union[Rule, dict[str, Rule]]

_VIEWSET_ACTIONS_BY_METHOD = {"options": "metadata"}


def declared_access(view_cls: type) -> Declaration | None:
    return getattr(view_cls, "access", None)


def rule_for(view: Any, method: str) -> Rule | None:
    return None


def covers(view_cls: type, methods: tuple[str, ...], actions: tuple[tuple[str, str], ...] = ()) -> list[str]:
    return []


WRITE_METHODS = frozenset({"post", "put", "patch", "delete"})


def single_rule_problem(view_cls: type, methods: tuple[str, ...], actions: tuple[tuple[str, str], ...] = ()) -> str | None:
    access = declared_access(view_cls)
    if not isinstance(access, Requires):
        return None
    writes = sorted(m for m in methods if m.lower() in WRITE_METHODS)
    if not writes:
        return None
    return (
        f"one Requires{access.codes} covers every method, but the route has write methods {writes}: "
        "declare a dict with one rule per method"
    )
