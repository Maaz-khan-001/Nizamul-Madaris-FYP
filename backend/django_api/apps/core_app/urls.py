from django.urls import path

from apps.core_app.views import (
    AboutPlatformView,
    FeatureFlagsView,
    HelpFaqListView,
    PrivacyPolicyView,
    TermsAndConditionsView,
)

urlpatterns = [
    path("feature-flags/", FeatureFlagsView.as_view(), name="platform-feature-flags"),
    path("about/", AboutPlatformView.as_view(), name="platform-about"),
    path("privacy-policy/", PrivacyPolicyView.as_view(), name="platform-privacy-policy"),
    path("terms-and-conditions/", TermsAndConditionsView.as_view(), name="platform-terms-and-conditions"),
    path("faqs/", HelpFaqListView.as_view(), name="platform-faqs"),
]
