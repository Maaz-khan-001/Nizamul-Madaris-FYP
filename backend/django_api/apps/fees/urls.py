from django.urls import path

from apps.fees.views import (
    FeeAnalyticsView,
    FeeAssignmentCreateView,
    FeeBulkAssignmentCreateView,
    FeeCollectionCreateView,
    FeeCollectionReceiptView,
    FeeCollectionVoidView,
    FeeDiscountApplyView,
    FeeDueRecordDetailView,
    FeeDueRecordListView,
    FeeInstallmentCreateView,
    FeeProcessOverdueView,
    FeeStructureDetailView,
    FeeStructureListCreateView,
)

urlpatterns = [
    path("structures/", FeeStructureListCreateView.as_view(), name="fee-structure-list-create"),
    path("structures/<uuid:pk>/", FeeStructureDetailView.as_view(), name="fee-structure-detail"),

    path("assignments/", FeeAssignmentCreateView.as_view(), name="fee-assignment-create"),
    path("assignments/bulk/", FeeBulkAssignmentCreateView.as_view(), name="fee-bulk-assignment-create"),
    path("due-records/", FeeDueRecordListView.as_view(), name="fee-due-record-list"),
    path("due-records/<uuid:pk>/", FeeDueRecordDetailView.as_view(), name="fee-due-record-detail"),
    path("due-records/<uuid:pk>/installments/", FeeInstallmentCreateView.as_view(), name="fee-installment-create"),

    path("collections/", FeeCollectionCreateView.as_view(), name="fee-collection-create"),
    path("collections/<uuid:pk>/receipt/", FeeCollectionReceiptView.as_view(), name="fee-collection-receipt"),
    path("collections/<uuid:pk>/void/", FeeCollectionVoidView.as_view(), name="fee-collection-void"),

    path("discounts/", FeeDiscountApplyView.as_view(), name="fee-discount-apply"),

    path("analytics/", FeeAnalyticsView.as_view(), name="fee-analytics"),
    path("process-overdue/", FeeProcessOverdueView.as_view(), name="fee-process-overdue"),
]
