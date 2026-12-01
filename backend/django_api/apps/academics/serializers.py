from decimal import Decimal

from rest_framework import serializers

from apps.academics.models import (
    AcademicResultEntry,
    AcademicResultEntryMark,
    AcademicResultSubmission,
    MadrasaSyllabusDocument,
    ResultPdfUpload,
    TenantGradeBandItem,
    TenantGradeBandSet,
)
from apps.common.resolve import reference_rows, resolve_body_id
from apps.files.signed_urls import build_download_path
from apps.references.models import RefProgramme


class CheckedIdsMixin:

    def _request(self):
        return self.context.get("request")

    def validate_programme_id(self, value):
        if value is not None and not reference_rows(RefProgramme, self._request()).filter(pk=value).exists():
            raise serializers.ValidationError("Not found.", code="does_not_exist")
        return value


    def validate_school_section_id(self, value):
        if value is not None:
            from apps.students.models import TenantSchoolSection

            resolve_body_id(TenantSchoolSection, self._request(), value, name="school_section_id")
        return value


    def validate_tenant_grade_band_set_id(self, value):
        if value is not None:
            resolve_body_id(TenantGradeBandSet, self._request(), value, name="tenant_grade_band_set_id")
        return value


class MadrasaSyllabusDocumentSerializer(serializers.ModelSerializer):
    file_name = serializers.CharField(source="file.original_filename", read_only=True)
    file_url = serializers.SerializerMethodField()
    file_size = serializers.IntegerField(source="file.size_bytes", read_only=True)
    file_size_bytes = serializers.IntegerField(source="file.size_bytes", read_only=True)
    programme_name = serializers.CharField(source="programme.name", read_only=True, default=None)
    track = serializers.SerializerMethodField()
    darja_name = serializers.SerializerMethodField()
    school_class_name = serializers.SerializerMethodField()
    academic_year = serializers.SerializerMethodField()
    is_active = serializers.SerializerMethodField()

    class Meta:
        model = MadrasaSyllabusDocument
        fields = [
            "id",
            "tenant_id",
            "track_type",
            "track",
            "file_id",
            "file_name",
            "file_url",
            "file_size",
            "file_size_bytes",
            "title",
            "darja_name",
            "school_class_name",
            "academic_year",
            "description",
            "programme_id",
            "programme_name",
            "status",
            "is_active",
            "created_at",
            "archived_at",
        ]
        read_only_fields = fields

    def get_file_url(self, obj) -> str:
        if getattr(obj, "file_id", None):
            request = self.context.get("request")
            download_path = build_download_path(str(obj.file_id))
            return request.build_absolute_uri(download_path) if request else download_path
        return ""

    def get_track(self, obj) -> str:
        if obj.track_type == MadrasaSyllabusDocument.TrackType.SCHOOL:
            return "school_track"
        return "dars_e_nizami"

    def get_darja_name(self, obj) -> str | None:
        if obj.track_type != MadrasaSyllabusDocument.TrackType.SCHOOL:
            return obj.title
        return None

    def get_school_class_name(self, obj) -> str | None:
        if obj.track_type == MadrasaSyllabusDocument.TrackType.SCHOOL:
            return obj.title
        return None

    def get_academic_year(self, obj) -> str:
        if obj.description:
            import re
            m = re.search(r"\d{4}-\d{4}|\d{4}", obj.description)
            if m:
                return m.group(0)
        return ""

    def get_is_active(self, obj) -> bool:
        return obj.status == MadrasaSyllabusDocument.Status.ACTIVE


class MadrasaSyllabusDocumentCreateSerializer(CheckedIdsMixin, serializers.Serializer):
    track_type = serializers.CharField(required=False, default=MadrasaSyllabusDocument.TrackType.MADRASA)
    track = serializers.CharField(required=False)
    file_id = serializers.CharField(required=False, allow_null=True, allow_blank=True)
    file_name = serializers.CharField(required=False, allow_blank=True)
    file_url = serializers.CharField(required=False, allow_blank=True)
    file_size = serializers.IntegerField(required=False)
    title = serializers.CharField(max_length=255, required=False, allow_blank=True)
    darja_name = serializers.CharField(max_length=255, required=False, allow_blank=True)
    school_class_name = serializers.CharField(max_length=255, required=False, allow_blank=True)
    academic_year = serializers.CharField(max_length=50, required=False, allow_blank=True)
    file_ids = serializers.ListField(child=serializers.CharField(), required=False, allow_empty=True, max_length=10)
    description = serializers.CharField(required=False, allow_blank=True)
    programme_id = serializers.UUIDField(required=False, allow_null=True)

    def validate(self, attrs):
        return attrs


