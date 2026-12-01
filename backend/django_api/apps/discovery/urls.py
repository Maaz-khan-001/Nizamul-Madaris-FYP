from django.urls import path

from apps.discovery.views import (
    FavouriteDetailView,
    FavouriteListView,
    PublicInstitutionDetailView,
    PublicInstitutionListView,
)

app_name = "discovery"

urlpatterns = [
    path("public/institutions/", PublicInstitutionListView.as_view(), name="public-institutions-list"),
    path("public/institutions/<uuid:tenant_id>/", PublicInstitutionDetailView.as_view(), name="public-institution-detail"),
    path("favourites/", FavouriteListView.as_view(), name="favourites-list"),
    path("favourites/<uuid:tenant_id>/", FavouriteDetailView.as_view(), name="favourite-detail"),
]
