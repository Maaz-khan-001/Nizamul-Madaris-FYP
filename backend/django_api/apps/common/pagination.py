from __future__ import annotations

import math
from typing import Any, Callable, Sequence

from rest_framework.pagination import BasePagination
from rest_framework.request import Request
from rest_framework.response import Response

from apps.common.parsers import DEFAULT_PER_PAGE, MAX_PER_PAGE, parse_page_params
from apps.common.responses import success_response


def page_meta(page: int, per_page: int, total: int) -> dict[str, int]:
    return {
        "page": page,
        "per_page": per_page,
        "total": total,
        "total_pages": math.ceil(total / per_page) if per_page > 0 else 0,
    }


class StandardPagination(BasePagination):

    default_per_page: int = DEFAULT_PER_PAGE
    max_per_page: int = MAX_PER_PAGE

    def __init__(self) -> None:
        self.page = 1
        self.per_page = self.default_per_page
        self.total = 0

    @classmethod
    def from_request(cls, request: Request) -> "StandardPagination":
        pager = cls()
        pager.page, pager.per_page = parse_page_params(
            request.query_params, default_per_page=cls.default_per_page, max_per_page=cls.max_per_page
        )
        return pager

    @property
    def offset(self) -> int:
        return (self.page - 1) * self.per_page

    def slice(self, items: Any) -> list:
        self.total = len(items) if isinstance(items, (list, tuple)) else items.count()
        if self.offset >= self.total:
            return []
        return list(items[self.offset : self.offset + self.per_page])

    def meta(self) -> dict[str, int]:
        return page_meta(self.page, self.per_page, self.total)

    def response(self, data: Sequence, total: int | None = None, message: str | None = None) -> Response:
        if total is not None:
            self.total = total
        rows = list(data) if isinstance(data, (list, tuple)) else data
        return success_response(data=rows, message=message, meta=self.meta())

    def paginate_queryset(self, queryset, request, view=None):
        fresh = self.from_request(request)
        self.page, self.per_page = fresh.page, fresh.per_page
        return self.slice(queryset)

    def get_paginated_response(self, data):
        return self.response(data)


class LookupPagination(StandardPagination):

    default_per_page = 500
    max_per_page = 500


def paginated_list(
    request: Request,
    items: Any,
    *,
    serializer_class: type | None = None,
    serialize: Callable[[Any], Any] | None = None,
    context: dict | None = None,
    message: str | None = None,
    pagination_class: type[StandardPagination] = StandardPagination,
) -> Response:
    pager = pagination_class.from_request(request)
    rows = pager.slice(items)
    if serializer_class is not None:
        data = serializer_class(rows, many=True, context=context or {}).data
    elif serialize is not None:
        data = [serialize(row) for row in rows]
    else:
        data = rows
    return pager.response(data, message=message)
