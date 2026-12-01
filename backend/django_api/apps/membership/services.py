import logging
from typing import TYPE_CHECKING

from django.db import transaction
from django.utils import timezone


from apps.common.enums import PermissionScope, TenantMembershipStatus
from apps.membership.models import (
    PlatformRoleAssignment,
    TenantMemberRole,
    TenantMembership,
    TenantPermissionOverride,
)

if TYPE_CHECKING:
    from apps.identity.models import User
    from apps.tenants.models import Tenant

logger = logging.getLogger(__name__)

OWNER_ROLE = "owner_admin"
FORMER_OWNER_ROLE = "academic_manager"


class MembershipService:

    @staticmethod
    def list_members(tenant: "Tenant") -> "list[TenantMembership]":
        return []

    @staticmethod
    @transaction.atomic
    def invite_member(tenant: "Tenant", inviter: "User", email: str, role: str, reason: str = "") -> TenantMembership:
        return None

    @staticmethod
    @transaction.atomic
    def activate_membership(membership: TenantMembership) -> TenantMembership:
        membership.status = TenantMembershipStatus.ACTIVE
        membership.joined_at = timezone.now()
        membership.save(update_fields=["status", "joined_at", "updated_at"])
        return membership

    @staticmethod
    @transaction.atomic
    def assign_role(membership: TenantMembership, role: str, assigned_by: "User", reason: str = "") -> TenantMemberRole:
        return None


    @staticmethod
    @transaction.atomic
    def revoke_membership(membership: TenantMembership, revoked_by: "User", reason: str = "") -> TenantMembership:
        return None

    @staticmethod
    @transaction.atomic
    def transfer_ownership(
        *, tenant: "Tenant", current_owner: "User", target: TenantMembership, reason: str,
    ) -> TenantMembership:
        return None


class PermissionOverrideService:

    DELEGABLE_PERMISSION_SCOPES = {
        "attendance.mark": {PermissionScope.ALL, PermissionScope.DARJA, PermissionScope.CLASS},
        "academic.results.submit": {PermissionScope.ALL, PermissionScope.DARJA, PermissionScope.SUBJECT},
        "school.result.submit": {PermissionScope.ALL, PermissionScope.CLASS, PermissionScope.SUBJECT},
        "fee.collection.manage": {PermissionScope.ALL, PermissionScope.CLASS},
    }

    @staticmethod
    def list_overrides(tenant: "Tenant") -> "list[TenantPermissionOverride]":
        return TenantPermissionOverride.objects.filter(
            tenant=tenant, revoked_at__isnull=True
        ).select_related("permission").order_by("subject_type", "permission__code")

    @staticmethod
    @transaction.atomic
    def create_override(
        tenant: "Tenant",
        granted_by: "User",
        subject_type: str,
        subject_id,
        permission_code: str,
        effect: str,
        scope_type: str,
        scope_id=None,
        reason: str = "",
    ) -> TenantPermissionOverride:
        return None

    @staticmethod
    @transaction.atomic
    def revoke_override(
        override: TenantPermissionOverride, revoked_by: "User", reason: str = ""
    ) -> TenantPermissionOverride:
        return None

    @staticmethod
    def get_effective_permissions(tenant: "Tenant", user: "User") -> dict:
        return {}

    @staticmethod
    def get_effective_permissions_for_client(tenant: "Tenant", user: "User") -> dict:
        return {}


class PlatformRoleService:

    @staticmethod
    @transaction.atomic
    def assign_role(user: "User", role_code: str, assigned_by: "User") -> PlatformRoleAssignment:
        return None

    @staticmethod
    @transaction.atomic
    def revoke_role(assignment: PlatformRoleAssignment, revoked_by: "User") -> PlatformRoleAssignment:
        assignment.revoked_at = timezone.now()
        assignment.save(update_fields=["revoked_at"])
        logger.info("Platform role %s revoked by user %s", assignment.platform_role_id, revoked_by.id)
        return assignment
