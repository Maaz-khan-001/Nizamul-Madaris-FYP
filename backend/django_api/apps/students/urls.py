from django.urls import path

from apps.students.link_views import (
    MyStudentLinkRequestDecisionView,
    MyStudentLinkRequestListView,
    StudentAccountSearchView,
    StudentLinkRequestCancelView,
    StudentLinkRequestListCreateView,
)
from apps.students.lifecycle_views import (
    StudentGraduateView,
    StudentLifecycleHistoryView,
    StudentReadmitView,
    StudentWithdrawView,
)
from apps.students.views import (
    StudentDetailView,
    StudentEnrollmentCreateView,
    StudentEnrollmentDetailView,
    StudentListCreateView,
)

urlpatterns = [
    path("", StudentListCreateView.as_view(), name="student-list-create"),
    path("account-search/", StudentAccountSearchView.as_view(), name="student-account-search"),
    path("my-link-requests/", MyStudentLinkRequestListView.as_view(), name="student-my-link-requests"),
    path("my-link-requests/<uuid:request_id>/<str:action>/", MyStudentLinkRequestDecisionView.as_view(), name="student-my-link-decision"),
    path("link-requests/<uuid:request_id>/cancel/", StudentLinkRequestCancelView.as_view(), name="student-link-request-cancel"),
    path("<uuid:student_id>/link-requests/", StudentLinkRequestListCreateView.as_view(), name="student-link-requests"),
    path("<uuid:student_id>/withdraw/", StudentWithdrawView.as_view(), name="student-withdraw"),
    path("<uuid:student_id>/graduate/", StudentGraduateView.as_view(), name="student-graduate"),
    path("<uuid:student_id>/readmit/", StudentReadmitView.as_view(), name="student-readmit"),
    path("<uuid:student_id>/lifecycle/", StudentLifecycleHistoryView.as_view(), name="student-lifecycle"),
    path("<uuid:student_id>/", StudentDetailView.as_view(), name="student-detail"),
    path("<uuid:student_id>/enrollments/", StudentEnrollmentCreateView.as_view(), name="student-enrollment-create"),
    path("<uuid:student_id>/enrollments/<uuid:enrollment_id>/", StudentEnrollmentDetailView.as_view(), name="student-enrollment-detail"),
]
