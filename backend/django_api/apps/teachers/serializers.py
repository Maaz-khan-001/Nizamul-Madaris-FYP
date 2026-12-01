from django.conf import settings
from rest_framework import serializers

from apps.teachers.models import (
    JobApplication,
    JobApplicationNote,
    JobPosting,
    StaffAppointment,
    TeacherCredential,
    TeacherProfile,
)


class TeacherProfileSerializer(serializers.ModelSerializer):

    maslak_id = serializers.UUIDField(source="maslak.id", read_only=True, allow_null=True)
    maslak_name = serializers.CharField(source="maslak.name", read_only=True, allow_null=True)
    location_id = serializers.UUIDField(source="location.id", read_only=True, allow_null=True)
    location_label = serializers.SerializerMethodField()
    subject_ids = serializers.SerializerMethodField()
    subject_names = serializers.SerializerMethodField()
    credentials = serializers.SerializerMethodField()
    photo_url = serializers.SerializerMethodField()

    class Meta:
        model = TeacherProfile
        fields = [
            "id",
            "public_id",
            "full_name",
            "full_name_ur",
            "maslak_id",
            "maslak_name",
            "location_id",
            "location_label",
            "qualifications",
            "years_experience",
            "bio",
            "availability",
            "status",
            "subject_ids",
            "subject_names",
            "credentials",
            "photo_url",
            "next_update_allowed_at",
            "update_count",
            "approved_at",
            "created_at",
            "updated_at",
        ]
        read_only_fields = fields

    def get_photo_url(self, obj: TeacherProfile) -> str | None:
        return None

    def get_location_label(self, obj: TeacherProfile) -> str | None:
        loc = obj.location
        if not loc:
            return None
        parts = [loc.city, loc.district, loc.province]
        return ", ".join(p for p in parts if p) or None

    def get_subject_ids(self, obj: TeacherProfile) -> list:
        return [str(s.id) for s in obj.subjects.all()]

    def get_subject_names(self, obj: TeacherProfile) -> list:
        return [s.name for s in obj.subjects.all()]

    def get_credentials(self, obj: TeacherProfile) -> list:
        return [
            {
                "id": str(c.id),
                "credential_type": c.credential_type,
                "title": c.title,
                "status": c.status,
                "version_number": c.version_number,
            }
            for c in obj.credentials.all().order_by("-version_number")
        ]


class TeacherProfileUpdateSerializer(serializers.Serializer):

    photo_file = serializers.UUIDField(required=False, allow_null=True)
    photo_file_id = serializers.UUIDField(required=False, allow_null=True)
    full_name = serializers.CharField(max_length=120, required=False)
    full_name_ur = serializers.CharField(max_length=120, required=False, allow_blank=True)
    qualifications = serializers.CharField(required=False, allow_blank=True)
    years_experience = serializers.IntegerField(min_value=0, max_value=80, required=False)
    bio = serializers.CharField(max_length=2000, required=False, allow_blank=True)
    availability = serializers.BooleanField(required=False)
    location_id = serializers.UUIDField(required=False, allow_null=True)
    maslak_id = serializers.UUIDField(required=False)
    subject_ids = serializers.ListField(
        child=serializers.UUIDField(),
        required=False,
        allow_empty=True,
    )

    def validate_location_id(self, value):
        if value is None:
            return value
        from apps.references.models import RefLocation
        try:
            return RefLocation.objects.get(pk=value)
        except RefLocation.DoesNotExist:
            raise serializers.ValidationError("Location not found.")

    def validate_maslak_id(self, value):
        from apps.references.models import RefMaslak
        try:
            return RefMaslak.objects.get(pk=value)
        except RefMaslak.DoesNotExist:
            raise serializers.ValidationError("Maslak not found.")

    def validate_subject_ids(self, value):
        from apps.references.models import RefSubject
        subjects = list(RefSubject.objects.filter(id__in=value, active=True))
        if len(subjects) != len(value):
            raise serializers.ValidationError("One or more subjects not found or inactive.")
        return subjects

    def validate(self, attrs):
        if "location_id" in attrs:
            attrs["location"] = attrs.pop("location_id")
        if "maslak_id" in attrs:
            attrs["maslak"] = attrs.pop("maslak_id")
        if "subject_ids" in attrs:
            attrs["subjects"] = attrs.pop("subject_ids")
        return attrs


class TeacherCredentialCreateSerializer(serializers.Serializer):

    credential_type = serializers.ChoiceField(choices=TeacherCredential.CredentialType.choices)
    title = serializers.CharField(max_length=255, required=False, allow_blank=True, default="")
    file_id = serializers.UUIDField()

    def validate_file_id(self, value):
        from apps.files.models import FileRecord
        try:
            record = FileRecord.objects.get(pk=value)
        except FileRecord.DoesNotExist:
            raise serializers.ValidationError("File not found.")
        if record.status in {FileRecord.Status.DELETED, FileRecord.Status.REJECTED}:
            raise serializers.ValidationError("File is not usable.")
        return record


