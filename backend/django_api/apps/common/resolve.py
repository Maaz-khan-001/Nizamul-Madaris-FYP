from __future__ import annotations

import logging
import uuid
from typing import Any, Iterable

from django.core.exceptions import ImproperlyConfigured
from django.db.models import Model, Q, QuerySet
from rest_framework import serializers
from rest_framework.exceptions import ErrorDetail

from apps.common.exceptions import NotFoundError
from apps.common.id_classification import MODELS
from apps.common.parsers import parse_uuid

logger = logging.getLogger(__name__)

NOT_IN_MADRASA = "Not found in this madrasa."
SUBJECT = "@subject"


def rule_for(model: type[Model]) -> dict[str, Any]:
    rule = MODELS.get(model._meta.label)
    if rule is None:
        raise ImproperlyConfigured(f"{model._meta.label} is not in apps/common/id_classification.py MODELS")
    return rule


def _path_q(path: str, value: Any, subject_type: str) -> Q:
    if path == "self":
        return Q(pk=value)
    if path.endswith(SUBJECT):
        prefix = path[: -len(SUBJECT)]
        return Q(**{f"{prefix}subject_type": subject_type, f"{prefix}subject_id": value})
    field = path if path.endswith("_id") else f"{path}_id"
    return Q(**{field: value})


def madrasa_q(model: type[Model], tenant_id: Any) -> Q:
    path = rule_for(model).get("madrasa")
    if not path:
        raise ImproperlyConfigured(f"{model._meta.label} has no madrasa path (class {rule_for(model)['class']})")
    return _path_q(path, tenant_id, "tenant")


def _split(model_or_queryset: Any) -> tuple[type[Model], QuerySet]:
    if isinstance(model_or_queryset, QuerySet):
        return model_or_queryset.model, model_or_queryset
    return model_or_queryset, model_or_queryset._default_manager.all()


def _live(queryset: QuerySet, include_deleted: bool) -> QuerySet:
    names = {f.name for f in queryset.model._meta.concrete_fields}
    if "deleted_at" in names and not include_deleted:
        queryset = queryset.filter(deleted_at__isnull=True)
    return queryset


def _tenant_id(source: Any) -> uuid.UUID:
    return None


def in_madrasa(model_or_queryset: Any, request_or_tenant: Any, *, include_deleted: bool = False) -> QuerySet:
    model, queryset = _split(model_or_queryset)
    if rule_for(model)["class"] != "madrasa":
        raise ImproperlyConfigured(
            f"{model._meta.label} is {rule_for(model)['class']} data: use get_reference, get_own or cross_madrasa"
        )
    return _live(queryset.filter(madrasa_q(model, _tenant_id(request_or_tenant))), include_deleted)


def _shape(queryset: QuerySet, select_related: Iterable[str], for_update: bool) -> QuerySet:
    related = tuple(select_related)
    if related:
        queryset = queryset.select_related(*related)
    if for_update:
        queryset = queryset.select_for_update(of=("self",)) if related else queryset.select_for_update()
    return queryset


def _uuid_or_none(raw: Any) -> uuid.UUID | None:
    if isinstance(raw, uuid.UUID):
        return raw
    try:
        return uuid.UUID(str(raw).strip())
    except (AttributeError, TypeError, ValueError):
        return None


def get_in_madrasa(
    model_or_queryset: Any,
    request_or_tenant: Any,
    pk: Any,
    *,
    field: str = "pk",
    select_related: Iterable[str] = (),
    for_update: bool = False,
    include_deleted: bool = False,
) -> Any:
    value = _uuid_or_none(pk)
    queryset = in_madrasa(model_or_queryset, request_or_tenant, include_deleted=include_deleted)
    if value is None:
        raise NotFoundError()
    try:
        return _shape(queryset, select_related, for_update).get(**{field: value})
    except queryset.model.DoesNotExist:
        raise NotFoundError() from None


def _not_found(name: str) -> serializers.ValidationError:
    return serializers.ValidationError({name: [ErrorDetail(NOT_IN_MADRASA, code="does_not_exist")]})