class MadrasaSyllabusDocumentUpdateSerializer(CheckedIdsMixin, serializers.Serializer):
    title = serializers.CharField(max_length=255, required=False)
    description = serializers.CharField(required=False, allow_blank=True)
    programme_id = serializers.UUIDField(required=False, allow_null=True)
    status = serializers.ChoiceField(
        choices=MadrasaSyllabusDocument.Status.choices,
        required=False,
    )


class TenantGradeBandItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = TenantGradeBandItem
        fields = ["id", "code", "label", "label_ur", "min_percentage", "max_percentage", "points", "is_passing", "sort_order"]


class TenantGradeBandSetSerializer(serializers.ModelSerializer):
    items = TenantGradeBandItemSerializer(many=True, read_only=True)

    class Meta:
        model = TenantGradeBandSet
        fields = [
            "id",
            "tenant_id",
            "owner_type",
            "version_number",
            "name",
            "status",
            "pass_threshold_pct",
            "effective_from",
            "effective_to",
            "items",
            "created_at",
        ]
        read_only_fields = fields


class TenantGradeBandSetCreateSerializer(CheckedIdsMixin, serializers.Serializer):
    owner_type = serializers.ChoiceField(choices=TenantGradeBandSet.OwnerType.choices, default=TenantGradeBandSet.OwnerType.SCHOOL_TRACK)
    name = serializers.CharField(max_length=100)
    pass_threshold_pct = serializers.DecimalField(max_digits=5, decimal_places=2, default=Decimal("40.00"))
    effective_from = serializers.DateField()
    effective_to = serializers.DateField(required=False, allow_null=True)
    items = serializers.ListField(
        child=serializers.DictField(),
        allow_empty=False,
    )

    def validate(self, attrs):
        return attrs


class AcademicResultEntryMarkSerializer(serializers.ModelSerializer):
    subject_code = serializers.CharField(source="subject.code", read_only=True)
    subject_name = serializers.CharField(source="subject.name", read_only=True)

    class Meta:
        model = AcademicResultEntryMark
        fields = [
            "id",
            "subject_id",
            "subject_code",
            "subject_name",
            "obtained_marks",
            "is_absent",
            "total_marks",
            "subject_percentage",
        ]


class AcademicResultEntrySerializer(serializers.ModelSerializer):
    marks = AcademicResultEntryMarkSerializer(many=True, read_only=True)
    tenant_student_id = serializers.UUIDField(read_only=True)
    student_identity_id = serializers.UUIDField(read_only=True, allow_null=True)
    student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    local_student_code = serializers.CharField(source="tenant_student.local_student_code", read_only=True)
    father_name = serializers.CharField(source="tenant_student.father_name", read_only=True, default="")

    class Meta:
        model = AcademicResultEntry
        fields = [
            "id",
            "tenant_student_id",
            "student_name",
            "father_name",
            "local_student_code",
            "student_identity_id",
            "total_obtained",
            "total_marks",
            "overall_percentage",
            "division_code",
            "pass_status",
            "is_corrected",
            "marks",
            "created_at",
        ]


class AcademicResultSubmissionSerializer(serializers.ModelSerializer):
    entries = AcademicResultEntrySerializer(many=True, read_only=True)
    darja_name = serializers.CharField(source="darja.display_name", read_only=True, default=None)
    school_class_name = serializers.CharField(source="school_class.display_name", read_only=True, default=None)
    school_section_name = serializers.CharField(source="school_section.name", read_only=True, default=None)
    submitted_by_name = serializers.CharField(source="submitted_by.get_full_name", read_only=True, default=None)
    exam_id = serializers.UUIDField(read_only=True)

    class Meta:
        model = AcademicResultSubmission
        fields = [
            "id",
            "tenant_id",
            "track_type",
            "programme_id",
            "darja_id",
            "darja_name",
            "school_class_id",
            "school_class_name",
            "school_section_id",
            "school_section_name",
            "exam_id",
            "exam_period",
            "grade_band_source",
            "grade_band_version",
            "tenant_grade_band_set_id",
            "session_label",
            "status",
            "submitted_by",
            "submitted_by_name",
            "submitted_at",
            "locked_at",
            "entries",
            "created_at",
        ]
        read_only_fields = fields


