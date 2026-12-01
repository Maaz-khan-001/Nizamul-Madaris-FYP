from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers

from apps.common.enums import AccountType


_PUBLIC_REGISTER_TYPES = [AccountType.STUDENT_PUBLIC]

INSTITUTION_ESTABLISHMENT_PROOF_TYPES = {
    "proof_of_establishment",
    "government_registration_certificate",
}

INSTITUTION_DOCUMENT_TYPES = INSTITUTION_ESTABLISHMENT_PROOF_TYPES | {
    "wafaq_board_affiliation_certificate",
    "registration_application_form",
    "affidavit",
    "official_stamp_letterhead",
    "audit_report",
    "bank_account_proof",
    "annual_education_report",
    "other_supporting_document",
    "affiliation_certificate",
}

TEACHER_CREDENTIAL_TYPES = {
    "degree",
    "certificate",
    "ijazah",
    "other",
    "credential",
    "teaching_credential",
}


class RegisterStudentSerializer(serializers.Serializer):
    email = serializers.EmailField(required=False, allow_blank=True)
    password = serializers.CharField(write_only=True, min_length=8, required=False, allow_blank=True)
    full_name = serializers.CharField(max_length=120, required=False, allow_blank=True, default="")
    full_name_ur = serializers.CharField(max_length=120, required=False, allow_blank=True, default="")
    oauth_provider = serializers.ChoiceField(choices=["google"], required=False, allow_null=True)
    oauth_token = serializers.CharField(required=False, allow_blank=True)

    def validate(self, attrs: dict) -> dict:
        has_email = attrs.get("email") and attrs.get("password")
        has_oauth = attrs.get("oauth_provider") and attrs.get("oauth_token")
        if not has_email and not has_oauth:
            raise serializers.ValidationError(
                "Provide either (email + password) or (oauth_provider + oauth_token)."
            )
        if attrs.get("password"):
            validate_password(attrs["password"])
        return attrs


class InstitutionDocumentSerializer(serializers.Serializer):

    type = serializers.CharField(max_length=80)
    file_id = serializers.UUIDField()


class RegisterInstitutionSerializer(serializers.Serializer):
    institution_type = serializers.ChoiceField(choices=["madrasa_only", "hybrid"])
    name = serializers.CharField(max_length=100)
    name_ur = serializers.CharField(max_length=100, required=False, allow_blank=True, default="")
    founding_year = serializers.IntegerField(min_value=1800, max_value=2100)
    location_id = serializers.UUIDField()
    address = serializers.CharField(min_length=10, max_length=500)
    contact_email = serializers.EmailField()
    contact_phone = serializers.CharField(max_length=30)
    head_name = serializers.CharField(min_length=3, max_length=80)
    head_phone = serializers.CharField(max_length=30)
    whatsapp_number = serializers.CharField(max_length=30, required=False, allow_blank=True, default="")
    maslak_ids = serializers.ListField(child=serializers.UUIDField(), min_length=1)
    category_ids = serializers.ListField(child=serializers.UUIDField(), min_length=1)
    open_to_all_maslaks = serializers.BooleanField(default=False)
    board_affiliation = serializers.CharField(max_length=100, required=False, allow_blank=True, default="")
    documents = InstitutionDocumentSerializer(many=True)
    contact_full_name = serializers.CharField(max_length=200, required=False, allow_blank=True, default="")
    contact_password = serializers.CharField(write_only=True, min_length=8)
    draft_id = serializers.UUIDField(required=False, allow_null=True)

    def validate(self, attrs: dict) -> dict:
        return attrs


