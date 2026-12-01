from django.contrib import admin

from apps.membership.models import (
    PermissionDef,
    PlatformRoleAssignment,
    PlatformRoleDef,
    RolePermission,
    TenantMemberRole,
    TenantMembership,
    TenantPermissionOverride,
    TenantRoleDef,
)


@admin.register(PlatformRoleDef)
class PlatformRoleDefAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "created_at")
    search_fields = ("code", "name")
    readonly_fields = ("id", "created_at")


@admin.register(TenantRoleDef)
class TenantRoleDefAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "is_system", "created_at")
    list_filter = ("is_system",)
    search_fields = ("code", "name")
    readonly_fields = ("id", "created_at")


@admin.register(PermissionDef)
class PermissionDefAdmin(admin.ModelAdmin):
    list_display = ("code", "module", "description")
    list_filter = ("module",)
    search_fields = ("code", "module")
    readonly_fields = ("id",)


@admin.register(RolePermission)
class RolePermissionAdmin(admin.ModelAdmin):
    list_display = ("role_scope", "role_code", "permission")
    list_filter = ("role_scope",)
    search_fields = ("role_code", "permission__code")
    raw_id_fields = ("permission",)
    readonly_fields = ("id",)


@admin.register(TenantMembership)
class TenantMembershipAdmin(admin.ModelAdmin):
    list_display = ("user", "tenant", "status", "joined_at", "revoked_at", "invited_by", "created_at")
    list_filter = ("status",)
    search_fields = ("user__email", "tenant__name")
    readonly_fields = ("id", "created_at", "updated_at")
    raw_id_fields = ("user", "tenant", "invited_by")


@admin.register(TenantMemberRole)
class TenantMemberRoleAdmin(admin.ModelAdmin):
    list_display = ("membership", "tenant_role", "assigned_by", "created_at", "revoked_at")
    list_filter = ("tenant_role__code",)
    search_fields = ("membership__user__email",)
    readonly_fields = ("id", "created_at")
    raw_id_fields = ("membership", "tenant_role", "assigned_by")


@admin.register(TenantPermissionOverride)
class TenantPermissionOverrideAdmin(admin.ModelAdmin):
    list_display = (
        "tenant", "subject_type", "subject_id", "permission",
        "effect", "scope_type", "scope_id", "revoked_at",
    )
    list_filter = ("subject_type", "effect", "scope_type")
    search_fields = ("tenant__name", "permission__code")
    readonly_fields = ("id", "created_at")
    raw_id_fields = ("tenant", "permission", "granted_by")


@admin.register(PlatformRoleAssignment)
class PlatformRoleAssignmentAdmin(admin.ModelAdmin):
    list_display = ("user", "platform_role", "assigned_by", "assigned_at", "revoked_at")
    list_filter = ("platform_role__code",)
    search_fields = ("user__email",)
    readonly_fields = ("id", "assigned_at")
    raw_id_fields = ("user", "platform_role", "assigned_by")