class TeacherProfileSummarySerializer(serializers.ModelSerializer):
    maslak_name = serializers.CharField(source="maslak.name", read_only=True)
    location_label = serializers.SerializerMethodField()
    subject_names = serializers.SlugRelatedField(
        source="subjects",
        many=True,
        read_only=True,
        slug_field="name",
    )
    photo_url = serializers.SerializerMethodField()

    class Meta:
        model = TeacherProfile
        fields = [
            "id",
            "public_id",
            "full_name",
            "maslak_name",
            "location_label",
            "qualifications",
            "subject_names",
            "years_experience",
            "bio",
            "status",
            "availability",
            "photo_url",
        ]
        read_only_fields = fields

    def get_photo_url(self, obj: TeacherProfile) -> str | None:
        return None

    def get_location_label(self, obj: TeacherProfile) -> str | None:
        loc = obj.location
        if not loc:
            return None
        parts = [loc.city, loc.district, loc.province]
        return ", ".join([p for p in parts if p])


class StaffAppointmentSerializer(serializers.ModelSerializer):
    client_generated_id = serializers.UUIDField(required=False, write_only=True)
    teacher_profile_summary = TeacherProfileSummarySerializer(source="teacher_profile", read_only=True)
    assigned_subject_ids = serializers.PrimaryKeyRelatedField(
        source="assigned_subjects",
        many=True,
        queryset=StaffAppointment._meta.get_field("assigned_subjects").remote_field.model.objects.filter(active=True),
        required=False,
    )
    capable_subject_ids = serializers.ListField(child=serializers.UUIDField(), required=False, write_only=True)
    assigned_programme_ids = serializers.ListField(child=serializers.UUIDField(), required=False, write_only=True)
    assigned_darja_ids = serializers.ListField(child=serializers.UUIDField(), required=False, write_only=True)
    assigned_class_ids = serializers.ListField(child=serializers.UUIDField(), required=False, write_only=True)
    photo_url = serializers.SerializerMethodField()
    maslak_name = serializers.CharField(source="maslak.name", read_only=True, allow_null=True)
    location_label = serializers.SerializerMethodField()

    def to_representation(self, instance):
        return super().to_representation(instance)

    class Meta:
        model = StaffAppointment
        fields = [
            "id",
            "client_generated_id",
            "tenant_id",
            "teacher_profile",
            "teacher_profile_summary",
            "display_name",
            "display_name_urdu",
            "photo_file",
            "photo_url",
            "contact_phone",
            "address",
            "contact_email",
            "maslak",
            "maslak_name",
            "location",
            "location_label",
            "qualifications",
            "years_experience",
            "bio",
            "capable_subject_ids",
            "credential_file_ids",
            "assigned_track",
            "assigned_subject_ids",
            "assigned_programme_ids",
            "assigned_darja_ids",
            "assigned_class_ids",
            "is_platform_linked",
            "public_visibility",
            "status",
            "start_date",
            "ended_at",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "tenant_id", "ended_at", "created_at", "updated_at", "photo_url", "maslak_name", "location_label"]

    def get_photo_url(self, obj):
        photo = obj.photo_file
        if not photo or not photo.storage_key:
            return None
        request = self.context.get("request")
        media_path = f"/{settings.MEDIA_URL.lstrip('/')}{photo.storage_key}"
        if request is not None:
            return request.build_absolute_uri(media_path)
        return media_path

    def get_location_label(self, obj):
        loc = obj.location
        if not loc:
            return None
        parts = [loc.city, loc.district, loc.province]
        return ", ".join([p for p in parts if p]) or None

    def validate_photo_file(self, photo_file):
        request = self.context.get("request")
        tenant = getattr(request, "tenant", None) if request is not None else None
        if photo_file is not None and tenant is not None and photo_file.tenant_id != tenant.id:
            raise serializers.ValidationError("Selected photo does not belong to this madrasa.")
        return photo_file

    def validate(self, attrs):
        teacher_profile = attrs.get("teacher_profile")
        is_platform_linked = attrs.get(
            "is_platform_linked",
            getattr(self.instance, "is_platform_linked", False) if self.instance else False,
        )
        if is_platform_linked and not teacher_profile and not (self.instance and self.instance.teacher_profile_id):
            raise serializers.ValidationError({"teacher_profile": "Platform-linked staff require teacher_profile."})
        if teacher_profile and not is_platform_linked:
            attrs["is_platform_linked"] = True
        return attrs