def resolve_body_id(
    model_or_queryset: Any,
    request_or_tenant: Any,
    raw: Any,
    *,
    name: str,
    required: bool = True,
    select_related: Iterable[str] = (),
    for_update: bool = False,
    include_deleted: bool = False,
) -> Any:
    value = parse_uuid(raw, name, required=required)
    if value is None:
        return None
    queryset = in_madrasa(model_or_queryset, request_or_tenant, include_deleted=include_deleted)
    try:
        return _shape(queryset, select_related, for_update).get(pk=value)
    except queryset.model.DoesNotExist:
        raise _not_found(name) from None


class MadrasaScopedRelatedField(serializers.PrimaryKeyRelatedField):

    default_error_messages = {
        "does_not_exist": NOT_IN_MADRASA,
        "invalid_id": "Must be a valid id (UUID).",
        "incorrect_type": "Must be a valid id (UUID).",
    }

    def __init__(
        self, model: type[Model] | None = None, include_deleted: bool = False, pk_only: bool = False, **kwargs: Any
    ) -> None:
        if model is not None and "queryset" not in kwargs and not kwargs.get("read_only"):
            kwargs["queryset"] = model._default_manager.all()
        self.include_deleted = include_deleted
        self.pk_only = pk_only
        super().__init__(**kwargs)

    def get_queryset(self) -> QuerySet:
        queryset = super().get_queryset()
        source = self.context.get("tenant") or getattr(self.context.get("request"), "tenant", None)
        if source is None:
            return queryset.none()
        return in_madrasa(queryset, source, include_deleted=self.include_deleted)

    def to_internal_value(self, data: Any) -> Any:
        if _uuid_or_none(data) is None or isinstance(data, bool):
            self.fail("invalid_id")
        record = super().to_internal_value(data)
        return record.pk if self.pk_only else record


def reference_rows(model_or_queryset: Any, request_or_tenant: Any = None, *, active_only: bool = True) -> QuerySet:
    return None


class ReferenceRelatedField(serializers.PrimaryKeyRelatedField):

    default_error_messages = {
        "does_not_exist": "Not found.",
        "invalid_id": "Must be a valid id (UUID).",
        "incorrect_type": "Must be a valid id (UUID).",
    }

    def __init__(self, model: type[Model] | None = None, pk_only: bool = False, **kwargs: Any) -> None:
        if model is not None and "queryset" not in kwargs and not kwargs.get("read_only"):
            kwargs["queryset"] = model._default_manager.all()
        self.pk_only = pk_only
        super().__init__(**kwargs)

    def get_queryset(self) -> QuerySet:
        source = self.context.get("tenant") or getattr(self.context.get("request"), "tenant", None)
        return reference_rows(super().get_queryset(), source)

    def to_internal_value(self, data: Any) -> Any:
        if _uuid_or_none(data) is None or isinstance(data, bool):
            self.fail("invalid_id")
        record = super().to_internal_value(data)
        return record.pk if self.pk_only else record


def get_reference(
    model_or_queryset: Any,
    request_or_tenant: Any,
    pk: Any,
    *,
    name: str | None = None,
    active_only: bool = True,
) -> Any:
    return None


def get_own(
    model_or_queryset: Any,
    user: Any,
    pk: Any,
    *,
    name: str | None = None,
    for_update: bool = False,
    include_deleted: bool = False,
) -> Any:
    return None


def cross_madrasa(
    model_or_queryset: Any,
    *,
    reason: str,
    actor: Any = None,
    route: str | None = None,
    include_deleted: bool = False,
) -> QuerySet:
    return None


PLATFORM_ALIAS_REASONS = frozenset({
    "platform_admin", "platform_billing", "scheduled_job", "student_identity_lookup", "link_code",
})


def platform_alias(reason: str, *, actor: Any = None, route: str | None = None) -> str:
    from django.conf import settings

    from apps.common.db_context import grant_platform

    if reason not in PLATFORM_ALIAS_REASONS:
        raise ImproperlyConfigured(f"{reason!r} may not use the platform database alias")
    grant_platform(reason, actor=actor, route=route)
    return getattr(settings, "PLATFORM_DB_ALIAS", "platform")
