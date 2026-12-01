from django.urls import path

from apps.guardian_comm import views

urlpatterns = [
    path(
        "students/<uuid:tenant_student_id>/guardian-contacts/",
        views.GuardianContactListCreateView.as_view(),
        name="guardian-contact-list-create",
    ),
    path(
        "students/<uuid:tenant_student_id>/guardian-contacts",
        views.GuardianContactListCreateView.as_view(),
    ),
    path(
        "students/<uuid:tenant_student_id>/guardian-contacts/<uuid:pk>/",
        views.GuardianContactDetailView.as_view(),
        name="guardian-contact-detail",
    ),
    path(
        "students/<uuid:tenant_student_id>/guardian-contacts/<uuid:pk>",
        views.GuardianContactDetailView.as_view(),
    ),
    path(
        "students/<uuid:tenant_student_id>/guardian-contacts/<uuid:pk>/message-preview/",
        views.GuardianMessagePreviewView.as_view(),
        name="guardian-message-preview",
    ),
    path(
        "students/<uuid:tenant_student_id>/guardian-contacts/<uuid:pk>/send-sms/",
        views.GuardianManualSmsView.as_view(),
        name="guardian-manual-sms",
    ),

    path(
        "guardian-communication-log/",
        views.CommunicationLogListView.as_view(),
        name="guardian-communication-log-list",
    ),
    path(
        "guardian-communication-log",
        views.CommunicationLogListView.as_view(),
    ),
    path(
        "guardian-communication-log/<uuid:pk>/resend/",
        views.CommunicationLogResendView.as_view(),
        name="guardian-communication-log-resend",
    ),
    path(
        "guardian-communication-log/<uuid:pk>/resend",
        views.CommunicationLogResendView.as_view(),
    ),

    path(
        "tenant/settings/guardian-communication/",
        views.TenantGuardianSettingsView.as_view(),
        name="tenant-guardian-settings",
    ),
    path(
        "tenant/settings/guardian-communication",
        views.TenantGuardianSettingsView.as_view(),
    ),
]
