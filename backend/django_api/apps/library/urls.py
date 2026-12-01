from django.urls import path
from apps.library.views import (
    LibraryDocumentCreateView,
    LibraryDocumentDetailView,
    LibraryDocumentDownloadView,
    LibraryDocumentInteractionView,
    LibraryDocumentListView,
    LibraryDocumentRemoveInteractionView,
    LibraryStatsOverviewView,
    MyLibraryUploadsListView,
    PublicLibraryListView,
    SavedLibraryDocumentsListView,
)

urlpatterns = [
    path("library/", LibraryDocumentListView.as_view(), name="library-list"),
    path("library/upload/", LibraryDocumentCreateView.as_view(), name="library-create"),
    path(
        "library/my-uploads/",
        MyLibraryUploadsListView.as_view(),
        name="library-my-uploads",
    ),
    path(
        "library/saved/",
        SavedLibraryDocumentsListView.as_view(),
        name="library-saved",
    ),
    path("library/stats/", LibraryStatsOverviewView.as_view(), name="library-stats"),
    path(
        "library/<uuid:pk>/",
        LibraryDocumentDetailView.as_view(),
        name="library-detail",
    ),
    path(
        "library/<uuid:pk>/download/",
        LibraryDocumentDownloadView.as_view(),
        name="library-download",
    ),
    path(
        "library/<uuid:pk>/interactions/",
        LibraryDocumentInteractionView.as_view(),
        name="library-interactions",
    ),
    path(
        "library/<uuid:pk>/interactions/<str:interaction_type>/",
        LibraryDocumentRemoveInteractionView.as_view(),
        name="library-remove-interaction",
    ),
    path("public/library/", PublicLibraryListView.as_view(), name="public-library-list"),
]
