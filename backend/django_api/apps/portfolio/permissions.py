from rest_framework.permissions import BasePermission
from rest_framework.request import Request


class CanViewStudentPortfolio(BasePermission):

    def has_permission(self, request: Request, view):
        return bool(request.user and request.user.is_authenticated)

    def has_object_permission(self, request: Request, view, obj):
        return bool(request.user and request.user.is_authenticated)


class CanManageDisciplineAndAchievements(BasePermission):

    def has_permission(self, request: Request, view):
        return bool(request.user and request.user.is_authenticated)

    def has_object_permission(self, request: Request, view, obj):
        return bool(request.user and request.user.is_authenticated)
