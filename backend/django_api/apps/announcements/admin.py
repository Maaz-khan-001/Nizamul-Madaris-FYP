from django.contrib import admin

from apps.announcements.models import PlatformAnnouncement, TenantEvent

admin.site.register(TenantEvent)
admin.site.register(PlatformAnnouncement)