class JobPostingSerializer(serializers.ModelSerializer):
    subject_ids = serializers.PrimaryKeyRelatedField(
        source="subjects",
        many=True,
        queryset=JobPosting._meta.get_field("subjects").remote_field.model.objects.filter(active=True),
        required=False,
        write_only=True,
    )
    subject_requirements = serializers.ListField(
        child=serializers.CharField(allow_blank=True, max_length=500), required=False, write_only=True
    )
    subject_names = serializers.SerializerMethodField()

    def to_representation(self, instance):
        data = super().to_representation(instance)
        data["subject_requirements"] = instance.requirement_labels
        data["subject_ids"] = [str(s.id) for s in instance.requirement_subjects]
        return data

    def validate_subject_ids(self, subjects):
        request = self.context.get("request")
        tenant = getattr(request, "tenant", None) if request is not None else None
        if tenant is not None and any(s.tenant_id not in (None, tenant.id) for s in subjects):
            raise serializers.ValidationError("One or more subjects are not available to this madrasa.")
        return subjects
    position_label = serializers.CharField(
        source="get_position_type_display",
        read_only=True,
    )
    application_count = serializers.IntegerField(read_only=True, default=0)
    tenant_name = serializers.CharField(source="tenant.name", read_only=True, default="")
    tenant_public_name = serializers.SerializerMethodField()
    tenant_logo_url = serializers.SerializerMethodField()
    founding_year = serializers.SerializerMethodField()
    is_verified = serializers.SerializerMethodField()
    programs = serializers.SerializerMethodField()
    tenant_status = serializers.SerializerMethodField()
    maslak_name = serializers.SerializerMethodField()
    location_name = serializers.SerializerMethodField()

    class Meta:
        model = JobPosting
        fields = [
            "id", "tenant_id", "tenant_name", "tenant_public_name", "tenant_logo_url",
            "founding_year", "is_verified", "programs", "tenant_status",
            "title", "description", "position_type", "position_label",
            "subject_requirements", "track_type", "subject_ids", "subject_names",
            "maslak_preference", "maslak_name", "location", "location_name", "full_address", "additional_requirements",
            "deadline", "vacancies", "status", "application_count",
            "created_at", "updated_at",
        ]
        read_only_fields = ["id", "tenant_id", "created_at", "updated_at"]

    def validate(self, attrs):
        return attrs

    def _get_profile(self, obj):
        profile = getattr(obj.tenant, "profile", None) or getattr(obj.tenant, "madrasa_profile", None)
        if not profile:
            try:
                from apps.tenants.models import MadrasaProfile
                profile = MadrasaProfile.objects.filter(tenant=obj.tenant).first()
            except Exception:
                profile = None
        return profile

    def get_tenant_public_name(self, obj):
        profile = self._get_profile(obj)
        if profile and profile.public_name:
            return profile.public_name
        return obj.tenant.name if obj.tenant else ""

    def get_founding_year(self, obj):
        profile = self._get_profile(obj)
        return getattr(profile, "founding_year", None) if profile else None

    def get_is_verified(self, obj):
        profile = self._get_profile(obj)
        return getattr(profile, "identity_verified", False) if profile else False

    def get_programs(self, obj):
        res = ["Dars-e-Nizami"]
        if getattr(obj, "track_type", "") == "school":
            res.append("School Curriculum")
        else:
            res.append("Hifz")
        return res

    def get_tenant_status(self, obj):
        return getattr(obj.tenant, "status", "active") if obj.tenant else "active"

    def get_maslak_name(self, obj):
        if not obj.maslak_preference:
            return ""
        m = obj.maslak_preference
        return getattr(m, "name", None) or getattr(m, "name_en", None) or getattr(m, "name_ur", None) or getattr(m, "code", "")

    def get_location_name(self, obj):
        if not obj.location:
            return ""
        loc = obj.location
        if hasattr(loc, "city") and loc.city:
            return f"{loc.city}, {loc.province}"
        return getattr(loc, "district", None) or getattr(loc, "name_en", None) or str(loc)

    def get_subject_names(self, obj):
        try:
            res = []
            for s in obj.requirement_subjects:
                val = getattr(s, "name", None) or getattr(s, "name_en", None) or getattr(s, "name_ur", None) or getattr(s, "code", "")
                if val:
                    res.append(str(val))
            return res
        except Exception:
            return []

    def get_tenant_logo_url(self, obj):
        return None
