from django.contrib import admin

from apps.notifications.models import (
    Notification,
    NotificationDeliveryAttempt,
    NotificationPreference,
    NotificationTemplate,
)

admin.site.register(Notification)
admin.site.register(NotificationDeliveryAttempt)
admin.site.register(NotificationPreference)
admin.site.register(NotificationTemplate)
