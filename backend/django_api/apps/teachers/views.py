from django.db.models import Count
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.exceptions import NotFound
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly, Requires
from apps.common.access.engine import AccessGate

from apps.common.pagination import paginated_list
from apps.common.resolve import get_in_madrasa
from apps.common.responses import success_response
from apps.teachers.models import JobApplication, JobPosting, TeacherProfile
from apps.teachers.serializers import (
    ApplicationReviewSerializer,
    JobApplicationDetailSerializer,
    JobApplicationListSerializer,
    JobApplicationNoteCreateSerializer,
    JobApplicationNoteSerializer,
    JobApplicationSerializer,
    JobPostingSerializer,
    StaffAppointmentSerializer,
    TeacherCredentialCreateSerializer,
    TeacherJobApplicationSerializer,
    TeacherProfileSerializer,
    TeacherProfileUpdateSerializer,
)
from apps.teachers.services import JobPostingService, StaffService


STAFF_VIEW = Requires("people.view", module="core", action_group="read")
STAFF_ADD = Requires("people.manage", module="core", action_group="growth")
STAFF_EDIT = Requires("people.manage", module="core", action_group="daily_work")
JOBS_VIEW = Requires("jobs.view", module="core", action_group="read")
JOBS_POST = Requires("jobs.manage", module="core", action_group="growth")
JOBS_EDIT = Requires("jobs.manage", module="core", action_group="daily_work")
APPLICATIONS_VIEW = Requires("applications.view", module="core", action_group="read")
APPLICATIONS_DECIDE = Requires("applications.decide", module="core", action_group="daily_work")
APPLICANT_CREDENTIAL = Requires("applications.decide", module="core", action_group="read")

PERSONAL = "support"


def _staff_queryset(tenant):
    return None


def _posting_queryset(tenant):
    return JobPosting.objects.filter(tenant=tenant, deleted_at__isnull=True).select_related(
        "maslak_preference", "location"
    ).prefetch_related("subject_requirement_rows__subject").annotate(application_count=Count("applications"))


ASSIGNED_BY_MANAGER = "Assigned from the staff screen"


def _scope_reason(request, appointment, validated_data) -> str:
    if not StaffService.scope_change_requested(appointment, validated_data):
        return ""
    if StaffService.scope_narrowed(appointment, validated_data):
        from apps.common.reasons import required_reason

        return required_reason(request)
    return ASSIGNED_BY_MANAGER


class StaffListCreateView(APIView):
    access = {"GET": STAFF_VIEW, "POST": STAFF_ADD}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})

    def post(self, request):
        serializer = StaffAppointmentSerializer(data=request.data, context={"request": request})
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class StaffDetailView(APIView):
    access = {"GET": STAFF_VIEW, "PATCH": STAFF_EDIT}
    permission_classes = [AccessGate]

    def get_object(self, request, staff_id):
        return get_in_madrasa(_staff_queryset(request.tenant), request, staff_id)

    def get(self, request, staff_id):
        appointment = self.get_object(request, staff_id)
        return success_response(
            data=StaffAppointmentSerializer(appointment, context={"request": request}).data
        )

    def patch(self, request, staff_id):
        serializer = StaffAppointmentSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class JobPostingListCreateView(APIView):
    access = {"GET": JOBS_VIEW, "POST": JOBS_POST}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})

    def post(self, request):
        serializer = JobPostingSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        posting = JobPostingService.create_posting(request.tenant, request.user, serializer.validated_data)
        posting = _posting_queryset(request.tenant).get(pk=posting.id)
        return success_response(data=JobPostingSerializer(posting).data, http_status=status.HTTP_201_CREATED)


class JobPostingDetailView(APIView):
    access = {"GET": JOBS_VIEW, "PATCH": JOBS_EDIT, "DELETE": JOBS_EDIT}
    permission_classes = [AccessGate]

    def get_object(self, request, posting_id):
        JobPostingService.expire_due_postings(tenant=request.tenant)
        return get_in_madrasa(_posting_queryset(request.tenant), request, posting_id)

    def get(self, request, posting_id):
        posting = self.get_object(request, posting_id)
        return success_response(data=JobPostingSerializer(posting).data)

    def patch(self, request, posting_id):
        serializer = JobPostingSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request, posting_id):
        return success_response(data={})


class PostingApplicationsView(APIView):
    access = {"GET": APPLICATIONS_VIEW}
    permission_classes = [AccessGate]

    def get(self, request, posting_id):
        instance = get_object_or_404(JobPosting.objects.none(), pk=posting_id)
        return success_response(data=JobApplicationListSerializer(instance).data)


