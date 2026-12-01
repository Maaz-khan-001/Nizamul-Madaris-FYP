from django.urls import path

from apps.admin_ops.views import (
    AdminAuditLogView,
    AdminBillingSnapshotAdjustmentView,
    AdminBillingSnapshotDetailView,
    AdminContentReportDecisionView,
    AdminContentReportListView,
    AdminPlatformAnalyticsView,
    AdminReferenceCreateView,
    AdminReferenceUpdateView,
    AdminSubscriptionListView,
    AdminSubscriptionOverrideView,
    AdminTeacherCredentialDecisionView,
    AdminTeacherCredentialListView,
    AdminUserListView,
    AdminUserStatusView,
    AdminTenantModulesView,
)

urlpatterns = [
    path("content-reports/", AdminContentReportListView.as_view(), name="admin-content-reports"),
    path("content-reports/<uuid:case_id>/decision/", AdminContentReportDecisionView.as_view(), name="admin-content-report-decision"),
    path("teacher-credentials/", AdminTeacherCredentialListView.as_view(), name="admin-teacher-credentials"),
    path("teacher-credentials/<uuid:credential_id>/decision/", AdminTeacherCredentialDecisionView.as_view(), name="admin-teacher-credential-decision"),
    path("users/", AdminUserListView.as_view(), name="admin-users"),
    path("users/<uuid:user_id>/status/", AdminUserStatusView.as_view(), name="admin-user-status"),
    path("reference/<str:ref_type>/", AdminReferenceCreateView.as_view(), name="admin-reference-create"),
    path("reference/<str:ref_type>/<uuid:row_id>/", AdminReferenceUpdateView.as_view(), name="admin-reference-update"),
    path("analytics/platform/", AdminPlatformAnalyticsView.as_view(), name="admin-platform-analytics"),
    path("audit-log/", AdminAuditLogView.as_view(), name="admin-audit-log"),
    path("subscriptions/", AdminSubscriptionListView.as_view(), name="admin-subscriptions"),
    path("subscriptions/<uuid:subscription_id>/override/", AdminSubscriptionOverrideView.as_view(), name="admin-subscription-override"),
    path("billing-snapshots/<uuid:tenant_id>/adjust/", AdminBillingSnapshotAdjustmentView.as_view(), name="admin-billing-snapshot-adjust"),
    path("tenants/<uuid:tenant_id>/modules/", AdminTenantModulesView.as_view(), name="admin-tenant-modules"),
    path("billing-snapshots/<uuid:snapshot_id>/", AdminBillingSnapshotDetailView.as_view(), name="admin-billing-snapshot-detail"),
]