class StudentMarkInputSerializer(serializers.Serializer):
    subject_id = serializers.CharField(required=False, allow_null=True)
    subject_name = serializers.CharField(required=False, allow_blank=True, allow_null=True)
    subject_name_urdu = serializers.CharField(required=False, allow_blank=True, allow_null=True)
    obtained_marks = serializers.DecimalField(
        max_digits=8,
        decimal_places=2,
        min_value=Decimal("0.00"),
        required=False,
        allow_null=True,
    )
    marks_obtained = serializers.DecimalField(
        max_digits=8,
        decimal_places=2,
        min_value=Decimal("0.00"),
        required=False,
        allow_null=True,
    )
    total_marks = serializers.DecimalField(
        max_digits=8,
        decimal_places=2,
        required=False,
        allow_null=True,
    )

    is_absent = serializers.BooleanField(required=False, default=False)

    def validate(self, attrs):
        if "marks_obtained" in attrs and attrs.get("obtained_marks") is None:
            attrs["obtained_marks"] = attrs["marks_obtained"]
        if attrs.get("is_absent"):
            attrs["obtained_marks"] = None
        return attrs


class StudentResultEntryInputSerializer(serializers.Serializer):
    tenant_student_id = serializers.CharField()
    student_identity_id = serializers.CharField(required=False, allow_null=True)
    student_name = serializers.CharField(required=False, allow_blank=True)
    student_roll_number = serializers.CharField(required=False, allow_blank=True)
    remarks = serializers.CharField(required=False, allow_blank=True, allow_null=True)
    marks = serializers.ListField(
        child=StudentMarkInputSerializer(),
        allow_empty=True,
        required=False,
        default=list,
    )


def _validate_unique_result_students(entries):
    seen = set()
    duplicates = set()
    for entry in entries:
        student_id = str(entry["tenant_student_id"])
        if student_id in seen:
            duplicates.add(student_id)
        seen.add(student_id)
    if duplicates:
        raise serializers.ValidationError({
            "entries": "Each student may appear only once in a result sheet."
        })


class DarsENizamiResultSubmissionCreateSerializer(CheckedIdsMixin, serializers.Serializer):
    save_as_draft = serializers.BooleanField(required=False, default=False)
    darja_id = serializers.CharField()
    exam_id = serializers.UUIDField(required=False, allow_null=True)
    exam_period = serializers.ChoiceField(
        choices=AcademicResultSubmission.ExamPeriod.choices,
        required=False,
        allow_null=True,
    )
    session_label = serializers.CharField(max_length=50, required=False)
    academic_year = serializers.CharField(max_length=50, required=False)
    term = serializers.CharField(max_length=100, required=False, allow_blank=True)
    entries = serializers.ListField(
        child=StudentResultEntryInputSerializer(),
        allow_empty=False,
    )

    def validate(self, attrs):
        if not attrs.get("session_label") and attrs.get("academic_year"):
            attrs["session_label"] = attrs["academic_year"]
        if not attrs.get("session_label"):
            attrs["session_label"] = "2025-2026"
        if attrs.get("exam_id") and attrs.get("exam_period"):
            raise serializers.ValidationError("exam_id and legacy exam_period cannot be supplied together.")
        _validate_unique_result_students(attrs["entries"])
        return attrs


class SchoolTrackResultSubmissionCreateSerializer(CheckedIdsMixin, serializers.Serializer):
    save_as_draft = serializers.BooleanField(required=False, default=False)
    school_class_id = serializers.CharField()
    school_section_id = serializers.UUIDField(required=False, allow_null=True)
    exam_id = serializers.UUIDField(required=False, allow_null=True)
    session_label = serializers.CharField(max_length=50, required=False)
    academic_year = serializers.CharField(max_length=50, required=False)
    term = serializers.CharField(max_length=100, required=False, allow_blank=True)
    section = serializers.CharField(max_length=20, required=False, allow_blank=True)
    tenant_grade_band_set_id = serializers.UUIDField(required=False, allow_null=True)
    entries = serializers.ListField(
        child=StudentResultEntryInputSerializer(),
        allow_empty=False,
    )

    def validate(self, attrs):
        if not attrs.get("session_label") and attrs.get("academic_year"):
            attrs["session_label"] = attrs["academic_year"]
        if not attrs.get("session_label"):
            attrs["session_label"] = "2025-2026"
        _validate_unique_result_students(attrs["entries"])
        return attrs


