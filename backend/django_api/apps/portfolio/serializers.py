from rest_framework import serializers

from .models import DisciplineRecord, AchievementRecord


class DisciplineRecordSerializer(serializers.ModelSerializer):

    created_by_name = serializers.SerializerMethodField()
    category_display = serializers.CharField(source="get_category_display", read_only=True)

    class Meta:
        model = DisciplineRecord
        fields = [
            "id",
            "tenant_student",
            "category",
            "category_display",
            "date",
            "description",
            "created_by",
            "created_by_name",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "created_by", "created_by_name", "created_at", "updated_at"]

    def get_created_by_name(self, obj) -> str:
        if obj.created_by:
            return getattr(obj.created_by, "email", "") or "Authorised Staff"
        return "Authorised Staff"


class DisciplineRecordCreateUpdateSerializer(serializers.ModelSerializer):

    class Meta:
        model = DisciplineRecord
        fields = ["category", "date", "description"]

    def validate_description(self, value):
        text = value.strip()
        if len(text) < 10:
            raise serializers.ValidationError("Description must be at least 10 characters long.")
        if len(text) > 2000:
            raise serializers.ValidationError("Description cannot exceed 2000 characters.")
        return text


class AchievementRecordSerializer(serializers.ModelSerializer):

    awarded_by_name = serializers.SerializerMethodField()

    class Meta:
        model = AchievementRecord
        fields = [
            "id",
            "tenant_student",
            "title",
            "date",
            "description",
            "awarded_by",
            "awarded_by_name",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "awarded_by", "awarded_by_name", "created_at", "updated_at"]

    def get_awarded_by_name(self, obj) -> str:
        if obj.awarded_by:
            return getattr(obj.awarded_by, "email", "") or "Authorised Staff"
        return "Authorised Staff"


class AchievementRecordCreateUpdateSerializer(serializers.ModelSerializer):

    class Meta:
        model = AchievementRecord
        fields = ["title", "date", "description"]

    def validate_title(self, value):
        text = value.strip()
        if not text:
            raise serializers.ValidationError("Title is required.")
        if len(text) > 150:
            raise serializers.ValidationError("Title cannot exceed 150 characters.")
        return text

    def validate_description(self, value):
        text = value.strip()
        if len(text) < 10:
            raise serializers.ValidationError("Description must be at least 10 characters long.")
        if len(text) > 2000:
            raise serializers.ValidationError("Description cannot exceed 2000 characters.")
        return text


class PortfolioPersonalInfoSerializer(serializers.Serializer):
    tenant_student_id = serializers.UUIDField()
    full_name = serializers.CharField(required=False)
    full_name_ur = serializers.CharField(required=False)
    dob = serializers.DateField(required=False)
    contact_phone = serializers.CharField(required=False)
    guardian_name = serializers.CharField(required=False)
    guardian_phone = serializers.CharField(required=False)
    home_address = serializers.CharField(required=False)
    local_student_code = serializers.CharField(required=False)
    admission_date = serializers.DateField(required=False)
    enrollment_status = serializers.CharField(required=False)
    darja_or_class = serializers.CharField(required=False)
    track_type = serializers.CharField(required=False)
    cnic_bform_status = serializers.CharField(required=False)
    cnic_masked = serializers.CharField(required=False)
    platform_account_status = serializers.CharField(required=False)
    is_identity_verified = serializers.BooleanField(required=False)
    photo_url = serializers.CharField(required=False)


class PortfolioActivityItemSerializer(serializers.Serializer):
    id = serializers.CharField()
    type = serializers.CharField()
    title = serializers.CharField()
    subtitle = serializers.CharField()
    date = serializers.CharField()
    status = serializers.CharField()


class PortfolioAcademicSummarySerializer(serializers.Serializer):
    current_darja = serializers.CharField()
    total_exams_recorded = serializers.IntegerField()
    latest_percentage = serializers.FloatField(allow_null=True)
    latest_division = serializers.CharField(allow_null=True)
    latest_exam_label = serializers.CharField(allow_null=True)


class PortfolioAttendanceSummarySerializer(serializers.Serializer):
    current_period_pct = serializers.FloatField()
    threshold_pct = serializers.FloatField()
    is_below_threshold = serializers.BooleanField()
    total_sessions = serializers.IntegerField()
    present_days = serializers.IntegerField()
    absent_days = serializers.IntegerField()
    leave_days = serializers.IntegerField()


class PortfolioFeeSummarySerializer(serializers.Serializer):
    dues_paid = serializers.DecimalField(max_digits=12, decimal_places=2)
    dues_pending = serializers.DecimalField(max_digits=12, decimal_places=2)
    dues_outstanding = serializers.DecimalField(max_digits=12, decimal_places=2)
    currency = serializers.CharField(default="PKR")


class StudentPortfolioHomeSerializer(serializers.Serializer):
    available_tracks = serializers.ListField(child=serializers.CharField())
    selected_track = serializers.CharField()
    personal_info = PortfolioPersonalInfoSerializer()
    academic_summary = PortfolioAcademicSummarySerializer()
    attendance_summary = PortfolioAttendanceSummarySerializer()
    fee_summary = PortfolioFeeSummarySerializer()
    discipline_count = serializers.IntegerField()
    achievement_count = serializers.IntegerField()
    recent_activities = PortfolioActivityItemSerializer(many=True)


class DarjaProgressionNodeSerializer(serializers.Serializer):
    level_number = serializers.IntegerField()
    darja_name = serializers.CharField()
    darja_name_ur = serializers.CharField()
    status = serializers.CharField()
    session_label = serializers.CharField(allow_null=True)
    result_summary = serializers.CharField(allow_null=True)
    percentage = serializers.FloatField(allow_null=True)
    division = serializers.CharField(allow_null=True)
    madrasa_name = serializers.CharField(allow_null=True)
    is_external_madrasa = serializers.BooleanField(default=False)


class StudentAcademicRecordItemSerializer(serializers.Serializer):
    result_id = serializers.CharField()
    darja_name = serializers.CharField()
    exam_period = serializers.CharField()
    session_label = serializers.CharField()
    madrasa_name = serializers.CharField()
    is_external_madrasa = serializers.BooleanField()
    total_marks = serializers.IntegerField()
    obtained_marks = serializers.IntegerField()
    percentage = serializers.FloatField()
    division = serializers.CharField()
    pass_status = serializers.CharField()
    is_corrected = serializers.BooleanField()
    correction_date = serializers.CharField(allow_null=True)
    correcting_madrasa = serializers.CharField(allow_null=True)
    subjects = serializers.ListField(child=serializers.DictField())


class StudentPortfolioAcademicHistorySerializer(serializers.Serializer):
    selected_track = serializers.CharField()
    darja_progression = DarjaProgressionNodeSerializer(many=True)
    records = StudentAcademicRecordItemSerializer(many=True)
    school_records = serializers.ListField(child=serializers.DictField(), default=list)


class StudentPortfolioDisciplineAchievementsSerializer(serializers.Serializer):
    discipline_records = DisciplineRecordSerializer(many=True)
    achievement_records = AchievementRecordSerializer(many=True)
