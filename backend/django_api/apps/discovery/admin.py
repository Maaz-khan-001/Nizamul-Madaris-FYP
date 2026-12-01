from django.contrib import admin

from apps.discovery.models import UserFavourite


@admin.register(UserFavourite)
class UserFavouriteAdmin(admin.ModelAdmin):
    list_display = ["id", "user", "tenant", "created_at"]
    search_fields = ["user__email", "tenant__name"]
    list_filter = ["created_at"]
    raw_id_fields = ["user", "tenant"]
