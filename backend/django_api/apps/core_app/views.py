from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import Public
from apps.common.access.engine import AccessGate
from apps.common.responses import success_response
from apps.core_app.services import (
    get_about_platform,
    get_faqs,
    get_privacy_policy,
    get_public_feature_flags,
    get_terms_and_conditions,
)


class FeatureFlagsView(APIView):

    access = Public(
        "the app reads the public feature switches before sign-in to hide or show screens; no madrasa or personal data"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data=get_public_feature_flags())


class AboutPlatformView(APIView):

    access = Public(
        "the same public platform description for everyone (shown on the welcome screen); no madrasa or personal data"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data=get_about_platform())


class PrivacyPolicyView(APIView):

    access = Public(
        "the privacy policy must be readable before an account exists; one text for everyone"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data=get_privacy_policy())


class TermsAndConditionsView(APIView):

    access = Public(
        "the terms must be readable before registration; one text for everyone"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data=get_terms_and_conditions())


class HelpFaqListView(APIView):

    access = Public(
        "general help topics shown on the sign-in and welcome screens; one list for everyone, no madrasa or personal data"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        category = request.query_params.get("category")
        query = request.query_params.get("search") or request.query_params.get("q")
        return success_response(data=get_faqs(category=category, query=query))
