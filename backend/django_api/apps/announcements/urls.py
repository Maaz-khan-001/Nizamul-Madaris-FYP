from django.urls import path

from apps.announcements.views import (
    PlatformAnnouncementDetailView,
    PlatformAnnouncementListCreateView,
    TenantEventDetailView,
    TenantEventInteractionView,
    TenantEventListCreateView,
)

urlpatterns = [
    path("tenant/events/", TenantEventListCreateView.as_view(), name="tenant-event-list-create"),
    path("tenant/events/<uuid:event_id>/", TenantEventDetailView.as_view(), name="tenant-event-detail"),
    path(
        "tenant/events/<uuid:event_id>/interactions/",
        TenantEventInteractionView.as_view(),
        name="tenant-event-interaction",
    ),
    path("admin/announcements/", PlatformAnnouncementListCreateView.as_view(), name="platform-announcement-list-create"),
    path(
        "admin/announcements/<uuid:announcement_id>/",
        PlatformAnnouncementDetailView.as_view(),
        name="platform-announcement-detail",
    ),
]
