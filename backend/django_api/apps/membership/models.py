import uuid

from django.conf import settings
from django.db import models

from apps.common.enums import (
    PermissionEffect,
    PermissionScope,
    PermissionSubjectType,
    TenantMembershipStatus,
)
from apps.common.tenant_links import ParentTenantManager, ParentTenantMixin, TypedLinkMixin

OVERRIDE_SUBJECT_KINDS = {"user": "subject_user", "role": "subject_role"}
OVERRIDE_SCOPE_KINDS = {"DARJA": "scope_darja", "CLASS": "scope_class", "SUBJECT": "scope_subject"}


class PlatformRoleDef(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    code = models.CharField(max_length=50, unique=True)
    name = models.CharField(max_length=100)
    description = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "platform_roles"
        ordering = ["code"]

    def __str__(self) -> str:
        return self.code


class PlatformRoleAssignment(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="platform_role_assignments",
    )
    platform_role = models.ForeignKey(
        PlatformRoleDef,
        on_delete=models.PROTECT,
        related_name="assignments",
        db_column="platform_role_id",
    )
    assigned_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="platform_role_grant_actions",
    )
    assigned_at = models.DateTimeField(auto_now_add=True)
    revoked_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "platform_role_assignments"
        indexes = [
            models.Index(
                fields=["user"],
                condition=models.Q(revoked_at__isnull=True),
                name="idx_platform_role_user_active",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.user_id} → {self.platform_role_id}"


class TenantRoleDef(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    code = models.CharField(max_length=50)
    name = models.CharField(max_length=100)
    is_system = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "tenant_roles"
        ordering = ["code"]

    def __str__(self) -> str:
        return self.code


class PermissionDef(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    code = models.CharField(max_length=100, unique=True)
    description = models.TextField(blank=True, null=True)
    module = models.CharField(max_length=50)

    class Meta:
        db_table = "permissions"
        ordering = ["module", "code"]

    def __str__(self) -> str:
        return self.code


class RolePermission(models.Model):

    ROLE_SCOPE_PLATFORM = "platform"
    ROLE_SCOPE_TENANT = "tenant"
    ROLE_SCOPE_CHOICES = [
        (ROLE_SCOPE_PLATFORM, "Platform"),
        (ROLE_SCOPE_TENANT, "Tenant"),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    role_scope = models.CharField(max_length=10, choices=ROLE_SCOPE_CHOICES)
    role_code = models.CharField(max_length=50)
    permission = models.ForeignKey(
        PermissionDef,
        on_delete=models.CASCADE,
        related_name="role_assignments",
        db_column="permission_id",
    )

    class Meta:
        db_table = "role_permissions"
        indexes = [
            models.Index(fields=["role_scope", "role_code"]),
        ]

    def __str__(self) -> str:
        return f"{self.role_scope}:{self.role_code} → {self.permission_id}"


class TenantMembership(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="memberships",
    )
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="tenant_memberships",
    )
    status = models.CharField(
        max_length=20,
        choices=TenantMembershipStatus.choices,
        default=TenantMembershipStatus.INVITED,
        db_index=True,
    )
    joined_at = models.DateTimeField(null=True, blank=True)
    revoked_at = models.DateTimeField(null=True, blank=True)
    invited_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="sent_invitations",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "tenant_memberships"
        indexes = [
            models.Index(fields=["tenant", "status"]),
            models.Index(fields=["user", "status"]),
        ]

    def __str__(self) -> str:
        return f"{self.user_id} @ {self.tenant_id} [{self.status}]"

    @property
    def active_role(self) -> str | None:
        role_obj = self.roles.filter(revoked_at__isnull=True).select_related("tenant_role").order_by("-created_at").first()
        return role_obj.tenant_role.code if role_obj else None


class TenantMemberRole(ParentTenantMixin, models.Model):

    TENANT_PARENT = "membership"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    membership = models.ForeignKey(
        TenantMembership,
        on_delete=models.CASCADE,
        related_name="roles",
    )
    tenant_role = models.ForeignKey(
        TenantRoleDef,
        on_delete=models.PROTECT,
        related_name="member_assignments",
        db_column="tenant_role_id",
    )
    assigned_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="tenant_role_assignments",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    revoked_at = models.DateTimeField(null=True, blank=True)

    objects = ParentTenantManager()

    class Meta:
        db_table = "tenant_member_roles"
        indexes = [
            models.Index(fields=["membership", "revoked_at"]),
        ]

    def __str__(self) -> str:
        return f"{self.membership_id} → {self.tenant_role_id}"


class TenantPermissionOverride(TypedLinkMixin, models.Model):

    TYPED_LINKS = {
        "subject_id": ("subject_type", OVERRIDE_SUBJECT_KINDS),
        "scope_id": ("scope_type", OVERRIDE_SCOPE_KINDS),
    }

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="permission_overrides",
    )

    subject_type = models.CharField(
        max_length=10,
        choices=PermissionSubjectType.choices,
        db_index=True,
    )
    subject_id = models.UUIDField()

    permission = models.ForeignKey(
        PermissionDef,
        on_delete=models.CASCADE,
        related_name="overrides",
        db_column="permission_id",
    )

    effect = models.CharField(
        max_length=10,
        choices=PermissionEffect.choices,
        default=PermissionEffect.ALLOW,
    )

    scope_type = models.CharField(
        max_length=10,
        choices=PermissionScope.choices,
        default=PermissionScope.ALL,
    )
    scope_id = models.UUIDField(null=True, blank=True)

    subject_user = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    subject_role = models.ForeignKey(
        TenantRoleDef, null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    scope_darja = models.ForeignKey(
        "references.RefDarjaLevel", null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )
    scope_class = models.ForeignKey(
        "students.TenantSchoolClass", null=True, blank=True, on_delete=models.PROTECT, related_name="+",
        editable=False,
    )
    scope_subject = models.ForeignKey(
        "references.RefSubject", null=True, blank=True, on_delete=models.PROTECT, related_name="+", editable=False,
    )

    granted_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="granted_permission_overrides",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    revoked_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "tenant_permission_overrides"
        indexes = [
            models.Index(
                fields=["tenant", "subject_type", "subject_id"],
                condition=models.Q(revoked_at__isnull=True),
                name="idx_perm_override_active",
            ),
            models.Index(fields=["permission", "scope_type"]),
        ]

    def __str__(self) -> str:
        return (
            f"{self.effect} {self.permission_id} [{self.scope_type}] "
            f"→ {self.subject_type}:{self.subject_id}"
        )
