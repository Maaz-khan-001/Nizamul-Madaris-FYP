from django.urls import path

from apps.references.views import ReferenceDetailView, ReferenceListView

urlpatterns = [
    path(
        "<str:ref_type>/",
        ReferenceListView.as_view(),
        name="reference-list",
    ),
    path(
        "<str:ref_type>/<uuid:item_id>/",
        ReferenceDetailView.as_view(),
        name="reference-detail",
    ),
]
