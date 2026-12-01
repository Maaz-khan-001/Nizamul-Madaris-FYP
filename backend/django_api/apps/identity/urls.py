from django.urls import path

from apps.identity.views import (
    ChangePasswordView,
    GoogleAuthView,
    InstitutionResubmitView,
    LoginView,
    LogoutView,
    MeView,
    PasswordResetConfirmView,
    PasswordResetRequestView,
    ReauthView,
    RegisterInstitutionView,
    RegisterInstitutionDraftView,
    RegisterStudentView,
    RegisterTeacherView,
    ResendVerificationView,
    TeacherResubmitView,
    VerificationStatusView,
    SessionDetailView,
    SessionListView,
    SessionRevokeOthersView,
    TokenRefreshView,
    VerifyEmailView,
)

urlpatterns = [
    path("register/student/", RegisterStudentView.as_view(), name="auth-register-student"),
    path("register/institution/", RegisterInstitutionView.as_view(), name="auth-register-institution"),
    path(
        "register/institution/draft/",
        RegisterInstitutionDraftView.as_view(),
        name="auth-register-institution-draft",
    ),
    path(
        "register/institution/resubmit/",
        InstitutionResubmitView.as_view(),
        name="auth-register-institution-resubmit",
    ),
    path("register/teacher/", RegisterTeacherView.as_view(), name="auth-register-teacher"),
    path(
        "register/teacher/resubmit/",
        TeacherResubmitView.as_view(),
        name="auth-register-teacher-resubmit",
    ),
    path("register/resend-verification/", ResendVerificationView.as_view(), name="auth-resend-verification"),
    path(
        "register/verification-status/",
        VerificationStatusView.as_view(),
        name="auth-verification-status",
    ),

    path("verify-email/", VerifyEmailView.as_view(), name="auth-verify-email"),

    path("me/", MeView.as_view(), name="auth-me"),
    path("reauth/", ReauthView.as_view(), name="auth-reauth"),

    path("login/", LoginView.as_view(), name="auth-login"),
    path("logout/", LogoutView.as_view(), name="auth-logout"),

    path("token/refresh/", TokenRefreshView.as_view(), name="auth-token-refresh"),

    path("sessions/", SessionListView.as_view(), name="auth-sessions-list"),
    path(
        "sessions/revoke-others/",
        SessionRevokeOthersView.as_view(),
        name="auth-sessions-revoke-others",
    ),
    path("sessions/<str:session_id>/", SessionDetailView.as_view(), name="auth-sessions-detail"),

    path("change-password/", ChangePasswordView.as_view(), name="auth-change-password"),
    path("password-reset/request/", PasswordResetRequestView.as_view(), name="auth-password-reset-request"),
    path("password-reset/confirm/", PasswordResetConfirmView.as_view(), name="auth-password-reset-confirm"),

    path("google/", GoogleAuthView.as_view(), name="auth-google"),
]
