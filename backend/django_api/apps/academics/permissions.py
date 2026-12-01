from rest_framework.permissions import BasePermission
from rest_framework.request import Request


class CanManageGradeBands(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanSubmitResults(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanViewResults(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanManageResultFiles(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)
