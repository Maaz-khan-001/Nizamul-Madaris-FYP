from django.urls import path

from apps.students.views import (
    SchoolClassDetailView,
    SchoolClassListCreateView,
    SchoolClassSectionCreateView,
    SchoolClassSectionDetailView,
)
from apps.teachers.views import (
    JobPostingDetailView,
    JobPostingListCreateView,
    PostingApplicationCredentialView,
    PostingApplicationNoteSendView,
    PostingApplicationNotesView,
    PostingApplicationReviewView,
    PostingApplicationsView,
    StaffDetailView,
    StaffListCreateView,
    TenantReceivedApplicationsListView,
)
from apps.tenants.views import TenantAnalyticsView, TenantPendingProfileView, TenantProfileView

from apps.teachers.staff_views import (
    StaffAssignmentCreateView,
    StaffAssignmentDetailView,
    StaffEndEmploymentView,
    StaffLinkRequestCancelView,
    StaffLinkRequestListCreateView,
    StaffTeacherSearchView,
    StaffUnlinkView,
)

urlpatterns = [
    path("profile/", TenantProfileView.as_view(), name="tenant-profile"),
    path("profile/pending/", TenantPendingProfileView.as_view(), name="tenant-profile-pending"),
    path("analytics/", TenantAnalyticsView.as_view(), name="tenant-analytics"),
    path("school-classes/", SchoolClassListCreateView.as_view(), name="school-class-list-create"),
    path("school-classes/<uuid:class_id>/", SchoolClassDetailView.as_view(), name="school-class-detail"),
    path("school-classes/<uuid:class_id>/sections/", SchoolClassSectionCreateView.as_view(), name="school-class-section-create"),
    path("school-classes/<uuid:class_id>/sections/<uuid:section_id>/", SchoolClassSectionDetailView.as_view(), name="school-class-section-detail"),
    path("staff/", StaffListCreateView.as_view(), name="staff-list-create"),
    path("staff/teacher-search/", StaffTeacherSearchView.as_view(), name="staff-teacher-search"),
    path("staff/link-requests/", StaffLinkRequestListCreateView.as_view(), name="staff-link-requests"),
    path("staff/link-requests/<uuid:request_id>/cancel/", StaffLinkRequestCancelView.as_view(), name="staff-link-request-cancel"),
    path("staff/<uuid:staff_id>/assignments/", StaffAssignmentCreateView.as_view(), name="staff-assignment-create"),
    path("staff/<uuid:staff_id>/assignments/<uuid:assignment_id>/", StaffAssignmentDetailView.as_view(), name="staff-assignment-detail"),
    path("staff/<uuid:staff_id>/end/", StaffEndEmploymentView.as_view(), name="staff-end"),
    path("staff/<uuid:staff_id>/unlink/", StaffUnlinkView.as_view(), name="staff-unlink"),
    path("staff/<uuid:staff_id>/", StaffDetailView.as_view(), name="staff-detail"),
    path("job-postings/", JobPostingListCreateView.as_view(), name="tenant-job-postings"),
    path("job-postings/<uuid:posting_id>/", JobPostingDetailView.as_view(), name="tenant-job-posting-detail"),
    path("job-postings/<uuid:posting_id>/applications/", PostingApplicationsView.as_view(), name="tenant-job-applications"),
    path("applications/", TenantReceivedApplicationsListView.as_view(), name="tenant-received-applications"),
    path("job-postings/<uuid:posting_id>/applications/<uuid:application_id>/", PostingApplicationReviewView.as_view(), name="tenant-job-application-review"),
    path(
        "job-postings/<uuid:posting_id>/applications/<uuid:application_id>/notes/",
        PostingApplicationNotesView.as_view(),
        name="tenant-job-application-notes",
    ),
    path(
        "job-postings/<uuid:posting_id>/applications/<uuid:application_id>/notes/<uuid:note_id>/send/",
        PostingApplicationNoteSendView.as_view(),
        name="tenant-job-application-note-send",
    ),
    path(
        "job-postings/<uuid:posting_id>/applications/<uuid:application_id>/credentials/<uuid:credential_id>/",
        PostingApplicationCredentialView.as_view(),
        name="tenant-job-application-credential",
    ),
]
