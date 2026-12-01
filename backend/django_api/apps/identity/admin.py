from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin

from apps.identity.models import (
    EmailVerificationToken,
    EncryptedIdentity,
    PasswordResetToken,
    Session,
    User,
)


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    list_display = ("email", "phone", "account_type", "status", "email_verified_at", "created_at")
    list_filter = ("account_type", "status", "is_staff", "is_superuser")
    search_fields = ("email", "phone")
    ordering = ("-created_at",)
    readonly_fields = (
        "id", "created_at", "updated_at",
        "last_login_at", "last_login_ip", "email_verified_at",
    )
    actions = ["mark_email_verified"]

    @admin.action(description="Mark selected users as email verified")
    def mark_email_verified(self, request, queryset):
        return None

    fieldsets = (
        (None, {"fields": ("id", "email", "phone", "password")}),
        ("OAuth", {"fields": ("oauth_provider", "oauth_subject")}),
        ("Account", {"fields": ("account_type", "status")}),
        ("Verification", {"fields": ("email_verified_at",)}),
        ("Login Security", {"fields": ("failed_login_count", "locked_until", "last_login_at", "last_login_ip")}),
        ("Soft Delete", {"fields": ("deleted_at",)}),
        ("Django Permissions", {"fields": ("is_staff", "is_superuser", "groups", "user_permissions")}),
        ("Timestamps", {"fields": ("created_at", "updated_at")}),
    )

    add_fieldsets = (
        (None, {
            "classes": ("wide",),
            "fields": ("email", "account_type", "password1", "password2"),
        }),
    )


@admin.register(EncryptedIdentity)
class EncryptedIdentityAdmin(admin.ModelAdmin):
    list_display = ("user", "document_type", "tenant", "created_at")
    list_filter = ("document_type",)
    search_fields = ("user__email", "user__phone")
    readonly_fields = ("id", "created_at", "updated_at", "lookup_hash", "encrypted_value")
    raw_id_fields = ("user", "tenant")


@admin.register(Session)
class SessionAdmin(admin.ModelAdmin):
    list_display = ("user", "device_id", "ip_address", "expires_at", "revoked_at", "created_at")
    list_filter = ("revoked_at",)
    search_fields = ("user__email", "user__phone", "ip_address")
    readonly_fields = ("id", "created_at", "refresh_token_hash")
    raw_id_fields = ("user",)


@admin.register(EmailVerificationToken)
class EmailVerificationTokenAdmin(admin.ModelAdmin):
    list_display = ("user", "expires_at", "used_at", "created_at")
    readonly_fields = ("id", "token_hash", "created_at")
    search_fields = ("user__email",)
    raw_id_fields = ("user",)


@admin.register(PasswordResetToken)
class PasswordResetTokenAdmin(admin.ModelAdmin):
    list_display = ("user", "expires_at", "used_at", "created_at")
    readonly_fields = ("id", "token_hash", "created_at")
    search_fields = ("user__email",)
    raw_id_fields = ("user",)
