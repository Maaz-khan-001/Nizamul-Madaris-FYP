from django.conf import settings
from rest_framework import serializers
from apps.common.resolve import MadrasaScopedRelatedField, ReferenceRelatedField
from apps.files.models import FileRecord
from apps.references.models import RefDarjaLevel, RefProgramme

from apps.students.models import TenantSchoolClass, TenantSchoolSection, TenantStudent, TenantStudentEnrollment


class TenantStudentEnrollmentSerializer(serializers.ModelSerializer):
    programme = ReferenceRelatedField(model=RefProgramme, required=False, allow_null=True)
    darja = ReferenceRelatedField(model=RefDarjaLevel, required=False, allow_null=True)
    school_class = MadrasaScopedRelatedField(model=TenantSchoolClass, required=False, allow_null=True)
    school_section = MadrasaScopedRelatedField(model=TenantSchoolSection, required=False, allow_null=True)
    programme_name = serializers.CharField(source="programme.name", read_only=True, default=None)
    darja_name = serializers.CharField(source="darja.display_name", read_only=True, default=None)
    school_class_name = serializers.CharField(source="school_class.display_name", read_only=True, default=None)
    school_section_name = serializers.CharField(source="school_section.name", read_only=True, default=None)

    class Meta:
        model = TenantStudentEnrollment
        fields = [
            "id", "tenant_student_id", "track_type", "enrollment_kind", "programme", "programme_name",
            "darja", "darja_name", "school_class", "school_class_name", "school_section",
            "school_section_name", "enrollment_status",
            "admission_date", "withdrawal_reason", "created_at", "updated_at",
        ]
        read_only_fields = ["id", "tenant_student_id", "created_at", "updated_at"]

    def validate(self, attrs):
        return attrs


class TenantStudentSerializer(serializers.ModelSerializer):
    enrollments = TenantStudentEnrollmentSerializer(many=True, read_only=True)
    has_identity = serializers.SerializerMethodField()
    photo_url = serializers.SerializerMethodField()
    details_missing = serializers.SerializerMethodField()

    class Meta:
        model = TenantStudent
        fields = [
            "id", "public_id", "tenant_id", "full_name", "full_name_ur", "father_name", "gender", "is_boarder", "boarder_note",
            "details_missing", "photo_file", "photo_url", "dob", "has_identity", "home_address", "contact_phone",
            "guardian_name", "guardian_phone", "local_student_code", "admission_date", "enrollment_status",
            "linked_user_id", "enrollments", "version", "created_at", "updated_at",
        ]
        read_only_fields = ["id", "public_id", "tenant_id", "photo_url", "has_identity", "linked_user_id", "version", "created_at", "updated_at"]

    def to_representation(self, instance):
        from apps.students.field_sets import visible_student_fields

        data = super().to_representation(instance)
        visible = visible_student_fields(self.context.get("request"))
        return {key: value for key, value in data.items() if key in visible}

    def get_has_identity(self, obj):
        return bool(obj.cnic_lookup_hash)

    def get_details_missing(self, obj):
        from apps.students.services import details_missing_for

        return details_missing_for(obj)

    def get_photo_url(self, obj):
        if not obj.photo_file or not obj.photo_file.storage_key:
            return None
        request = self.context.get("request")
        path = f"/{settings.MEDIA_URL.lstrip('/')}{obj.photo_file.storage_key}"
        return request.build_absolute_uri(path) if request else path


