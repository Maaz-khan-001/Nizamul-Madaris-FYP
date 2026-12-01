from django.urls import path

from apps.membership.views import (
    EffectivePermissionsView,
    MemberDetailView,
    MemberListView,
    MemberRoleView,
    MemberTransferOwnershipView,
    RoleMatrixView,
    MyEffectivePermissionsView,
    PermissionOverrideDetailView,
    PermissionOverrideListView,
)

urlpatterns = [
    path("members/", MemberListView.as_view(), name="tenant-member-list"),
    path("members/invite/", MemberListView.as_view(), name="tenant-member-invite"),
    path("members/me/effective-permissions/", MyEffectivePermissionsView.as_view(), name="tenant-member-me-effective-perms"),
    path("members/role-matrix/", RoleMatrixView.as_view(), name="tenant-member-role-matrix"),
    path("members/<uuid:membership_id>/transfer-ownership/", MemberTransferOwnershipView.as_view(), name="tenant-member-transfer-ownership"),
    path("members/<uuid:membership_id>/", MemberDetailView.as_view(), name="tenant-member-detail"),
    path("members/<uuid:membership_id>/role/", MemberRoleView.as_view(), name="tenant-member-role"),
    path("members/<uuid:membership_id>/effective-permissions/", EffectivePermissionsView.as_view(), name="tenant-member-effective-perms"),

    path("permissions/", PermissionOverrideListView.as_view(), name="tenant-permission-list"),
    path("permissions/<uuid:override_id>/", PermissionOverrideDetailView.as_view(), name="tenant-permission-detail"),
]
