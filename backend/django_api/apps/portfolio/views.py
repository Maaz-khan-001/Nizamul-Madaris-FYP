from django.shortcuts import get_object_or_404
from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.db_context import madrasa_context
from apps.common.exceptions import NotFoundError
from apps.common.permissions import HasTenantMembership, TenantNotSuspended
from apps.common.resolve import get_in_madrasa
from apps.common.responses import success_response
from apps.students.field_sets import visible_student_fields
from apps.students.services import STUDENT_READ_CODES, readable_students
from apps.students.models import TenantStudent
from .models import AchievementRecord, DisciplineRecord
from .permissions import CanManageDisciplineAndAchievements, CanViewStudentPortfolio
from .serializers import (
    AchievementRecordCreateUpdateSerializer,
    AchievementRecordSerializer,
    DisciplineRecordCreateUpdateSerializer,
    DisciplineRecordSerializer,
    StudentPortfolioDisciplineAchievementsSerializer,
    StudentPortfolioHomeSerializer,
)
from .services import (
    delete_achievement_record,
    delete_discipline_record,
    get_student_discipline_and_achievements,
    get_student_portfolio_home,
)


class StudentPortfolioHomeView(APIView):

    access = {"GET": Requires(*STUDENT_READ_CODES, module="core", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request, student_id):
        student = get_in_madrasa(readable_students(request), request, student_id)
        data = get_student_portfolio_home(
            request.tenant,
            student.id,
            request_user=request.user,
            track_type=request.query_params.get("track_type"),
            visible_fields=visible_student_fields(request),
        )
        serializer = StudentPortfolioHomeSerializer(data)
        return success_response(data=serializer.data)


class MyPortfolioHomeView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request):
        return success_response(data={})


class StudentPortfolioAcademicHistoryView(APIView):

    permission_classes = [IsAuthenticated, CanViewStudentPortfolio]

    def get(self, request, student_id):
        return success_response(data={})


class StudentPortfolioDisciplineAchievementsView(APIView):

    permission_classes = [IsAuthenticated, CanViewStudentPortfolio]

    def get(self, request, student_id):
        student = get_object_or_404(TenantStudent, id=student_id)
        self.check_object_permissions(request, student)
        tenant = getattr(request, "tenant", None) or student.tenant
        with madrasa_context(student.tenant_id):
            data = get_student_discipline_and_achievements(tenant, student_id)
        serializer = StudentPortfolioDisciplineAchievementsSerializer(data)
        return success_response(data=serializer.data)


class StudentDisciplineCreateView(APIView):

    permission_classes = [
        IsAuthenticated,
        HasTenantMembership,
        TenantNotSuspended,
        CanManageDisciplineAndAchievements,
    ]

    def post(self, request, student_id):
        serializer = DisciplineRecordCreateUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class DisciplineDetailView(APIView):

    permission_classes = [
        IsAuthenticated,
        HasTenantMembership,
        TenantNotSuspended,
        CanManageDisciplineAndAchievements,
    ]

    def get(self, request, entry_id):
        record = DisciplineRecord.objects.filter(id=entry_id, tenant=request.tenant).first()
        if not record:
            raise NotFoundError("Discipline record not found.")
        return success_response(data=DisciplineRecordSerializer(record).data)

    def patch(self, request, entry_id):
        serializer = DisciplineRecordCreateUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request, entry_id):
        delete_discipline_record(request.tenant, entry_id)
        return success_response(message="Discipline entry deleted successfully.")


class StudentAchievementCreateView(APIView):

    permission_classes = [
        IsAuthenticated,
        HasTenantMembership,
        TenantNotSuspended,
        CanManageDisciplineAndAchievements,
    ]

    def post(self, request, student_id):
        serializer = AchievementRecordCreateUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AchievementDetailView(APIView):

    permission_classes = [
        IsAuthenticated,
        HasTenantMembership,
        TenantNotSuspended,
        CanManageDisciplineAndAchievements,
    ]

    def get(self, request, entry_id):
        record = AchievementRecord.objects.filter(id=entry_id, tenant=request.tenant).first()
        if not record:
            raise NotFoundError("Achievement record not found.")
        return success_response(data=AchievementRecordSerializer(record).data)

    def patch(self, request, entry_id):
        serializer = AchievementRecordCreateUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request, entry_id):
        delete_achievement_record(request.tenant, entry_id)
        return success_response(message="Achievement entry deleted successfully.")
