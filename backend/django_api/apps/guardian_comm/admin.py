from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin

from apps.guardian_comm.models import (
    GuardianCommunicationLog,
    GuardianContact,
    TenantGuardianSettings,
)


@admin.register(GuardianContact)
class GuardianContactAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = (
        "name",
        "tenant",
        "tenant_student",
        "relationship",
        "phone",
        "email",
        "is_primary",
        "consent_status",
        "deleted_at",
    )
    list_filter = (
        "relationship",
        "is_primary",
        "consent_status",
        "receives_summary",
        "receives_attendance",
        "receives_fee",
        "receives_results",
    )
    search_fields = ("name", "phone", "email", "whatsapp_number", "tenant_student__student__full_name")
    raw_id_fields = ("tenant", "tenant_student", "created_by", "updated_by")


@admin.register(GuardianCommunicationLog)
class GuardianCommunicationLogAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = (
        "id",
        "tenant",
        "tenant_student",
        "message_type",
        "channel",
        "recipient_value",
        "is_critical",
        "status",
        "created_at",
        "sent_at",
    )
    list_filter = ("message_type", "channel", "status", "is_critical", "language")
    search_fields = ("recipient_value", "content_summary", "provider_reference")
    raw_id_fields = ("tenant", "tenant_student", "guardian_contact")
    readonly_fields = ("id", "created_at", "sent_at")


@admin.register(TenantGuardianSettings)
class TenantGuardianSettingsAdmin(admin.ModelAdmin):
    list_display = (
        "tenant",
        "monthly_summary_enabled",
        "channels",
        "summary_language",
        "absence_alert_threshold",
        "updated_at",
    )
    raw_id_fields = ("tenant", "updated_by")
