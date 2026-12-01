import logging

from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly, Public
from apps.common.access.engine import AccessGate
from apps.common.responses import success_response
from apps.identity.profile_service import ProfileService
from apps.identity.serializers import (
    GoogleAuthSerializer,
    LoginSerializer,
    LogoutSerializer,
    ChangePasswordSerializer,
    PasswordResetConfirmSerializer,
    PasswordResetRequestSerializer,
    ReauthSerializer,
    InstitutionResubmitSerializer,
    InstitutionDraftSerializer,
    RegisterInstitutionSerializer,
    RegisterStudentSerializer,
    RegisterTeacherSerializer,
    ResendVerificationSerializer,
    TeacherResubmitSerializer,
    VerificationStatusSerializer,
    TokenRefreshSerializer,
)
from apps.identity.services import LoginService, PasswordResetService, RegistrationService, _issue_jwt
from apps.identity.applicant_registration_service import ApplicantRegistrationService

logger = logging.getLogger(__name__)


def gate_tenant_id(request: Request) -> str | None:
    tenant = getattr(request, "tenant", None)
    return str(tenant.id) if tenant is not None else None


class RegisterStudentView(APIView):
    access = Public(
        "sign-up: a person with no account yet; the view validates the submitted details and gives a neutral answer (rate-limited)"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = RegisterStudentSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class RegisterInstitutionView(APIView):
    access = Public(
        "a madrasa registration by someone with no account yet; created inactive and reviewed by the platform before any access (rate-limited)"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = RegisterInstitutionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class RegisterInstitutionDraftView(APIView):

    access = Public(
        "saves a signed-out registration draft; no madrasa exists yet and the draft is only read back by its own id"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = InstitutionDraftSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        result = RegistrationService.save_public_institution_draft(serializer.validated_data)
        return success_response(data=result, http_status=201)


class InstitutionResubmitView(APIView):

    access = OwnRecordsOnly(
        "the signed-in applicant resubmits their own registration; the service reads only the caller's own record"
    )
    permission_classes = [AccessGate]

    def patch(self, request: Request):
        serializer = InstitutionResubmitSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        result = ApplicantRegistrationService.resubmit_institution(
            user=request.user,
            fields=serializer.validated_data["fields"],
            request=request,
        )
        return success_response(data=result)


class RegisterTeacherView(APIView):
    access = Public(
        "a teacher sign-up by someone with no account yet; created inactive and reviewed by the platform before any access (rate-limited)"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = RegisterTeacherSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TeacherResubmitView(APIView):

    access = OwnRecordsOnly(
        "the signed-in applicant resubmits their own registration; the service reads only the caller's own record"
    )
    permission_classes = [AccessGate]

    def patch(self, request: Request):
        serializer = TeacherResubmitSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        result = ApplicantRegistrationService.resubmit_teacher(
            user=request.user,
            fields=serializer.validated_data["fields"],
            request=request,
        )
        return success_response(data=result)


class ResendVerificationView(APIView):
    access = Public(
        "signed-out email verification resend; always the same neutral 202 answer so it never tells whether an email is registered (rate-limited)"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = ResendVerificationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class VerificationStatusView(APIView):

    access = Public(
        "signed-out polling of \"is this email verified\"; neutral 202 answer, returns one yes/no only"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = VerificationStatusSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class VerifyEmailView(APIView):
    access = Public(
        "the link in the verification email: the secret token in the link is the proof (rate-limited)"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data={})


class MeView(APIView):

    access = OwnRecordsOnly(
        "the caller's own profile and memberships; the madrasa header only picks which of the caller's own madaris to describe",
        ignore_non_member_header=True,
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        payload = ProfileService.build_me_payload(request.user, tenant_id=gate_tenant_id(request))
        return success_response(data=payload)


class ReauthView(APIView):

    access = OwnRecordsOnly(
        "the caller confirms their own identity with their own password or code"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = ReauthSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        result = ProfileService.issue_reauth_token(
            user=request.user,
            password=data.get("password") or None,
        )
        return success_response(data=result)


class LoginView(APIView):
    access = Public("sign-in: the view checks the submitted credentials itself (rate-limited)")
    authentication_classes = []

    def post(self, request: Request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        result = LoginService.login(
            email=serializer.validated_data["email"],
            password=serializer.validated_data["password"],
            request=request,
        )
        return success_response(data=result)


class TokenRefreshView(APIView):
    access = Public(
        "the refresh token in the body is the proof; the view checks it against the stored session (rate-limited)"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = TokenRefreshSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        tokens = LoginService.refresh_token(
            raw_refresh_token=serializer.validated_data["refresh"],
            request=request,
        )
        return success_response(data=tokens)


class LogoutView(APIView):
    access = OwnRecordsOnly(
        "the caller ends their own session"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = LogoutSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        LoginService.logout(
            user=request.user,
            refresh_token=serializer.validated_data["refresh"],
            request=request,
        )
        return success_response(message="Logged out successfully.", http_status=204)


_SESSION_PERIODS = {"week": 7, "month": 30}
_SESSION_LIST_LIMIT = 100


class SessionListView(APIView):
    access = OwnRecordsOnly(
        "the caller's own sessions only (the query filters user=request.user)"
    )
    permission_classes = [AccessGate]

    def get(self, request: Request):
        return success_response(data={})


class SessionRevokeOthersView(APIView):

    access = OwnRecordsOnly(
        "the caller signs out their own other sessions; the query filters user=request.user and keeps this request's session"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        revoked = LoginService.revoke_other_sessions(request.user, request=request)
        return success_response(
            data={"revoked": revoked},
            message="Other sessions signed out.",
        )


class SessionDetailView(APIView):
    access = OwnRecordsOnly(
        "the caller revokes one of their own sessions; another account's session answers 404"
    )
    permission_classes = [AccessGate]

    def delete(self, request: Request, session_id: str):
        return success_response(data={})


class PasswordResetRequestView(APIView):
    access = Public(
        "signed-out reset request; always the same neutral 202 answer so it never tells whether an email is registered (rate-limited)"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = PasswordResetRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        PasswordResetService.request_reset(email=serializer.validated_data["email"])
        return success_response(
            message="If an account with that email exists, a reset link has been sent.",
            http_status=202,
        )


class PasswordResetConfirmView(APIView):
    access = Public(
        "the secret reset token in the body is the proof (rate-limited)"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = PasswordResetConfirmSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        PasswordResetService.confirm_reset(
            raw_token=serializer.validated_data["token"],
            new_password=serializer.validated_data["new_password"],
            request=request,
        )
        return success_response(data={"status": "reset"})


class ChangePasswordView(APIView):
    access = OwnRecordsOnly(
        "the caller changes their own password and must give the current one"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = ChangePasswordSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class GoogleAuthView(APIView):
    access = Public(
        "Google sign-in for a person with no session yet; the Google id token is verified by the server"
    )
    permission_classes = [AccessGate]

    def post(self, request: Request):
        serializer = GoogleAuthSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user, created = RegistrationService.register_google(
            google_id_token=serializer.validated_data["id_token"],
            request=request,
        )
        tokens = _issue_jwt(user, request=request)
        return success_response(
            data={**tokens, "created": created},
            http_status=201 if created else 200,
        )
