from django.urls import path

from apps.teachers.views import (
    TeacherApplicationActionView,
    TeacherApplicationsView,
    TeacherApplicationWithdrawView,
    TeacherApplyView,
    TeacherCredentialCreateView,
    TeacherJobPostingListView,
    TeacherJobPostingDetailView,
    TeacherProfileView,
)

from apps.teachers.staff_views import TeacherLinkRequestDecisionView, TeacherLinkRequestListView

urlpatterns = [
    path("link-requests/", TeacherLinkRequestListView.as_view(), name="teacher-link-requests"),
    path("link-requests/<uuid:request_id>/<str:action>/", TeacherLinkRequestDecisionView.as_view(), name="teacher-link-request-decision"),
    path("profile/", TeacherProfileView.as_view(), name="teacher-profile"),
    path("profile/credentials/", TeacherCredentialCreateView.as_view(), name="teacher-credential-create"),

    path("job-postings/", TeacherJobPostingListView.as_view(), name="teacher-job-postings"),
    path("job-postings/<uuid:posting_id>/", TeacherJobPostingDetailView.as_view(), name="teacher-job-posting-detail"),
    path("job-postings/<uuid:posting_id>/apply/", TeacherApplyView.as_view(), name="teacher-apply"),
    path("applications/", TeacherApplicationsView.as_view(), name="teacher-applications"),
    path("applications/<uuid:application_id>/", TeacherApplicationWithdrawView.as_view(), name="teacher-application-withdraw"),
    path("applications/<uuid:application_id>/<str:action>/", TeacherApplicationActionView.as_view(), name="teacher-application-action"),
]