class TenantReceivedApplicationsListView(APIView):

    access = {"GET": APPLICATIONS_VIEW}
    permission_classes = [AccessGate]

    def get(self, request):
        queryset = JobApplication.objects.none()
        return paginated_list(request, queryset, serializer_class=JobApplicationListSerializer)


class PostingApplicationReviewView(APIView):
    access = {"GET": APPLICATIONS_VIEW, "PATCH": APPLICATIONS_DECIDE}
    permission_classes = [AccessGate]

    def get(self, request, posting_id, application_id):
        instance = get_object_or_404(JobPosting.objects.none(), pk=posting_id)
        return success_response(data=JobApplicationDetailSerializer(instance).data)

    def patch(self, request, posting_id, application_id):
        serializer = ApplicationReviewSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class PostingApplicationNotesView(APIView):

    access = {"POST": APPLICATIONS_DECIDE}
    permission_classes = [AccessGate]

    def post(self, request, posting_id, application_id):
        serializer = JobApplicationNoteCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class PostingApplicationNoteSendView(APIView):

    access = {"POST": APPLICATIONS_DECIDE}
    permission_classes = [AccessGate]

    def post(self, request, posting_id, application_id, note_id):
        serializer = JobApplicationNoteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class PostingApplicationCredentialView(APIView):

    access = {"GET": APPLICANT_CREDENTIAL}
    permission_classes = [AccessGate]

    def get(self, request, posting_id, application_id, credential_id):
        return success_response(data={})


def _teacher_profile_queryset(user):
    return TeacherProfile.objects.filter(user=user).select_related(
        "maslak", "location"
    ).prefetch_related("subjects", "credentials")


class TeacherProfileView(APIView):

    access = {
        "GET": OwnRecordsOnly("the caller's own teacher profile (the queryset filters user=request.user)", action_group="read"),
        "PATCH": OwnRecordsOnly("the caller's own teacher profile", action_group=PERSONAL),
    }
    permission_classes = [AccessGate]

    def _get_profile(self, request):
        profile = _teacher_profile_queryset(request.user).first()
        if profile is None:
            raise NotFound("Teacher profile not found.")
        return profile

    def get(self, request):
        profile = self._get_profile(request)
        return success_response(data=TeacherProfileSerializer(profile).data)

    def patch(self, request):
        serializer = TeacherProfileUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TeacherCredentialCreateView(APIView):

    access = {"POST": OwnRecordsOnly("a credential for the caller's own approved teacher profile", action_group=PERSONAL)}
    permission_classes = [AccessGate]

    def post(self, request):
        serializer = TeacherCredentialCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TeacherJobPostingListView(APIView):

    access = {
        "GET": OwnRecordsOnly(
            "the job board for the caller's own approved teacher profile: open postings of every madrasa (declared cross-madrasa path job_board)",
            action_group="read",
        ),
    }
    permission_classes = [AccessGate]

    def get(self, request):
        queryset = TeacherProfile.objects.none()
        return paginated_list(request, queryset, serializer_class=JobPostingSerializer)


class TeacherJobPostingDetailView(APIView):

    access = {
        "GET": OwnRecordsOnly(
            "one open posting of the job board, or one the caller applied to (declared cross-madrasa path job_board)",
            action_group="read",
        ),
    }
    permission_classes = [AccessGate]

    def get(self, request, posting_id):
        instance = get_object_or_404(TeacherProfile.objects.none(), pk=posting_id)
        return success_response(data=JobPostingSerializer(instance).data)


class TeacherApplyView(APIView):

    access = {"POST": OwnRecordsOnly("an application made by the caller's own teacher profile to an open posting", action_group=PERSONAL)}
    permission_classes = [AccessGate]

    def post(self, request, posting_id):
        serializer = JobApplicationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TeacherApplicationsView(APIView):
    access = {"GET": OwnRecordsOnly("the caller's own applications across madaris (declared cross-madrasa path own_applications)", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request):
        queryset = TeacherProfile.objects.none()
        return paginated_list(request, queryset, serializer_class=TeacherJobApplicationSerializer)


class TeacherApplicationActionView(APIView):

    access = {"POST": OwnRecordsOnly("the caller's own application: accept, decline or withdraw", action_group=PERSONAL)}
    permission_classes = [AccessGate]

    def post(self, request, application_id, action):
        serializer = TeacherJobApplicationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TeacherApplicationWithdrawView(APIView):

    access = {"DELETE": OwnRecordsOnly("the caller's own application: withdraw", action_group=PERSONAL)}
    permission_classes = [AccessGate]

    def delete(self, request, application_id):
        return success_response(data={})
