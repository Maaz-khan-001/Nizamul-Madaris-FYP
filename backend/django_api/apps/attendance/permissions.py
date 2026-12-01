from rest_framework.permissions import BasePermission
from rest_framework.request import Request


class CanMarkAttendance(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanCorrectAttendance(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanViewAttendance(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)


class CanManageAttendanceSettings(BasePermission):

    def has_permission(self, request: Request, view) -> bool:
        return bool(request.user and request.user.is_authenticated)
