from __future__ import annotations

from rest_framework import serializers

from apps.examinations.models import Exam, ExamApplicableScope, ExamTimetableEntry


class ApplicableScopeInputSerializer(serializers.Serializer):

    darja_id = serializers.UUIDField(required=False, allow_null=True)
    school_class_id = serializers.UUIDField(required=False, allow_null=True)

    def validate(self, attrs: dict) -> dict:
        return attrs


class ExamCreateSerializer(serializers.Serializer):

    name = serializers.CharField(max_length=150)
    exam_type = serializers.ChoiceField(choices=Exam.Type.choices)
    track_type = serializers.ChoiceField(choices=Exam.TrackType.choices)
    session_label = serializers.CharField(max_length=20, required=False, allow_blank=True)
    applicable_scopes = ApplicableScopeInputSerializer(many=True, allow_empty=False)
    start_date = serializers.DateField(required=False, allow_null=True)
    end_date = serializers.DateField(required=False, allow_null=True)

    def validate(self, attrs: dict) -> dict:
        start_date = attrs.get("start_date")
        end_date = attrs.get("end_date")
        if start_date and end_date and start_date > end_date:
            raise serializers.ValidationError({"end_date": "End date must be on or after start date."})
        return attrs


class ExamUpdateSerializer(ExamCreateSerializer):

    name = serializers.CharField(max_length=150, required=False)
    exam_type = serializers.ChoiceField(choices=Exam.Type.choices, required=False)
    track_type = serializers.ChoiceField(choices=Exam.TrackType.choices, required=False)
    applicable_scopes = ApplicableScopeInputSerializer(many=True, allow_empty=False, required=False)


class ExamApplicableScopeSerializer(serializers.ModelSerializer):

    darja_name = serializers.CharField(source="darja.display_name", read_only=True, default=None)
    school_class_name = serializers.CharField(source="school_class.display_name", read_only=True, default=None)
    darja_id = serializers.UUIDField(read_only=True)
    school_class_id = serializers.UUIDField(read_only=True)

    class Meta:
        model = ExamApplicableScope
        fields = (
            "id",
            "darja_id",
            "darja_name",
            "school_class_id",
            "school_class_name",
        )
        read_only_fields = fields


class ExamTimetableEntrySerializer(serializers.ModelSerializer):

    subject_name = serializers.CharField(source="subject.name", read_only=True)
    darja_name = serializers.CharField(source="darja.display_name", read_only=True, default=None)
    school_class_name = serializers.CharField(source="school_class.display_name", read_only=True, default=None)
    subject_id = serializers.UUIDField(read_only=True)
    darja_id = serializers.UUIDField(read_only=True)
    school_class_id = serializers.UUIDField(read_only=True)

    class Meta:
        model = ExamTimetableEntry
        fields = (
            "id",
            "subject_id",
            "subject_name",
            "darja_id",
            "darja_name",
            "school_class_id",
            "school_class_name",
            "exam_date",
            "start_time",
            "end_time",
            "room_number",
            "created_at",
        )
        read_only_fields = fields


class ExamDetailSerializer(serializers.ModelSerializer):

    applicable_scopes = ExamApplicableScopeSerializer(many=True, read_only=True)
    timetable_entries = ExamTimetableEntrySerializer(many=True, read_only=True)
    created_by_id = serializers.UUIDField(read_only=True)
    phase = serializers.SerializerMethodField()
    accepts_results = serializers.SerializerMethodField()
    timetable_notice_pending = serializers.SerializerMethodField()
    missing_for_publish = serializers.SerializerMethodField()
    linked_result_submissions = serializers.SerializerMethodField()

    class Meta:
        model = Exam
        fields = (
            "id",
            "name",
            "exam_type",
            "track_type",
            "session_label",
            "start_date",
            "end_date",
            "status",
            "phase",
            "accepts_results",
            "cancel_reason",
            "cancelled_at",
            "completed_at",
            "timetable_published_at",
            "timetable_notice_pending",
            "missing_for_publish",
            "created_by_id",
            "created_at",
            "updated_at",
            "applicable_scopes",
            "timetable_entries",
            "linked_result_submissions",
        )
        read_only_fields = fields

    def get_phase(self, exam: Exam) -> str:
        from apps.examinations.services_scheduling import phase_of

        return phase_of(exam)

    def get_accepts_results(self, exam: Exam) -> bool:
        return exam.status in ("scheduled", "active")

    def get_timetable_notice_pending(self, exam: Exam) -> bool:
        return exam.timetable_dirty_at is not None

    def get_missing_for_publish(self, exam: Exam) -> list[str]:
        from apps.examinations.services_scheduling import missing_for_publish

        return missing_for_publish(exam) if exam.status == "draft" else []

    def get_linked_result_submissions(self, exam: Exam) -> list[dict]:
        return []


class ExamCancelSerializer(serializers.Serializer):

    reason = serializers.CharField(trim_whitespace=True, min_length=1)


class TimetableEntryInputSerializer(ApplicableScopeInputSerializer):

    subject_id = serializers.UUIDField()
    exam_date = serializers.DateField()
    start_time = serializers.TimeField(required=False, allow_null=True)
    end_time = serializers.TimeField(required=False, allow_null=True)
    room_number = serializers.CharField(max_length=50, required=False, allow_blank=True, default="")

    def validate(self, attrs: dict) -> dict:
        attrs = super().validate(attrs)
        start_time = attrs.get("start_time")
        end_time = attrs.get("end_time")
        if start_time and end_time and start_time >= end_time:
            raise serializers.ValidationError({"end_time": "End time must be after start time."})
        return attrs


class TimetableCreateSerializer(serializers.Serializer):

    entries = TimetableEntryInputSerializer(many=True, allow_empty=False)


class TimetableUpdateSerializer(TimetableEntryInputSerializer):

    pass
