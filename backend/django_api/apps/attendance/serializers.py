from rest_framework import serializers

from .models import (
    AttendanceCorrection,
    AttendanceEntry,
    AttendanceSession,
    AttendanceStatus,
    TenantAttendanceSetting,
    TrackType,
)


class AttendanceStudentItemSerializer(serializers.Serializer):
    tenant_student_id = serializers.CharField()
    status = serializers.ChoiceField(choices=AttendanceStatus.choices, default=AttendanceStatus.PRESENT)
    full_name = serializers.CharField(required=False, allow_blank=True)


class AttendanceSessionCreateSerializer(serializers.Serializer):
    track_type = serializers.ChoiceField(choices=TrackType.choices, default=TrackType.MADRASA)
    darja_id = serializers.CharField(required=False, allow_null=True)
    school_class_id = serializers.CharField(required=False, allow_null=True)
    school_section_id = serializers.CharField(required=False, allow_null=True)
    programme_id = serializers.CharField(required=False, allow_null=True)
    subject_id = serializers.CharField(required=False, allow_null=True)
    session_date = serializers.DateField()
    entries = serializers.ListField(
        child=AttendanceStudentItemSerializer(),
        allow_empty=False,
    )


class AttendanceEntrySerializer(serializers.ModelSerializer):
    tenant_student_id = serializers.CharField(source="tenant_student.id", read_only=True)
    student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    student_name_ur = serializers.CharField(source="tenant_student.full_name_ur", read_only=True)
    student_code = serializers.CharField(source="tenant_student.local_student_code", read_only=True)

    class Meta:
        model = AttendanceEntry
        fields = [
            "id",
            "tenant_student_id",
            "student_name",
            "student_name_ur",
            "student_code",
            "status",
            "marked_at",
        ]


class AttendanceCorrectionSerializer(serializers.ModelSerializer):
    tenant_student_id = serializers.CharField(source="tenant_student.id", read_only=True)
    student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    corrected_by_name = serializers.CharField(source="corrected_by.get_full_name", read_only=True)

    class Meta:
        model = AttendanceCorrection
        fields = [
            "id",
            "tenant_student_id",
            "student_name",
            "old_status",
            "new_status",
            "reason",
            "corrected_by_name",
            "corrected_at",
        ]


class AttendanceSessionListSerializer(serializers.ModelSerializer):
    darja_name = serializers.CharField(source="darja.display_name", read_only=True, default=None)
    darja_name_ur = serializers.CharField(source="darja.display_name", read_only=True, default=None)
    school_class_name = serializers.CharField(source="school_class.display_name", read_only=True, default=None)
    school_section_name = serializers.CharField(source="school_section.name", read_only=True, default=None)
    subject_name = serializers.CharField(source="subject.name", read_only=True, default=None)
    subject_name_ur = serializers.CharField(source="subject.name_ur", read_only=True, default=None)
    submitted_by_name = serializers.CharField(source="submitted_by.get_full_name", read_only=True)
    total_students = serializers.SerializerMethodField()
    present_count = serializers.SerializerMethodField()
    absent_count = serializers.SerializerMethodField()
    leave_count = serializers.SerializerMethodField()

    class Meta:
        model = AttendanceSession
        fields = [
            "id",
            "track_type",
            "darja_id",
            "darja_name",
            "darja_name_ur",
            "school_class_id",
            "school_class_name",
            "school_section_id",
            "school_section_name",
            "subject_id",
            "subject_name",
            "subject_name_ur",
            "session_date",
            "status",
            "submitted_by_name",
            "submitted_at",
            "locked_at",
            "total_students",
            "present_count",
            "absent_count",
            "leave_count",
        ]

    def get_total_students(self, obj) -> int:
        return obj.entries.count()

    def get_present_count(self, obj) -> int:
        return obj.entries.filter(status=AttendanceStatus.PRESENT).count()

    def get_absent_count(self, obj) -> int:
        return obj.entries.filter(status=AttendanceStatus.ABSENT).count()

    def get_leave_count(self, obj) -> int:
        return obj.entries.filter(status=AttendanceStatus.LEAVE).count()


class AttendanceSessionDetailSerializer(AttendanceSessionListSerializer):
    entries = AttendanceEntrySerializer(many=True, read_only=True)
    corrections = AttendanceCorrectionSerializer(many=True, read_only=True)

    class Meta(AttendanceSessionListSerializer.Meta):
        fields = AttendanceSessionListSerializer.Meta.fields + ["entries", "corrections"]


class AttendanceEntryCorrectionItemSerializer(serializers.Serializer):
    tenant_student_id = serializers.CharField()
    new_status = serializers.ChoiceField(choices=AttendanceStatus.choices)
    reason = serializers.CharField(required=False, allow_blank=True, default="")


class AttendanceCorrectionRequestSerializer(serializers.Serializer):
    entries = serializers.ListField(
        child=AttendanceEntryCorrectionItemSerializer(),
        allow_empty=False,
    )


class TenantAttendanceSettingSerializer(serializers.ModelSerializer):
    class Meta:
        model = TenantAttendanceSetting
        fields = ["low_attendance_threshold_pct", "updated_at"]
        read_only_fields = ["updated_at"]