class TenantStudentCreateSerializer(serializers.Serializer):
    client_generated_id = serializers.UUIDField(required=False, write_only=True)
    full_name = serializers.CharField(max_length=255)
    full_name_ur = serializers.CharField(max_length=255, required=False, allow_blank=True)
    father_name = serializers.CharField(max_length=255)
    gender = serializers.ChoiceField(choices=TenantStudent.Gender.choices, required=False, allow_null=True)
    is_boarder = serializers.BooleanField(required=False)
    boarder_note = serializers.CharField(required=False, allow_blank=True, max_length=255)
    confirm_duplicate = serializers.BooleanField(required=False, write_only=True)
    photo_file = MadrasaScopedRelatedField(model=FileRecord, required=False, allow_null=True)
    cnic_or_bform = serializers.CharField(required=False, allow_blank=True, write_only=True)
    dob = serializers.DateField(required=False, allow_null=True)
    home_address = serializers.CharField(required=False, allow_blank=True)
    contact_phone = serializers.CharField(required=False, allow_blank=True, max_length=30)
    guardian_name = serializers.CharField(required=False, allow_blank=True, max_length=255)
    guardian_phone = serializers.CharField(required=False, allow_blank=True, max_length=30)
    local_student_code = serializers.CharField(required=False, allow_blank=True, max_length=50)
    admission_date = serializers.DateField(required=False, allow_null=True)
    enrollments = TenantStudentEnrollmentSerializer(many=True)

    def validate(self, attrs):
        if not attrs.get("enrollments"):
            raise serializers.ValidationError({"enrollments": "At least one enrollment is required."})
        return attrs


class TenantStudentUpdateSerializer(serializers.Serializer):
    full_name = serializers.CharField(max_length=255, required=False)
    full_name_ur = serializers.CharField(max_length=255, required=False, allow_blank=True)
    photo_file = MadrasaScopedRelatedField(model=FileRecord, required=False, allow_null=True)
    cnic_or_bform = serializers.CharField(required=False, allow_blank=True, write_only=True)
    dob = serializers.DateField(required=False, allow_null=True)
    home_address = serializers.CharField(required=False, allow_blank=True)
    contact_phone = serializers.CharField(required=False, allow_blank=True, max_length=30)
    guardian_name = serializers.CharField(required=False, allow_blank=True, max_length=255)
    guardian_phone = serializers.CharField(required=False, allow_blank=True, max_length=30)
    local_student_code = serializers.CharField(required=False, allow_blank=True, max_length=50)
    admission_date = serializers.DateField(required=False, allow_null=True)
    father_name = serializers.CharField(max_length=255, required=False)
    gender = serializers.ChoiceField(choices=TenantStudent.Gender.choices, required=False, allow_null=True)
    is_boarder = serializers.BooleanField(required=False)
    boarder_note = serializers.CharField(required=False, allow_blank=True, max_length=255)
    confirm_duplicate = serializers.BooleanField(required=False, write_only=True)
    reason = serializers.CharField(required=False, allow_blank=True)

    IDENTITY_FIELDS = {"full_name", "cnic_or_bform", "dob"}

    def validate(self, attrs):
        if self.IDENTITY_FIELDS & attrs.keys() and not attrs.get("reason"):
            raise serializers.ValidationError({"reason": "Reason is required for identity field changes."})
        return attrs


class StudentIdentityLinkSerializer(serializers.Serializer):

    cnic_or_bform_full = serializers.CharField(max_length=32, trim_whitespace=True)
    dob = serializers.DateField()

    def validate_cnic_or_bform_full(self, value):
        normalized = "".join(ch for ch in value if ch.isalnum())
        if not normalized.isdigit() or len(normalized) != 13:
            raise serializers.ValidationError("Use a 13-digit CNIC or B-Form number.")
        return value

    def validate(self, attrs):
        attrs["cnic_or_bform"] = attrs.pop("cnic_or_bform_full")
        return attrs


class TenantSchoolClassSerializer(serializers.ModelSerializer):
    sections = serializers.SerializerMethodField()

    class Meta:
        model = TenantSchoolClass
        fields = [
            "id", "tenant_id", "code", "display_name", "sort_order", "status",
            "sections", "created_at", "updated_at",
        ]
        read_only_fields = ["id", "tenant_id", "created_at", "updated_at"]

    def get_sections(self, obj):
        sections = obj.sections.filter(status=TenantSchoolSection.Status.ACTIVE).order_by("name")
        return TenantSchoolSectionSerializer(sections, many=True).data


class TenantSchoolSectionSerializer(serializers.ModelSerializer):
    school_class = MadrasaScopedRelatedField(model=TenantSchoolClass)

    class Meta:
        model = TenantSchoolSection
        fields = ["id", "tenant_id", "school_class", "name", "status", "created_at"]
        read_only_fields = ["id", "tenant_id", "created_at"]
