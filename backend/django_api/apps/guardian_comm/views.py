from __future__ import annotations

from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.access.modules import PARENT_COMMUNICATION
from apps.common.pagination import paginated_list
from apps.common.resolve import get_in_madrasa
from apps.common.responses import success_response
from apps.guardian_comm.serializers import (
    GuardianContactCreateSerializer,
    GuardianContactUpdateSerializer,
    ManualGuardianSmsSerializer,
    TenantGuardianSettingsSerializer,
)
from apps.guardian_comm.models import GuardianContact
from apps.guardian_comm.services import GuardianCommunicationService, GuardianContactService
from apps.students.models import TenantStudent

CONTACTS_VIEW = Requires("guardians.view", module=PARENT_COMMUNICATION, action_group="read")
CONTACTS_MANAGE = Requires("guardians.manage", module=PARENT_COMMUNICATION, action_group="daily_work")
MESSAGE_PREVIEW = Requires("guardians.manage", module=PARENT_COMMUNICATION, action_group="read")
LOG_VIEW = Requires("guardians.log.view", module=PARENT_COMMUNICATION, action_group="read")
LOG_RESEND = Requires("guardians.resend", module=PARENT_COMMUNICATION, action_group="daily_work")
SETTINGS_VIEW = Requires("guardians.log.view", "guardians.settings", module=PARENT_COMMUNICATION, action_group="read")
SETTINGS_EDIT = Requires("guardians.settings", module=PARENT_COMMUNICATION)


def _student(request: Request, tenant_student_id: str) -> TenantStudent:
    return get_in_madrasa(TenantStudent, request, tenant_student_id)


def _contact(request: Request, student: TenantStudent, pk: str) -> GuardianContact:
    return get_in_madrasa(GuardianContact.objects.filter(tenant_student_id=student.id), request, pk)


def _paginate(request: Request, queryset, serializer_class):
    return paginated_list(request, queryset, serializer_class=serializer_class)


class GuardianContactListCreateView(APIView):

    access = {"GET": CONTACTS_VIEW, "POST": CONTACTS_MANAGE}
    permission_classes = [AccessGate]

    def get(self, request: Request, tenant_student_id: str):
        return success_response(data={})

    def post(self, request: Request, tenant_student_id: str):
        serializer = GuardianContactCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class GuardianContactDetailView(APIView):

    access = {"GET": CONTACTS_VIEW, "PATCH": CONTACTS_MANAGE, "DELETE": CONTACTS_MANAGE}
    permission_classes = [AccessGate]

    def get(self, request: Request, tenant_student_id: str, pk: str):
        return success_response(data={})

    def patch(self, request: Request, tenant_student_id: str, pk: str):
        serializer = GuardianContactUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request: Request, tenant_student_id: str, pk: str):
        tenant = request.tenant
        contact = _contact(request, _student(request, tenant_student_id), pk)
        GuardianContactService.soft_delete_contact(
            tenant=tenant,
            tenant_student_id=contact.tenant_student_id,
            contact_id=contact.id,
            actor=request.user,
        )
        return success_response(message="Guardian contact deleted successfully.")


class GuardianMessagePreviewView(APIView):

    access = {"GET": MESSAGE_PREVIEW}
    permission_classes = [AccessGate]

    def get(self, request: Request, tenant_student_id: str, pk: str):
        return success_response(data={})


class GuardianManualSmsView(APIView):

    access = {"POST": CONTACTS_MANAGE}
    permission_classes = [AccessGate]

    def post(self, request: Request, tenant_student_id: str, pk: str):
        serializer = ManualGuardianSmsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class CommunicationLogListView(APIView):

    access = {"GET": LOG_VIEW}
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data={})


class CommunicationLogResendView(APIView):

    access = {"POST": LOG_RESEND}
    permission_classes = [AccessGate]

    def post(self, request: Request, pk: str):
        return success_response(data={})


class TenantGuardianSettingsView(APIView):

    access = {"GET": SETTINGS_VIEW, "PATCH": SETTINGS_EDIT}
    permission_classes = [AccessGate]

    def get(self, request: Request):
        tenant = request.tenant
        settings_obj = GuardianCommunicationService.get_settings(tenant)
        data = TenantGuardianSettingsSerializer(settings_obj).data
        return success_response(data=data)

    def patch(self, request: Request):
        serializer = TenantGuardianSettingsSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})
