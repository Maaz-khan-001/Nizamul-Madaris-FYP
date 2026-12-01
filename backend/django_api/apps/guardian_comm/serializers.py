from rest_framework import serializers

from apps.common.enums import GuardianChannel
from apps.guardian_comm.models import (
    GuardianCommunicationLog,
    GuardianContact,
    TenantGuardianSettings,
)


class GuardianContactSerializer(serializers.ModelSerializer):

    tenant_student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    tenant_student_father_name = serializers.CharField(source="tenant_student.father_name", read_only=True)
    consent_recorded = serializers.SerializerMethodField()
    consent_history = serializers.SerializerMethodField()
    consent_state = serializers.CharField(read_only=True)
    same_phone_students = serializers.SerializerMethodField()

    def get_consent_recorded(self, obj) -> bool:
        return any(r.withdrawn_at is None for r in obj.consent_records.all())

    def get_consent_history(self, obj) -> list:
        return [
            {"choice": r.choice, "phone": r.phone_normalised, "recorded_at": r.recorded_at.isoformat(),
             "withdrawn_at": r.withdrawn_at.isoformat() if r.withdrawn_at else None}
            for r in obj.consent_records.all()
        ]

    def get_same_phone_students(self, obj) -> list:
        from apps.guardian_comm.services import contacts_sharing_phone

        return [
            {"id": str(s.id), "public_id": s.public_id, "full_name": s.full_name}
            for s in contacts_sharing_phone(obj.tenant, obj)
        ]

    class Meta:
        model = GuardianContact
        fields = [
            "id",
            "tenant_id",
            "tenant_student_id",
            "tenant_student_name",
            "tenant_student_father_name",
            "name",
            "relationship",
            "phone",
            "phone_normalised",
            "consent_recorded",
            "consent_state",
            "consent_history",
            "same_phone_students",
            "whatsapp_number",
            "email",
            "is_primary",
            "receives_summary",
            "receives_attendance",
            "receives_fee",
            "receives_results",
            "consent_status",
            "consent_updated_at",
            "created_at",
            "updated_at",
        ]
        read_only_fields = fields


class GuardianContactCreateSerializer(serializers.ModelSerializer):

    class Meta:
        model = GuardianContact
        fields = [
            "name",
            "relationship",
            "phone",
            "whatsapp_number",
            "email",
            "is_primary",
            "receives_summary",
            "receives_attendance",
            "receives_fee",
            "receives_results",
            "consent_status",
        ]

    def validate(self, attrs):
        phone = attrs.get("phone")
        whatsapp_number = attrs.get("whatsapp_number")
        email = attrs.get("email")
        if not any([phone, whatsapp_number, email]):
            raise serializers.ValidationError(
                "At least one of phone, whatsapp_number, or email must be provided."
            )
        return attrs


class GuardianContactUpdateSerializer(serializers.ModelSerializer):

    class Meta:
        model = GuardianContact
        fields = [
            "name",
            "relationship",
            "phone",
            "whatsapp_number",
            "email",
            "is_primary",
            "receives_summary",
            "receives_attendance",
            "receives_fee",
            "receives_results",
            "consent_status",
        ]
        extra_kwargs = {
            "name": {"required": False},
        }

    def validate(self, attrs):
        if self.instance:
            phone = attrs.get("phone", self.instance.phone)
            whatsapp = attrs.get("whatsapp_number", self.instance.whatsapp_number)
            email = attrs.get("email", self.instance.email)
            if not any([phone, whatsapp, email]):
                raise serializers.ValidationError(
                    "At least one of phone, whatsapp_number, or email must remain populated."
                )
        return attrs


class GuardianCommunicationLogSerializer(serializers.ModelSerializer):

    tenant_student_name = serializers.CharField(source="tenant_student.full_name", read_only=True, default=None)
    tenant_student_father_name = serializers.CharField(source="tenant_student.father_name", read_only=True, default=None)
    guardian_contact_name = serializers.CharField(source="guardian_contact.name", read_only=True, default=None)

    class Meta:
        model = GuardianCommunicationLog
        fields = [
            "id",
            "tenant_id",
            "tenant_student_id",
            "tenant_student_name",
            "tenant_student_father_name",
            "guardian_contact_id",
            "guardian_contact_name",
            "message_type",
            "channel",
            "recipient_value",
            "content_summary",
            "is_critical",
            "status",
            "provider_reference",
            "provider_response",
            "language",
            "created_at",
            "sent_at",
        ]
        read_only_fields = fields


class TenantGuardianSettingsSerializer(serializers.ModelSerializer):

    sms_provider_name = serializers.SerializerMethodField()
    sms_provider_connected = serializers.SerializerMethodField()

    class Meta:
        model = TenantGuardianSettings
        fields = [
            "id",
            "tenant_id",
            "monthly_summary_enabled",
            "channels",
            "summary_language",
            "absence_alert_threshold",
            "sms_provider_name",
            "sms_provider_connected",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "tenant_id", "created_at", "updated_at"]

    def get_sms_provider_name(self, obj):
        from apps.guardian_comm.sms_providers import sms_provider_status

        return sms_provider_status()["name"]

    def get_sms_provider_connected(self, obj):
        from apps.guardian_comm.sms_providers import sms_provider_status

        return sms_provider_status()["connected"]

    def validate_channels(self, value):
        if not isinstance(value, list):
            raise serializers.ValidationError("channels must be a list.")
        valid_channels = {c.value for c in GuardianChannel}
        for item in value:
            if item not in valid_channels:
                raise serializers.ValidationError(
                    f"Invalid channel '{item}'. Allowed: {sorted(list(valid_channels))}"
                )
        return value

    def validate_absence_alert_threshold(self, value):
        if value < 1:
            raise serializers.ValidationError("absence_alert_threshold must be at least 1.")
        return value


class ManualGuardianSmsSerializer(serializers.Serializer):
    message_type = serializers.ChoiceField(
        choices=[
            "monthly_summary",
            "absence_alert",
            "fee_due_reminder",
            "result_notification",
            "critical_alert",
            "other",
        ]
    )
    content = serializers.CharField(max_length=1600, trim_whitespace=True)
