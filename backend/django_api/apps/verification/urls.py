from django.urls import path

from apps.verification.views import (
    AdminProfileChangeDecisionView,
    AdminProfileChangeListView,
    AdminRegistrationBulkRejectView,
    AdminRegistrationAssignView,
    AdminRegistrationCommentsView,
    AdminRegistrationDecisionView,
    AdminRegistrationDetailView,
    AdminRegistrationListView,
    AdminRegistrationUnassignView,
)

urlpatterns = [
    path("registrations/", AdminRegistrationListView.as_view(), name="admin-registrations-list"),
    path("registrations/bulk-reject/", AdminRegistrationBulkRejectView.as_view(), name="admin-registrations-bulk-reject"),
    path("registrations/<str:case_id>/", AdminRegistrationDetailView.as_view(), name="admin-registration-detail"),
    path("registrations/<str:case_id>/assign/", AdminRegistrationAssignView.as_view(), name="admin-registration-assign"),
    path("registrations/<str:case_id>/unassign/", AdminRegistrationUnassignView.as_view(), name="admin-registration-unassign"),
    path("registrations/<str:case_id>/comments/", AdminRegistrationCommentsView.as_view(), name="admin-registration-comments"),
    path("registrations/<str:case_id>/decision/", AdminRegistrationDecisionView.as_view(), name="admin-registration-decision"),
    path("profile-changes/", AdminProfileChangeListView.as_view(), name="admin-profile-changes-list"),
    path("profile-changes/<uuid:version_id>/decision/", AdminProfileChangeDecisionView.as_view(), name="admin-profile-change-decision"),
]
