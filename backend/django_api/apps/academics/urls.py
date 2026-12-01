from django.urls import path

from apps.academics.views import (
    AcademicResultCardDataView,
    DarsENizamiResultDetailView,
    DarsENizamiResultSubmissionView,
    DarsENizamiRosterView,
    ResultPdfUploadDetailView,
    ResultPdfUploadListCreateView,
    SchoolTrackResultDetailView,
    SchoolTrackResultSubmissionView,
    SchoolTrackRosterView,
    TenantGradeBandSetDetailView,
    TenantGradeBandSetListCreateView,
    TenantSyllabusDetailView,
    TenantSyllabusListCreateView,
)
from apps.academics.views_bands import GradeBandDefaultsView
from apps.academics.views_results import MyResultsView, ResultSheetListView

urlpatterns = [
    path("grade-bands/defaults/", GradeBandDefaultsView.as_view(), name="grade-band-defaults"),

    path("results/", ResultSheetListView.as_view(), name="result-sheet-list"),
    path("results/mine/", MyResultsView.as_view(), name="result-mine"),

    path("syllabus/", TenantSyllabusListCreateView.as_view(), name="tenant-syllabus-list"),
    path("syllabus/<uuid:pk>/", TenantSyllabusDetailView.as_view(), name="tenant-syllabus-detail"),

    path("grade-bands/", TenantGradeBandSetListCreateView.as_view(), name="grade-band-list-create"),
    path("grade-bands/<uuid:pk>/", TenantGradeBandSetDetailView.as_view(), name="grade-band-detail"),

    path("dars-e-nizami/roster/", DarsENizamiRosterView.as_view(), name="dars-e-nizami-roster"),
    path("dars-e-nizami/results/", DarsENizamiResultSubmissionView.as_view(), name="dars-e-nizami-results-submit"),
    path("dars-e-nizami/results/<uuid:pk>/", DarsENizamiResultDetailView.as_view(), name="dars-e-nizami-results-detail"),

    path("school-track/roster/", SchoolTrackRosterView.as_view(), name="school-track-roster"),
    path("school-track/results/", SchoolTrackResultSubmissionView.as_view(), name="school-track-results-submit"),
    path("school-track/results/<uuid:pk>/", SchoolTrackResultDetailView.as_view(), name="school-track-results-detail"),
    path("results/<uuid:pk>/card-data/", AcademicResultCardDataView.as_view(), name="result-card-data"),

    path("result-files/", ResultPdfUploadListCreateView.as_view(), name="result-pdf-list-create"),
    path("result-files/<uuid:pk>/", ResultPdfUploadDetailView.as_view(), name="result-pdf-detail"),
]
