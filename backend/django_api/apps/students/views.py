from rest_framework import status
from rest_framework.views import APIView

from apps.common.access import Requires
from apps.common.access.engine import AccessGate
from apps.common.resolve import get_in_madrasa, in_madrasa
from apps.common.pagination import LookupPagination, paginated_list
from apps.common.responses import error_response, success_response
from apps.students.models import TenantSchoolClass
from apps.students.serializers import (
    TenantSchoolClassSerializer,
    TenantSchoolSectionSerializer,
    TenantStudentCreateSerializer,
    TenantStudentEnrollmentSerializer,
    TenantStudentSerializer,
    TenantStudentUpdateSerializer,
)
from apps.students.services import STUDENT_READ_CODES, SchoolStructureService, readable_students

READ_STUDENTS = Requires(*STUDENT_READ_CODES, module="core", action_group="read")
MANAGE_STRUCTURE = Requires("academic.manage", module="core", action_group="daily_work")
EDIT_STUDENTS = Requires("students.edit", module="core", action_group="daily_work")
ADMIT_STUDENTS = Requires("students.edit", module="core", action_group="growth")


class StudentListCreateView(APIView):
    access = {
        "GET": READ_STUDENTS,
        "POST": Requires("students.create", module="core", action_group="growth"),
    }
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})

    def post(self, request):
        serializer = TenantStudentCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class StudentDetailView(APIView):
    access = {"GET": READ_STUDENTS, "PATCH": EDIT_STUDENTS}
    permission_classes = [AccessGate]

    def get_object(self, request, student_id):
        return get_in_madrasa(readable_students(request), request, student_id)

    def get(self, request, student_id):
        return success_response(data=TenantStudentSerializer(self.get_object(request, student_id), context={"request": request}).data)

    def patch(self, request, student_id):
        serializer = TenantStudentUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class StudentEnrollmentCreateView(APIView):
    access = {"POST": ADMIT_STUDENTS}
    permission_classes = [AccessGate]

    def post(self, request, student_id):
        serializer = TenantStudentEnrollmentSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class StudentEnrollmentDetailView(APIView):
    access = {"PATCH": EDIT_STUDENTS}
    permission_classes = [AccessGate]

    def patch(self, request, student_id, enrollment_id):
        serializer = TenantStudentEnrollmentSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class SchoolClassListCreateView(APIView):
    access = {
        "GET": Requires(*STUDENT_READ_CODES, "academic.view", module="core", action_group="read"),
        "POST": MANAGE_STRUCTURE,
    }
    permission_classes = [AccessGate]

    def get(self, request):
        if getattr(request.tenant, "institution_type", "madrasa_only") != "hybrid":
            return paginated_list(request, [], pagination_class=LookupPagination)
        qs = in_madrasa(TenantSchoolClass, request).order_by("sort_order", "display_name")
        return paginated_list(request, qs, serializer_class=TenantSchoolClassSerializer, pagination_class=LookupPagination)

    def post(self, request):
        serializer = TenantSchoolClassSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            school_class = SchoolStructureService.create_class(request.tenant, request.user, serializer.validated_data)
        except ValueError:
            return error_response("hybrid_only", "School classes are available only for hybrid tenants.", status.HTTP_404_NOT_FOUND)
        return success_response(data=TenantSchoolClassSerializer(school_class).data, http_status=status.HTTP_201_CREATED)


class SchoolClassSectionCreateView(APIView):
    access = {"POST": MANAGE_STRUCTURE}
    permission_classes = [AccessGate]

    def post(self, request, class_id):
        school_class = get_in_madrasa(TenantSchoolClass, request, class_id)
        serializer = TenantSchoolSectionSerializer(
            data={**request.data, "school_class": str(school_class.id)}, context={"request": request},
        )
        serializer.is_valid(raise_exception=True)
        try:
            section = SchoolStructureService.create_section(request.tenant, school_class, serializer.validated_data)
        except ValueError:
            return error_response("hybrid_only", "School sections are available only for hybrid tenants.", status.HTTP_404_NOT_FOUND)
        return success_response(data=TenantSchoolSectionSerializer(section).data, http_status=status.HTTP_201_CREATED)


class SchoolClassDetailView(APIView):
    access = {"PATCH": MANAGE_STRUCTURE}
    permission_classes = [AccessGate]

    def patch(self, request, class_id):
        school_class = get_in_madrasa(TenantSchoolClass, request, class_id)
        serializer = TenantSchoolClassSerializer(school_class, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        try:
            updated = SchoolStructureService.update_class(
                request.tenant, request.user, school_class, serializer.validated_data
            )
        except ValueError:
            return error_response("hybrid_only", "School classes are available only for hybrid tenants.", status.HTTP_404_NOT_FOUND)
        return success_response(data=TenantSchoolClassSerializer(updated).data)


class SchoolClassSectionDetailView(APIView):
    access = {"PATCH": MANAGE_STRUCTURE}
    permission_classes = [AccessGate]

    def patch(self, request, class_id, section_id):
        serializer = TenantSchoolSectionSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})
