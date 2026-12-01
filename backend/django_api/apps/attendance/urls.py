from django.urls import path

from .views import (
    AttendanceAnalyticsView,
    AttendanceRosterView,
    AttendanceSessionCorrectionView,
    AttendanceSessionCreateView,
    AttendanceSessionDetailView,
    AttendanceSessionListView,
    AttendanceThresholdSettingView,
    LowAttendanceListView,
)

urlpatterns = [
    path("roster/", AttendanceRosterView.as_view(), name="attendance-roster"),
    path("sessions/", AttendanceSessionListView.as_view(), name="attendance-session-list"),
    path("sessions/create/", AttendanceSessionCreateView.as_view(), name="attendance-session-create"),
    path("sessions/<uuid:session_id>/", AttendanceSessionDetailView.as_view(), name="attendance-session-detail"),
    path("sessions/<uuid:session_id>/entries/", AttendanceSessionCorrectionView.as_view(), name="attendance-session-correct"),
    path("analytics/", AttendanceAnalyticsView.as_view(), name="attendance-analytics"),
    path("low-attendance/", LowAttendanceListView.as_view(), name="attendance-low-attendance"),
    path("settings/threshold/", AttendanceThresholdSettingView.as_view(), name="attendance-threshold-setting"),
]
