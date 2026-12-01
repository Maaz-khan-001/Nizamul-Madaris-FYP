from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin, NoDeleteInlineMixin

from .models import Exam, ExamApplicableScope, ExamTimetableEntry


class ExamApplicableScopeInline(admin.TabularInline):

    model = ExamApplicableScope
    extra = 0


class ExamTimetableEntryInline(NoDeleteInlineMixin, admin.TabularInline):

    model = ExamTimetableEntry
    extra = 0


@admin.register(Exam)
class ExamAdmin(NoDeleteAdminMixin, admin.ModelAdmin):

    list_display = ("name", "tenant", "track_type", "exam_type", "session_label", "status")
    list_filter = ("track_type", "exam_type", "status", "tenant")
    search_fields = ("name", "session_label", "tenant__name")
    inlines = [ExamApplicableScopeInline, ExamTimetableEntryInline]


@admin.register(ExamTimetableEntry)
class ExamTimetableEntryAdmin(NoDeleteAdminMixin, admin.ModelAdmin):

    list_display = ("exam", "subject", "exam_date", "start_time", "end_time")
    list_filter = ("exam_date",)
    search_fields = ("exam__name", "subject__name")
