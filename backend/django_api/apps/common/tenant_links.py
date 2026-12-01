from __future__ import annotations

from collections.abc import Iterable
from typing import Any, ClassVar

from django.db import migrations, models


class CrossMadrasaLink(ValueError):
    """Cross madrasa link."""


def fill_tenant_from_parent(model: type[models.Model], objs: Iterable[models.Model]) -> None:
    return None


class ParentTenantQuerySet(models.QuerySet):

    def bulk_create(self, objs: Iterable[models.Model], *args: Any, **kwargs: Any) -> list[models.Model]:
        return []


ParentTenantManager = models.Manager.from_queryset(ParentTenantQuerySet)


class ParentTenantMixin:

    TENANT_PARENT: ClassVar[str] = ""

    def save(self, *args: Any, **kwargs: Any) -> None:
        return None


class TypedLinkMixin:

    TYPED_LINKS: ClassVar[dict[str, tuple[str, dict[str, str]]]] = {}

    def sync_typed_links(self) -> set[str]:
        return set()

    def save(self, *args: Any, **kwargs: Any) -> None:
        return None


def typed_link_check(type_field: str, id_field: str, kinds: dict[str, str], *, name: str,
                     nullable: bool = False) -> models.CheckConstraint:
    return None


def composite_fk(table: str, name: str, column: str, parent_table: str) -> migrations.RunSQL:
    return None


def plain_fk(table: str, name: str, column: str, target_table: str) -> migrations.RunSQL:
    return None


def plain_id_to_fk(model_name: str, name: str, field: models.Field, *, table: str, target_table: str,
                   constraint: str, create_index: bool = True) -> migrations.SeparateDatabaseAndState:
    return None


def backfill_tenant(table: str, parent_column: str, parent_table: str, *, required: bool) -> migrations.RunPython:
    return None


def fill_typed_links(table: str, type_column: str, id_column: str, kinds: dict[str, str]) -> migrations.RunSQL:
    return None


def validation_sql(table: str, parent_column: str, parent_table: str) -> str:
    return ""


def null_tenant_trigger(table: str, parent_column: str, parent_table: str) -> migrations.RunSQL:
    return None


NULL_TENANT_FUNCTION_SQL = """
CREATE OR REPLACE FUNCTION r120_child_tenant_null_check() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  parent_tenant uuid;
BEGIN
  IF NEW.tenant_id IS NULL THEN
    EXECUTE format('SELECT tenant_id FROM %I WHERE id = $1', TG_ARGV[0])
      INTO parent_tenant USING (to_jsonb(NEW) ->> TG_ARGV[1])::uuid;
    IF parent_tenant IS NOT NULL THEN
      RAISE EXCEPTION '%: a row of madrasa % must carry its madrasa', TG_TABLE_NAME, parent_tenant
        USING ERRCODE = '23503';
    END IF;
  END IF;
  RETURN NEW;
END $$;
"""


PLAIN_ID_ALLOWLIST: dict[tuple[str, str], str] = {}

TENANT_COLUMN_EXEMPT: dict[str, str] = {}