class InstitutionDraftSerializer(serializers.Serializer):

    draft_id = serializers.UUIDField(required=False, allow_null=True)
    institution_type = serializers.ChoiceField(
        choices=["madrasa_only", "hybrid"],
        required=False,
        allow_null=True,
    )
    name = serializers.CharField(max_length=100, required=False, allow_blank=True)
    name_ur = serializers.CharField(max_length=100, required=False, allow_blank=True)
    founding_year = serializers.IntegerField(
        min_value=1800,
        max_value=2100,
        required=False,
        allow_null=True,
    )
    location_id = serializers.UUIDField(required=False, allow_null=True)
    address = serializers.CharField(max_length=500, required=False, allow_blank=True)
    contact_email = serializers.EmailField(required=False, allow_blank=True)
    contact_phone = serializers.CharField(max_length=30, required=False, allow_blank=True)
    head_name = serializers.CharField(max_length=80, required=False, allow_blank=True)
    head_phone = serializers.CharField(max_length=30, required=False, allow_blank=True)
    whatsapp_number = serializers.CharField(max_length=30, required=False, allow_blank=True)
    maslak_ids = serializers.ListField(child=serializers.UUIDField(), required=False, default=list)
    category_ids = serializers.ListField(child=serializers.UUIDField(), required=False, default=list)
    open_to_all_maslaks = serializers.BooleanField(required=False)
    board_affiliation = serializers.CharField(max_length=100, required=False, allow_blank=True)
    documents = InstitutionDocumentSerializer(many=True, required=False, default=list)
    contact_full_name = serializers.CharField(max_length=200, required=False, allow_blank=True)
    contact_password = serializers.CharField(write_only=True, min_length=8, required=False, allow_blank=True)

    def validate(self, attrs: dict) -> dict:
        password = attrs.get("contact_password")
        if password:
            validate_password(password)
        return attrs


class RegisterTeacherSerializer(serializers.Serializer):

    full_name = serializers.CharField(min_length=3, max_length=80)
    full_name_ur = serializers.CharField(max_length=80, required=False, allow_blank=True, default="")
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True, min_length=8)
    location_id = serializers.UUIDField(required=False, allow_null=True)
    maslak_id = serializers.UUIDField()
    qualifications = serializers.CharField(min_length=10, max_length=1000)
    subjects = serializers.ListField(min_length=1)
    years_experience = serializers.IntegerField(min_value=0, max_value=70)
    bio = serializers.CharField(max_length=500, required=False, allow_blank=True, default="")
    credential_documents = InstitutionDocumentSerializer(many=True)

    def validate_password(self, value: str) -> str:
        validate_password(value)
        return value

    def validate(self, attrs: dict) -> dict:
        return attrs


class ResendVerificationSerializer(serializers.Serializer):
    email = serializers.EmailField()


class VerificationStatusSerializer(serializers.Serializer):
    email = serializers.EmailField()


class InstitutionResubmitSerializer(serializers.Serializer):

    fields = serializers.DictField(required=True)


class TeacherResubmitSerializer(serializers.Serializer):

    fields = serializers.DictField(required=True, allow_empty=False)


class LoginSerializer(serializers.Serializer):
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True)


class PasswordResetRequestSerializer(serializers.Serializer):
    email = serializers.EmailField()


class PasswordResetConfirmSerializer(serializers.Serializer):
    token = serializers.CharField()
    new_password = serializers.CharField(write_only=True, min_length=8)

    def validate_new_password(self, value: str) -> str:
        validate_password(value)
        return value


class ChangePasswordSerializer(serializers.Serializer):
    current_password = serializers.CharField(write_only=True, required=True)
    new_password = serializers.CharField(write_only=True, min_length=8, required=True)
    confirm_password = serializers.CharField(write_only=True, min_length=8, required=True)

    def validate(self, attrs: dict) -> dict:
        return attrs


class EmailVerifySerializer(serializers.Serializer):
    token = serializers.CharField()


class LogoutSerializer(serializers.Serializer):
    refresh = serializers.CharField(required=False, allow_blank=True)
    refresh_token = serializers.CharField(required=False, allow_blank=True)

    def validate(self, attrs: dict) -> dict:
        token = attrs.get("refresh") or attrs.get("refresh_token")
        if not token:
            raise serializers.ValidationError("refresh_token is required.")
        attrs["refresh"] = token
        return attrs


class TokenRefreshSerializer(serializers.Serializer):
    refresh = serializers.CharField(required=False, allow_blank=True)
    refresh_token = serializers.CharField(required=False, allow_blank=True)

    def validate(self, attrs: dict) -> dict:
        token = attrs.get("refresh") or attrs.get("refresh_token")
        if not token:
            raise serializers.ValidationError("refresh_token is required.")
        attrs["refresh"] = token
        return attrs


class GoogleAuthSerializer(serializers.Serializer):
    id_token = serializers.CharField()


class ReauthSerializer(serializers.Serializer):

    password = serializers.CharField(write_only=True, required=True)
