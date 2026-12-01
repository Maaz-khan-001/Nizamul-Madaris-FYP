from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly
from apps.common.access.engine import AccessGate
from apps.common.responses import success_response
from apps.students.serializers import StudentIdentityLinkSerializer


class StudentIdentityLinkView(APIView):

    access = OwnRecordsOnly(
        "a student account links its own portfolio; the service matches the caller's own CNIC/B-Form and date of birth, one narrow operation"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = StudentIdentityLinkSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})