class JobApplicationSerializer(serializers.ModelSerializer):
    teacher_profile_summary = TeacherProfileSummarySerializer(source="teacher_profile", read_only=True)
    job_posting_title = serializers.SerializerMethodField()
    job_posting_track_type = serializers.SerializerMethodField()

    class Meta:
        model = JobApplication
        fields = [
            "id", "tenant_id", "job_posting", "job_posting_title", "job_posting_track_type",
            "teacher_profile", "teacher_profile_summary", "status",
            "internal_notes", "teacher_message", "staff_appointment", "submitted_at", "updated_at",
        ]
        read_only_fields = ["id", "tenant_id", "teacher_profile", "staff_appointment", "submitted_at", "updated_at"]

    def get_job_posting_title(self, obj: JobApplication) -> str:
        if obj.job_posting:
            return obj.job_posting.title or f"{obj.job_posting.get_track_type_display()} Teaching Role"
        return ""

    def get_job_posting_track_type(self, obj: JobApplication) -> str:
        if obj.job_posting:
            return obj.job_posting.track_type or "madrasa"
        return "madrasa"


class JobApplicationListSerializer(JobApplicationSerializer):

    match_category = serializers.SerializerMethodField()
    match_explanation = serializers.SerializerMethodField()

    class Meta(JobApplicationSerializer.Meta):
        fields = JobApplicationSerializer.Meta.fields + ["match_category", "match_explanation"]

    def _match_data(self, obj: JobApplication) -> dict | None:
        cached = getattr(obj, "_match_data", None)
        if cached:
            return cached
        contextual = self.context.get("match_data", {}).get(str(obj.id))
        if contextual:
            return contextual
        return {
            "match_category": obj.match_category,
            "match_rank": obj.match_rank,
            "match_explanation": obj.match_explanation,
        }

    def get_match_category(self, obj: JobApplication) -> str:
        data = self._match_data(obj)
        return data["match_category"] if data else "low"

    def get_match_explanation(self, obj: JobApplication) -> dict:
        data = self._match_data(obj)
        if not data:
            return {
                "matched_subjects": [],
                "location_matched": False,
                "maslak_matched": False,
                "summary": "No strong matches found for this posting.",
            }
        return data["match_explanation"]


class TeacherCredentialSummarySerializer(serializers.ModelSerializer):

    file_id = serializers.UUIDField(source="file.id", read_only=True)
    filename = serializers.CharField(source="file.original_filename", read_only=True)
    size_bytes = serializers.IntegerField(source="file.size_bytes", read_only=True)
    uploaded_at = serializers.DateTimeField(source="file.created_at", read_only=True)

    class Meta:
        model = TeacherCredential
        fields = [
            "id",
            "credential_type",
            "title",
            "status",
            "version_number",
            "file_id",
            "filename",
            "size_bytes",
            "uploaded_at",
        ]
        read_only_fields = fields


class JobApplicationNoteSerializer(serializers.ModelSerializer):

    author_name = serializers.EmailField(source="author.email", read_only=True)

    class Meta:
        model = JobApplicationNote
        fields = [
            "id",
            "author_name",
            "author_role",
            "body",
            "sent_to_teacher_at",
            "created_at",
        ]
        read_only_fields = fields


class JobApplicationDetailSerializer(JobApplicationListSerializer):

    credentials = TeacherCredentialSummarySerializer(
        source="teacher_profile.credentials",
        many=True,
        read_only=True,
    )
    notes = JobApplicationNoteSerializer(many=True, read_only=True)

    class Meta(JobApplicationListSerializer.Meta):
        fields = JobApplicationListSerializer.Meta.fields + ["credentials", "notes"]


class TeacherApplicationMessageSerializer(serializers.ModelSerializer):

    class Meta:
        model = JobApplicationNote
        fields = ["id", "body", "sent_to_teacher_at"]
        read_only_fields = fields


class TeacherJobApplicationSerializer(JobApplicationSerializer):

    teacher_messages = serializers.SerializerMethodField()

    class Meta(JobApplicationSerializer.Meta):
        fields = JobApplicationSerializer.Meta.fields + ["teacher_messages"]

    def get_teacher_messages(
        self,
        obj: JobApplication,
    ) -> list[dict]:
        notes = getattr(obj, "sent_notes", None)
        if notes is None:
            notes = obj.notes.filter(sent_to_teacher_at__isnull=False).order_by(
                "sent_to_teacher_at"
            )
        return TeacherApplicationMessageSerializer(notes, many=True).data


class ApplicationReviewSerializer(serializers.Serializer):
    status = serializers.ChoiceField(choices=["viewed", "shortlisted", "rejected", "offered"])
    internal_notes = serializers.CharField(required=False, allow_blank=True)
    teacher_message = serializers.CharField(required=False, allow_blank=True)


class JobApplicationNoteCreateSerializer(serializers.Serializer):

    body = serializers.CharField(min_length=5, max_length=500, trim_whitespace=True)
