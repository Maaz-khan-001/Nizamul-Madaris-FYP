from __future__ import annotations

from rest_framework import serializers

from apps.complaints.models import SupportCase, SupportCaseFile, SupportCaseMessage
from apps.files.models import FileRecord


class SupportCaseFileSerializer(serializers.ModelSerializer):

    file_id = serializers.UUIDField(read_only=True)
    filename = serializers.CharField(source="file.original_filename", read_only=True)
    size_bytes = serializers.IntegerField(source="file.size_bytes", read_only=True)

    class Meta:
        model = SupportCaseFile
        fields = ("id", "file_id", "filename", "size_bytes", "created_at")
        read_only_fields = fields


class SupportCaseMessageSerializer(serializers.ModelSerializer):

    created_by_user_id = serializers.UUIDField(source="created_by_id", read_only=True)

    class Meta:
        model = SupportCaseMessage
        fields = ("id", "visibility", "body", "created_by_user_id", "created_at")
        read_only_fields = fields


class SupportCaseSerializer(serializers.ModelSerializer):

    created_by_user_id = serializers.UUIDField(read_only=True)
    assigned_to_id = serializers.UUIDField(read_only=True, allow_null=True)
    attachments = SupportCaseFileSerializer(many=True, read_only=True)
    messages = SupportCaseMessageSerializer(many=True, read_only=True)

    class Meta:
        model = SupportCase
        fields = (
            "id", "tenant_id", "created_by_user_id", "submitter_type", "case_type",
            "subject", "description", "priority", "status", "assigned_to_id",
            "linked_entity_type", "linked_entity_id", "reference_number", "sla_due_at",
            "created_at", "updated_at", "closed_at", "attachments", "messages",
        )
        read_only_fields = fields


class SupportCaseCreateSerializer(serializers.Serializer):

    case_type = serializers.ChoiceField(choices=SupportCase.CaseType.choices)
    subject = serializers.CharField(max_length=255)
    description = serializers.CharField()
    attachments = serializers.ListField(
        child=serializers.UUIDField(), required=False, allow_empty=True, max_length=5
    )
    linked_entity_type = serializers.CharField(max_length=100, required=False, allow_blank=True)
    linked_entity_id = serializers.UUIDField(required=False, allow_null=True)

    def validate(self, attrs: dict) -> dict:
        if bool(attrs.get("linked_entity_type")) != bool(attrs.get("linked_entity_id")):
            raise serializers.ValidationError(
                "linked_entity_type and linked_entity_id must be supplied together."
            )
        return attrs


class SupportCaseMessageCreateSerializer(serializers.Serializer):

    body = serializers.CharField()


class SupportCaseAdminMessageCreateSerializer(SupportCaseMessageCreateSerializer):

    visibility = serializers.ChoiceField(
        choices=SupportCaseMessage.Visibility.choices,
        default=SupportCaseMessage.Visibility.USER_VISIBLE,
    )
    status = serializers.ChoiceField(
        choices=SupportCase.Status.choices,
        required=False,
        allow_null=True,
    )
    notes = serializers.CharField(required=False, allow_blank=True)


class SupportCaseAssignSerializer(serializers.Serializer):

    assigned_to = serializers.UUIDField(required=False)


class SupportCaseStatusUpdateSerializer(serializers.Serializer):

    status = serializers.ChoiceField(
        choices=(
            SupportCase.Status.ASSIGNED,
            SupportCase.Status.WAITING_ON_USER,
            SupportCase.Status.WAITING_ON_INTERNAL_REVIEW,
            SupportCase.Status.RESOLVED,
            SupportCase.Status.REJECTED,
            SupportCase.Status.REOPENED,
            SupportCase.Status.ARCHIVED,
        )
    )
    notes = serializers.CharField(required=False, allow_blank=True)


def validate_attachment_records(actor, attachment_ids: list) -> list[FileRecord]:
    return []
