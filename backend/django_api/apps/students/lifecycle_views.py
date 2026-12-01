from __future__ import annotations

from rest_framework import serializers
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.resolve import get_in_madrasa
from apps.common.responses import success_response
from apps.students.models import StudentLifecycleEvent, TenantStudent
from apps.students.serializers import TenantStudentEnrollmentSerializer

EDIT = Requires("students.withdraw", module="core", action_group="daily_work")
ADMIT = Requires("students.edit", module="core", action_group="growth")
SEE_HISTORY = Requires("students.view_full", "students.edit", module="core", action_group="read")


class _WithdrawIn(serializers.Serializer):
    last_day = serializers.DateField()
    reason = serializers.CharField(max_length=500)


class _GraduateIn(serializers.Serializer):
    effective_date = serializers.DateField()
    reason = serializers.CharField(max_length=500, required=False, allow_blank=True)


class _ReadmitIn(serializers.Serializer):
    effective_date = serializers.DateField()
    reason = serializers.CharField(max_length=500, required=False, allow_blank=True)
    enrollments = TenantStudentEnrollmentSerializer(many=True, required=False)


class _EventOut(serializers.ModelSerializer):
    class Meta:
        model = StudentLifecycleEvent
        fields = ["id", "kind", "effective_date", "reason", "created_at"]


def _student(request, student_id):
    return get_in_madrasa(TenantStudent, request, student_id)


class StudentWithdrawView(APIView):
    access = {"POST": EDIT}
    permission_classes = [AccessGate]

    def post(self, request, student_id):
        return success_response(data={})


class StudentGraduateView(APIView):
    access = {"POST": EDIT}
    permission_classes = [AccessGate]

    def post(self, request, student_id):
        return success_response(data={})


class StudentReadmitView(APIView):
    access = {"POST": ADMIT}
    permission_classes = [AccessGate]

    def post(self, request, student_id):
        return success_response(data={})


class StudentLifecycleHistoryView(APIView):
    access = {"GET": SEE_HISTORY}
    permission_classes = [AccessGate]

    def get(self, request, student_id):
        student = _student(request, student_id)
        rows = StudentLifecycleEvent.objects.filter(tenant=request.tenant, tenant_student=student)
        return success_response(data=_EventOut(rows, many=True).data)
