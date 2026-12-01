from django.urls import path

from apps.examinations.views import (
    ExamCancelView,
    ExamCompleteView,
    ExamDetailView,
    ExamListCreateView,
    ExamTimetableNotifyView,
    MyExamsView,
    ExamPublishView,
    ExamTimetableEntryDetailView,
    ExamTimetablePublishView,
    ExamTimetableView,
)

urlpatterns = [
    path("exams/", ExamListCreateView.as_view(), name="exam-list-create"),
    path("exams/mine/", MyExamsView.as_view(), name="exam-mine"),
    path("exams/<uuid:pk>/", ExamDetailView.as_view(), name="exam-detail"),
    path("exams/<uuid:pk>/publish/", ExamPublishView.as_view(), name="exam-publish"),
    path("exams/<uuid:pk>/complete/", ExamCompleteView.as_view(), name="exam-complete"),
    path("exams/<uuid:pk>/cancel/", ExamCancelView.as_view(), name="exam-cancel"),
    path("exams/<uuid:pk>/timetable/", ExamTimetableView.as_view(), name="exam-timetable"),
    path("exams/<uuid:pk>/timetable/publish/", ExamTimetablePublishView.as_view(), name="exam-timetable-publish"),
    path("exams/<uuid:pk>/timetable/notify/", ExamTimetableNotifyView.as_view(), name="exam-timetable-notify"),
    path(
        "exams/<uuid:pk>/timetable/<uuid:entry_id>/",
        ExamTimetableEntryDetailView.as_view(),
        name="exam-timetable-entry-detail",
    ),
]
