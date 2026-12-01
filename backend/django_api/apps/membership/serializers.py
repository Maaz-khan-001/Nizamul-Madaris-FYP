from rest_framework import serializers

from apps.common.enums import PermissionEffect, PermissionScope, PermissionSubjectType, TenantRole
from apps.membership.models import PlatformRoleAssignment, TenantMembership, TenantPermissionOverride


class TenantMemberListSerializer(serializers.ModelSerializer):

    email = serializers.EmailField(source="user.email", read_only=True)
    phone = serializers.CharField(source="user.phone", read_only=True)
    display_name = serializers.SerializerMethodField()
    photo_url = serializers.SerializerMethodField()
    account_type = serializers.CharField(source="user.account_type", read_only=True)
    active_role = serializers.SerializerMethodField()
    invited_by_email = serializers.EmailField(source="invited_by.email", default=None, read_only=True)

    class Meta:
        model = TenantMembership
        fields = [
            "id", "user_id", "display_name", "email", "phone", "photo_url", "account_type",
            "status", "active_role", "joined_at", "revoked_at",
            "invited_by_id", "invited_by_email", "created_at",
        ]
        read_only_fields = fields

    def get_active_role(self, obj: TenantMembership) -> str | None:
        return obj.active_role

    def get_display_name(self, obj: TenantMembership) -> str:
        name = getattr(obj.user, "full_name", "") or ""
        if not name and hasattr(obj.user, "get_full_name"):
            name = obj.user.get_full_name()
        if not name:
            from apps.teachers.models import TeacherProfile
            tp = TeacherProfile.objects.filter(user=obj.user).first()
            if tp and tp.full_name:
                name = tp.full_name
        return (name or "").strip() or getattr(obj.user, "email", "") or ""

    def get_photo_url(self, obj: TenantMembership) -> str | None:
        return None


class InviteMemberSerializer(serializers.Serializer):

    email = serializers.EmailField()
    role = serializers.ChoiceField(choices=TenantRole.choices)


class AssignRoleSerializer(serializers.Serializer):

    role = serializers.ChoiceField(choices=TenantRole.choices)


class TenantPermissionOverrideSerializer(serializers.ModelSerializer):

    permission_code = serializers.CharField(source="permission.code", read_only=True)

    class Meta:
        model = TenantPermissionOverride
        fields = [
            "id", "tenant_id", "subject_type", "subject_id",
            "permission_code", "effect", "scope_type", "scope_id",
            "granted_by_id", "created_at", "revoked_at",
        ]
        read_only_fields = fields


class CreatePermissionOverrideSerializer(serializers.Serializer):

    subject_type = serializers.ChoiceField(choices=PermissionSubjectType.choices)
    subject_id = serializers.UUIDField()
    permission_code = serializers.CharField(max_length=100)
    effect = serializers.ChoiceField(choices=PermissionEffect.choices, default=PermissionEffect.ALLOW)
    scope_type = serializers.ChoiceField(choices=PermissionScope.choices, default=PermissionScope.ALL)
    scope_id = serializers.UUIDField(required=False, allow_null=True)

    def validate(self, attrs: dict) -> dict:
        if attrs["scope_type"] != "ALL" and not attrs.get("scope_id"):
            raise serializers.ValidationError(
                {"scope_id": "scope_id is required when scope_type is not ALL."}
            )
        if attrs["scope_type"] == "ALL":
            attrs["scope_id"] = None
        return attrs


class EffectivePermissionsSerializer(serializers.Serializer):

    user_id = serializers.UUIDField()
    tenant_id = serializers.UUIDField()
    active_role = serializers.CharField(allow_null=True)
    permissions = serializers.ListField(child=serializers.CharField())
    scope_overrides = serializers.ListField(child=serializers.DictField())


class PlatformRoleAssignmentSerializer(serializers.ModelSerializer):

    user_email = serializers.EmailField(source="user.email", read_only=True)
    assigned_by_email = serializers.EmailField(source="assigned_by.email", default=None, read_only=True)
    role = serializers.CharField(source="platform_role.code", read_only=True)

    class Meta:
        model = PlatformRoleAssignment
        fields = [
            "id", "user_id", "user_email", "role",
            "assigned_by_id", "assigned_by_email", "assigned_at", "revoked_at",
        ]
        read_only_fields = fields
