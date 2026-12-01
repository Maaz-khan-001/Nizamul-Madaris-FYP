from django.urls import path

from apps.complaints.views import (
    AdminSupportCaseAssignView,
    AdminSupportCaseDetailView,
    AdminSupportCaseListView,
    AdminSupportCaseMessageView,
    AdminSupportCaseStatusView,
    SupportCaseDetailView,
    SupportCaseListCreateView,
    SupportCaseSubmitterMessageView,
)


urlpatterns = [
    path("support-cases/", SupportCaseListCreateView.as_view(), name="support-case-list-create"),
    path("support-cases/<uuid:case_id>/", SupportCaseDetailView.as_view(), name="support-case-detail"),
    path("support-cases/<uuid:case_id>/messages/", SupportCaseSubmitterMessageView.as_view(), name="support-case-message-create"),
    path("admin/support-cases/", AdminSupportCaseListView.as_view(), name="admin-support-case-list"),
    path("admin/support-cases/<uuid:case_id>/", AdminSupportCaseDetailView.as_view(), name="admin-support-case-detail"),
    path("admin/support-cases/<uuid:case_id>/assign/", AdminSupportCaseAssignView.as_view(), name="admin-support-case-assign"),
    path("admin/support-cases/<uuid:case_id>/messages/", AdminSupportCaseMessageView.as_view(), name="admin-support-case-message-create"),
    path("admin/support-cases/<uuid:case_id>/status/", AdminSupportCaseStatusView.as_view(), name="admin-support-case-status"),
]
