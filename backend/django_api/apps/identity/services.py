import logging
from typing import Any

from django.db import transaction

from apps.identity.models import Session, User

logger = logging.getLogger(__name__)

EMAIL_VERIFY_TTL_HOURS = 24
PASSWORD_RESET_TTL_HOURS = 1


class RegistrationService:

    @staticmethod
    def register(
        email: str,
        password: str,
        account_type: str,
        request: Any | None = None,
    ) -> User:
        return None

    @staticmethod
    def register_student(
        email: str,
        password: str,
        full_name: str = "",
        full_name_ur: str = "",
        request: Any | None = None,
    ) -> "User | None":
        return None

    @staticmethod
    def register_institution(
        institution_type: str,
        name: str,
        contact_full_name: str,
        contact_password: str,
        location_id: Any,
        address: str,
        contact_email: str = "",
        contact_phone: str = "",
        head_name: str = "",
        head_phone: str = "",
        whatsapp_number: str = "",
        founding_year: int | None = None,
        maslak_ids: list | None = None,
        category_ids: list | None = None,
        open_to_all_maslaks: bool = False,
        board_affiliation: str = "",
        documents: list | None = None,
        name_ur: str = "",
        draft_id: Any | None = None,
        request: Any | None = None,
    ) -> dict:
        return {}

    @staticmethod
    def save_public_institution_draft(data: dict[str, Any]) -> dict:
        return {}

    @staticmethod
    def register_teacher(
        full_name: str,
        email: str,
        password: str,
        location_id: Any,
        maslak_id: Any,
        qualifications: str,
        subjects: list,
        years_experience: int,
        bio: str = "",
        credential_documents: list | None = None,
        full_name_ur: str = "",
        request: Any | None = None,
    ) -> dict:
        return {}

    @staticmethod
    def register_google(
        google_id_token: str,
        request: Any | None = None,
    ) -> tuple[User, bool]:
        return ()


class EmailVerificationService:

    @staticmethod
    def allow_resend(email: str, request: Any | None = None) -> bool:
        return False

    @staticmethod
    def send_verification_email(user: User) -> None:
        return None

    @staticmethod
    @transaction.atomic
    def verify_email(raw_token: str, request: Any | None = None) -> User:
        return None


class LoginService:

    @staticmethod
    def login(
        email: str,
        password: str,
        request: Any | None = None,
    ) -> dict:
        return {}


    @staticmethod
    def logout(user: User, refresh_token: str, request: Any | None = None) -> None:
        return None

    @staticmethod
    @transaction.atomic
    def refresh_token(
        raw_refresh_token: str,
        request: Any | None = None,
    ) -> dict:
        return {}

    @staticmethod
    def revoke_all_sessions(
        user: User,
        request: Any | None = None,
        end_reason: str = Session.EndReason.PASSWORD_RESET,
    ) -> None:
        return None

    @staticmethod
    def revoke_session(user: User, session: Session, request: Any | None = None) -> None:
        return None

    @staticmethod
    def revoke_other_sessions(user: User, request: Any) -> int:
        return 0


class PasswordResetService:

    @staticmethod
    def request_reset(email: str) -> None:
        return None

    @staticmethod
    def confirm_reset(
        raw_token: str,
        new_password: str,
        request: Any | None = None,
    ) -> None:
        return None

    @staticmethod
    def change_password(
        user: User,
        current_password: str,
        new_password: str,
        request: Any | None = None,
    ) -> None:
        return None


def _issue_jwt(user: User, request: Any | None = None, signed_in_at: Any | None = None) -> dict:
    return {}
