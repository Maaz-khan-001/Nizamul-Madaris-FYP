from django.db import transaction

from apps.common.access.scope import ScopeFields, narrow_any
from apps.students.models import (
    StudentAccountLink,
    TenantSchoolClass,
    TenantSchoolSection,
    TenantStudent,
    TenantStudentEnrollment,
)


IDENTITY_CHANGE_AUDIT_CODE = "student.identity_changed"


class StudentAccountLinkError(ValueError):

    def __init__(self, code: str, message: str):
        super().__init__(message)
        self.code = code
        self.message = message


def details_missing_for(student: TenantStudent) -> bool:
    return False


class PossibleDuplicateStudent(Exception):

    def __init__(self, matches: list[dict]):
        super().__init__("POSSIBLE_DUPLICATE_STUDENT")
        self.matches = matches


class StudentAccountLinkService:

    @classmethod
    def link_identity(cls, *, user, cnic_or_bform: str, dob, request=None) -> StudentAccountLink:
        from apps.common.resolve import platform_alias

        with transaction.atomic(using=platform_alias("student_identity_lookup", actor=user)), transaction.atomic():
            return cls._link_identity(user=user, cnic_or_bform=cnic_or_bform, dob=dob, request=request)

    @classmethod
    def _link_identity(cls, *, user, cnic_or_bform: str, dob, request=None) -> StudentAccountLink:
        return None


STUDENT_READ_CODES = ("students.view_full", "students.view_scoped", "students.view_fee_list", "students.view_class_list")
STUDENT_SCOPE_FIELDS = ScopeFields(
    darja="enrollments__darja_id", school_class="enrollments__school_class_id",
    school_section="enrollments__school_section_id", subject=None,
)


def readable_students(request):
    from apps.common.resolve import in_madrasa

    queryset = in_madrasa(TenantStudent, request).prefetch_related(
        "enrollments__programme", "enrollments__darja", "enrollments__school_class", "enrollments__school_section"
    )
    return narrow_any(queryset, getattr(request, "access", None), STUDENT_READ_CODES, STUDENT_SCOPE_FIELDS).distinct()


class StudentAccessService:

    MANAGE_ROLES = {"owner_admin", "academic_manager"}
    READ_ROLES = MANAGE_ROLES | {"viewer", "finance_manager"}

    @staticmethod
    def active_role(request) -> str | None:
        membership = getattr(request, "tenant_membership", None) or getattr(getattr(request, "_request", None), "tenant_membership", None)
        return membership.active_role if membership else None

    @classmethod
    def can_manage(cls, request) -> bool:
        return cls.active_role(request) in cls.MANAGE_ROLES

    @classmethod
    def can_read(cls, request) -> bool:
        return False

    @classmethod
    def scoped_student_queryset(cls, request):
        return None


class StudentRecordService:

    @classmethod
    @transaction.atomic
    def create_student(cls, tenant, actor, validated_data: dict) -> TenantStudent:
        return None

    @classmethod
    @transaction.atomic
    def update_student(cls, tenant, actor, student: TenantStudent, validated_data: dict, request=None) -> TenantStudent:
        return None


    @classmethod
    @transaction.atomic
    def add_enrollment(cls, tenant, actor, student: TenantStudent, validated_data: dict, emit=True) -> TenantStudentEnrollment:
        return None

    @classmethod
    @transaction.atomic
    def update_enrollment(cls, tenant, actor, enrollment: TenantStudentEnrollment, validated_data: dict) -> TenantStudentEnrollment:
        return None


class SchoolStructureService:
    @staticmethod
    def ensure_hybrid(tenant):
        if not tenant.is_hybrid():
            raise ValueError("HYBRID_ONLY")

    @staticmethod
    @transaction.atomic
    def create_class(tenant, actor, validated_data: dict) -> TenantSchoolClass:
        SchoolStructureService.ensure_hybrid(tenant)
        return TenantSchoolClass.objects.create(tenant=tenant, created_by=actor, updated_by=actor, **validated_data)

    @staticmethod
    @transaction.atomic
    def update_class(tenant, actor, school_class: TenantSchoolClass, validated_data: dict) -> TenantSchoolClass:
        return None

    @staticmethod
    @transaction.atomic
    def create_section(tenant, school_class: TenantSchoolClass, validated_data: dict) -> TenantSchoolSection:
        SchoolStructureService.ensure_hybrid(tenant)
        validated_data.pop("school_class", None)
        return TenantSchoolSection.objects.create(tenant=tenant, school_class=school_class, **validated_data)

    @staticmethod
    @transaction.atomic
    def update_section(tenant, school_class: TenantSchoolClass, section: TenantSchoolSection, validated_data: dict) -> TenantSchoolSection:
        return None
