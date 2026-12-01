"""Academics views 2."""
from django.db import transaction
from rest_framework.views import APIView

from apps.academics.models import ResultPdfUpload
from apps.academics.serializers import (
    TenantGradeBandSetSerializer,
)
from apps.academics.views import MANAGE_SETUP
from apps.common.access.engine import AccessGate
from apps.common.responses import success_response


class GradeBandDefaultsView(APIView):

    access = {"POST": MANAGE_SETUP}
    permission_classes = [AccessGate]

    @transaction.atomic
    def post(self, request):
        serializer = TenantGradeBandSetSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


def apply_result_file_update(request, result_file: ResultPdfUpload, data: dict) -> ResultPdfUpload:
    return None
