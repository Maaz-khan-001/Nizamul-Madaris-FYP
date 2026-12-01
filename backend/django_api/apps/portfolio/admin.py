from django.contrib import admin

from apps.common.admin import NoDeleteAdminMixin
from .models import DisciplineRecord, AchievementRecord


@admin.register(DisciplineRecord)
class DisciplineRecordAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("tenant_student", "category", "date", "created_by", "tenant", "created_at")
    list_filter = ("category", "date", "tenant")
    search_fields = ("tenant_student__full_name", "description")


@admin.register(AchievementRecord)
class AchievementRecordAdmin(NoDeleteAdminMixin, admin.ModelAdmin):
    list_display = ("tenant_student", "title", "date", "awarded_by", "tenant", "created_at")
    list_filter = ("date", "tenant")
    search_fields = ("tenant_student__full_name", "title", "description")
