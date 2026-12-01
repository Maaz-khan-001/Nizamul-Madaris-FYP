from django.urls import path

from apps.files.views import FileDetailView, FileDownloadView, FileUploadView

urlpatterns = [
    path("upload/", FileUploadView.as_view(), name="files-upload"),
    path("<uuid:file_id>/download/", FileDownloadView.as_view(), name="files-download"),
    path("<uuid:file_id>/", FileDetailView.as_view(), name="files-detail"),
]
