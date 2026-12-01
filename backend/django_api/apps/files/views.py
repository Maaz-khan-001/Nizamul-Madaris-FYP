import logging

from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly, Public
from apps.common.access.engine import AccessGate
from apps.common.responses import success_response

REGISTRATION_REVIEW_ROLES = {"super_admin"}
logger = logging.getLogger(__name__)

SIGNED_OUT_PURPOSES = frozenset({"institution_registration", "teacher_registration"})
OWN_FILE_PURPOSES = frozenset({"teacher_profile", "teacher_credential", "support_case_draft"})
PROFILE_PURPOSES = frozenset({
    "madrasa_profile", "madrasa_profile_pending", "madrasa_profile_logo", "madrasa_profile_gallery",
})
MADRASA_UPLOAD_CODES = {
    "staff_appointment": ("people.manage",),
    "academic_syllabus": ("syllabus.manage",),
    "academic_results": ("results.manage_sheet",),
    "student_profile_photo": ("students.create", "students.edit"),
}
MADRASA_READ_CODES = {
    "staff_appointment": ("people.manage",),
    "tenant_student": ("students.view_full", "students.view_scoped"),
    "student_profile_photo": ("students.view_full", "students.edit"),
    "madrasa_profile": ("profile.edit",),
    "madrasa_profile_logo": ("profile.edit",),
    "madrasa_profile_gallery": ("profile.edit",),
    "madrasa_profile_pending": ("profile.edit",),
    "madrasa_syllabus": ("syllabus.manage",),
    "madrasa_syllabus_pending": ("syllabus.manage",),
    "academic_syllabus": ("syllabus.manage",),
    "result_pdf": ("results.manage_sheet", "results.enter"),
    "academic_results": ("results.manage_sheet",),
}


INLINE_CONTENT_TYPES = frozenset({
    "application/pdf", "image/jpeg", "image/png", "image/webp",
    "audio/mpeg", "audio/mp4", "audio/wav", "audio/ogg", "audio/aac", "video/mp4", "video/webm", "image/gif",
})


class FileUploadView(APIView):

    access = {
        "POST": Public(
            "Registration documents are uploaded before an account exists: a signed-out caller may upload only "
            "registration purposes, stored with no madrasa; madrasa files need a verified member with the permission",
            module="core", action_group="daily_work",
        ),
    }
    permission_classes = [AccessGate]
    parser_classes = [MultiPartParser, FormParser]

    def post(self, request: Request):
        return success_response(data={})


class FileDetailView(APIView):

    access = {
        "GET": OwnRecordsOnly(
            "Any signed-in account; the file's purpose and owner decide (another madrasa's file answers 404)",
            module="core", action_group="read",
        ),
    }
    permission_classes = [AccessGate]

    def get(self, request: Request, file_id: str):
        return success_response(data={})


class FileDownloadView(APIView):

    access = {
        "GET": Public(
            "A short-lived signed token, issued only to a caller who passed the file's own check, opens the "
            "file; without a token the caller must be signed in and pass the purpose and madrasa check",
            module="core", action_group="read",
        ),
    }
    permission_classes = [AccessGate]

    def get(self, request: Request, file_id: str):
        return success_response(data={})