class ResultPdfUploadSerializer(serializers.ModelSerializer):
    file_name = serializers.CharField(source="file.original_filename", read_only=True)
    file_url = serializers.SerializerMethodField()
    file_size = serializers.IntegerField(source="file.size_bytes", read_only=True)
    file_size_bytes = serializers.IntegerField(source="file.size_bytes", read_only=True)
    programme_name = serializers.CharField(source="programme.name", read_only=True, default=None)
    track = serializers.SerializerMethodField()
    academic_year = serializers.CharField(source="session_label", read_only=True)
    uploaded_by_name = serializers.CharField(source="created_by.get_full_name", read_only=True, default=None)
    title = serializers.SerializerMethodField()
    term = serializers.SerializerMethodField()
    darja_name = serializers.SerializerMethodField()

    class Meta:
        model = ResultPdfUpload
        fields = [
            "id",
            "tenant_id",
            "track_type",
            "track",
            "file_id",
            "file_name",
            "file_url",
            "file_size",
            "file_size_bytes",
            "title",
            "darja_name",
            "term",
            "programme_id",
            "programme_name",
            "session_label",
            "academic_year",
            "description",
            "uploaded_by_name",
            "created_at",
        ]
        read_only_fields = fields

    def get_file_url(self, obj) -> str:
        if getattr(obj, "file_id", None):
            request = self.context.get("request")
            download_path = build_download_path(str(obj.file_id))
            return request.build_absolute_uri(download_path) if request else download_path
        return ""

    def get_track(self, obj) -> str:
        if obj.description and "track:" in obj.description:
            try:
                return obj.description.split("track:")[1].split("::")[0].strip()
            except Exception:
                pass
        if obj.track_type == ResultPdfUpload.TrackType.SCHOOL:
            return "school_track"
        return "hifz"

    def get_title(self, obj) -> str:
        if obj.description and "::" in obj.description:
            return obj.description.split("::")[0].strip()
        pname = obj.programme.name if obj.programme else "Result"
        return obj.description or f"{pname} Gazette"

    def get_term(self, obj) -> str | None:
        if obj.description and "::" in obj.description:
            parts = obj.description.split("::")
            if len(parts) > 1:
                return parts[1].strip()
        return "Annual"

    def get_darja_name(self, obj) -> str | None:
        return obj.programme.name if obj.programme else None


class ResultPdfUploadCreateSerializer(CheckedIdsMixin, serializers.Serializer):
    track_type = serializers.CharField(required=False, default=ResultPdfUpload.TrackType.MADRASA)
    track = serializers.CharField(required=False)
    file_id = serializers.CharField(required=False, allow_null=True, allow_blank=True)
    file_name = serializers.CharField(required=False, allow_blank=True)
    file_url = serializers.CharField(required=False, allow_blank=True)
    file_size = serializers.IntegerField(required=False)
    title = serializers.CharField(max_length=255, required=False, allow_blank=True)
    programme_id = serializers.UUIDField(required=False, allow_null=True)
    session_label = serializers.CharField(max_length=20, required=False, allow_blank=True)
    academic_year = serializers.CharField(max_length=20, required=False, allow_blank=True)
    term = serializers.CharField(max_length=50, required=False, allow_blank=True)
    description = serializers.CharField(required=False, allow_blank=True)

    def validate(self, attrs):
        raw_track = attrs.get("track") or attrs.get("track_type") or "madrasa"
        if raw_track in ("school", "school_track", "hybrid"):
            attrs["track_type"] = ResultPdfUpload.TrackType.SCHOOL
        else:
            attrs["track_type"] = ResultPdfUpload.TrackType.MADRASA

        if not attrs.get("session_label") and attrs.get("academic_year"):
            attrs["session_label"] = attrs["academic_year"]
        return attrs


class ResultPdfUploadUpdateSerializer(CheckedIdsMixin, serializers.Serializer):

    title = serializers.CharField(max_length=255, required=False, allow_blank=True)
    term = serializers.CharField(max_length=50, required=False, allow_blank=True)
    description = serializers.CharField(required=False, allow_blank=True)
    programme_id = serializers.UUIDField(required=False, allow_null=True)
