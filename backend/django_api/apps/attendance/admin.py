from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin, NoDeleteInlineMixin

from .models import (
    AttendanceCorrection,
    AttendanceEntry,
    AttendanceSession,
    TenantAttendanceSetting,
)


class AttendanceEntryInline(NoDeleteInlineMixin, admin.TabularInline):
    model = AttendanceEntry
    extra = 0
    readonly_fields = ("marked_by", "marked_at")


class AttendanceCorrectionInline(NoDeleteInlineMixin, admin.TabularInline):
    model = AttendanceCorrection
    extra = 0
    readonly_fields = ("corrected_by", "corrected_at")


@admin.register(AttendanceSession)
class AttendanceSessionAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = (
        "id",
        "tenant",
        "track_type",
        "darja",
        "school_class",
        "session_date",
        "status",
        "submitted_by",
        "submitted_at",
    )
    list_filter = ("track_type", "status", "session_date", "tenant")
    search_fields = ("tenant__name", "darja__display_name", "school_class__display_name")
    inlines = [AttendanceEntryInline, AttendanceCorrectionInline]


@admin.register(AttendanceEntry)
class AttendanceEntryAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = (
        "id",
        "attendance_session",
        "tenant_student",
        "status",
        "marked_by",
        "marked_at",
    )
    list_filter = ("status", "marked_at")
    search_fields = ("tenant_student__full_name",)


@admin.register(AttendanceCorrection)
class AttendanceCorrectionAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = (
        "id",
        "tenant",
        "attendance_session",
        "tenant_student",
        "old_status",
        "new_status",
        "corrected_by",
        "corrected_at",
    )
    list_filter = ("old_status", "new_status", "corrected_at")
    search_fields = ("tenant_student__full_name", "reason")


@admin.register(TenantAttendanceSetting)
class TenantAttendanceSettingAdmin(admin.ModelAdmin):
    list_display = ("tenant", "low_attendance_threshold_pct", "updated_at")
