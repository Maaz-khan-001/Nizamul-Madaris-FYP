from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin, NoDeleteInlineMixin

from apps.academics.models import (
    AcademicResultEntry,
    AcademicResultEntryMark,
    AcademicResultSubmission,
    MadrasaSyllabusDocument,
    ResultPdfUpload,
    TenantGradeBandItem,
    TenantGradeBandSet,
)


@admin.register(MadrasaSyllabusDocument)
class MadrasaSyllabusDocumentAdmin(admin.ModelAdmin):
    list_display = ["title", "tenant", "track_type", "status", "created_at"]
    list_filter = ["track_type", "status"]
    search_fields = ["title", "tenant__name"]


class TenantGradeBandItemInline(admin.TabularInline):
    model = TenantGradeBandItem
    extra = 0


@admin.register(TenantGradeBandSet)
class TenantGradeBandSetAdmin(admin.ModelAdmin):
    list_display = ["name", "tenant", "owner_type", "version_number", "status", "pass_threshold_pct"]
    list_filter = ["owner_type", "status"]
    search_fields = ["name", "tenant__name"]
    inlines = [TenantGradeBandItemInline]


class AcademicResultEntryMarkInline(NoDeleteInlineMixin, admin.TabularInline):
    model = AcademicResultEntryMark
    extra = 0


class AcademicResultEntryInline(NoDeleteInlineMixin, admin.TabularInline):
    model = AcademicResultEntry
    extra = 0
    show_change_link = True


@admin.register(AcademicResultSubmission)
class AcademicResultSubmissionAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["session_label", "tenant", "track_type", "darja", "school_class", "status", "submitted_at", "locked_at"]
    list_filter = ["track_type", "status", "session_label"]
    search_fields = ["tenant__name", "session_label"]
    inlines = [AcademicResultEntryInline]


@admin.register(AcademicResultEntry)
class AcademicResultEntryAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["tenant_student", "submission", "total_obtained", "total_marks", "overall_percentage", "division_code", "pass_status", "is_corrected"]
    list_filter = ["pass_status", "is_corrected"]
    search_fields = ["tenant_student__full_name"]
    inlines = [AcademicResultEntryMarkInline]


@admin.register(ResultPdfUpload)
class ResultPdfUploadAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ["session_label", "tenant", "track_type", "programme", "created_at"]
    list_filter = ["track_type", "programme"]
    search_fields = ["tenant__name", "session_label"]
