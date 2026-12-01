from django.urls import path

from apps.identity.account_views import (
    StudentIdentityLinkView,
)
from apps.identity.views import ChangePasswordView

urlpatterns = [
    path("link-student-identity/", StudentIdentityLinkView.as_view(), name="account-link-student-identity"),
    path("change-password/", ChangePasswordView.as_view(), name="account-change-password"),
]
