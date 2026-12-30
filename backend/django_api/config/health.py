"""Health.py health."""

import logging

from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny

from apps.common.responses import success_response

logger = logging.getLogger(__name__)


@api_view(["GET"])
@permission_classes([AllowAny])
def liveness_check(request):
    return success_response(data={"status": "ok", "service": "nizam-ul-madaris"})


@api_view(["GET"])
@permission_classes([AllowAny])
def readiness_check(request):
    return None
