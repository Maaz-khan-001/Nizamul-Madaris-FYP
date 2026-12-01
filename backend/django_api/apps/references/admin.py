from django.contrib import admin

from apps.references.models import (
    RefDarjaLevel,
    RefGradeBand,
    RefLocation,
    RefMadrasaCategory,
    RefMaslak,
    RefProgramme,
    RefProgrammeType,
    RefSubject,
)


@admin.register(RefLocation)
class RefLocationAdmin(admin.ModelAdmin):
    list_display = ("province", "district", "city", "country_code", "active")
    list_filter = ("country_code", "province", "active")
    search_fields = ("province", "district", "city")


@admin.register(RefMaslak)
class RefMaslakAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "active")
    list_filter = ("active",)
    search_fields = ("code", "name")


@admin.register(RefMadrasaCategory)
class RefMadrasaCategoryAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "active")
    list_filter = ("active",)
    search_fields = ("code", "name")


@admin.register(RefProgramme)
class RefProgrammeAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "active")
    list_filter = ("active",)
    search_fields = ("code", "name")


@admin.register(RefProgrammeType)
class RefProgrammeTypeAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "family", "active")
    list_filter = ("family", "active")
    search_fields = ("code", "name")


@admin.register(RefDarjaLevel)
class RefDarjaLevelAdmin(admin.ModelAdmin):
    list_display = ("sort_order", "display_name", "code", "programme", "active")
    list_filter = ("programme", "active")
    search_fields = ("code", "display_name")
    ordering = ("sort_order",)


@admin.register(RefSubject)
class RefSubjectAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "active")
    list_filter = ("active",)
    search_fields = ("code", "name")


@admin.register(RefGradeBand)
class RefGradeBandAdmin(admin.ModelAdmin):
    list_display = ("version_number", "code", "label", "min_percentage", "max_percentage", "active", "effective_from")
    list_filter = ("version_number", "active")
    search_fields = ("code", "label")
