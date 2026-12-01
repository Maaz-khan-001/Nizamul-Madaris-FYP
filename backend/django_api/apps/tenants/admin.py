from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin

from apps.tenants.models import MadrasaCategory, MadrasaProfile, MadrasaProfileVersion, Tenant


@admin.register(Tenant)
class TenantAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("name", "institution_type", "status", "deleted_at", "created_at")
    list_filter = ("institution_type", "status")
    search_fields = ("name",)
    ordering = ("-created_at",)
    readonly_fields = ("id", "created_at", "updated_at")
    fieldsets = (
        ("Identity", {"fields": ("id", "name", "institution_type")}),
        ("Status", {"fields": ("status", "deleted_at")}),
        ("Timestamps", {"fields": ("created_at", "updated_at")}),
    )


@admin.register(MadrasaProfile)
class MadrasaProfileAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = (
        "public_name", "tenant", "visibility_status",
        "identity_verified", "location", "maslak", "created_at",
    )
    list_filter = ("visibility_status", "identity_verified", "availability_open")
    search_fields = ("public_name", "tenant__name", "head_name")
    readonly_fields = ("id", "created_at", "updated_at", "identity_verified_at")
    raw_id_fields = ("tenant", "location", "maslak")
    fieldsets = (
        ("Core", {"fields": ("id", "tenant", "public_name", "founding_year")}),
        ("Location & Maslak", {"fields": ("location", "maslak", "availability_open")}),
        ("Contact", {"fields": ("head_name", "board_affiliation", "contact_phone", "contact_whatsapp", "contact_email")}),
        ("Description", {"fields": ("description",)}),
        ("Visibility", {"fields": ("visibility_status", "identity_verified", "identity_verified_at")}),
        ("Timestamps", {"fields": ("created_at", "updated_at")}),
    )


@admin.register(MadrasaProfileVersion)
class MadrasaProfileVersionAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("tenant", "version_number", "status", "submitted_by", "submitted_at", "reviewed_by", "reviewed_at")
    list_filter = ("status",)
    search_fields = ("tenant__name",)
    readonly_fields = ("id", "created_at", "version_number")
    raw_id_fields = ("tenant", "submitted_by", "reviewed_by")


@admin.register(MadrasaCategory)
class MadrasaCategoryAdmin(admin.ModelAdmin):
    list_display = ("tenant", "category", "created_at")
    search_fields = ("tenant__name", "category__name")
    raw_id_fields = ("tenant", "category")
