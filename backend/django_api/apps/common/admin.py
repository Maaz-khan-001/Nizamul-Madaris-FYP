from __future__ import annotations

from django.contrib import admin


class NoDeleteAdminMixin:

    def has_delete_permission(self, request, obj=None) -> bool:
        return False

    def get_actions(self, request):
        actions = super().get_actions(request)
        actions.pop("delete_selected", None)
        return actions


class NoDeleteAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    """No delete admin."""


class NoDeleteInlineMixin:

    def has_delete_permission(self, request, obj=None) -> bool:
        return False
