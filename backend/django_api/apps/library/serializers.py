from rest_framework import serializers
from apps.library.models import (
    LibraryDocument,
    LibraryDocumentFile,
    LibraryDocumentStats,
    ContentInteraction,
)


class LibraryDocumentStatsSerializer(serializers.ModelSerializer):
    class Meta:
        model = LibraryDocumentStats
        fields = [
            "download_count",
            "view_count",
            "upvote_count",
            "downvote_count",
            "report_count",
            "save_count",
            "updated_at",
        ]


class LibraryDocumentFileSerializer(serializers.ModelSerializer):
    file_id = serializers.UUIDField(source="file_record.id", read_only=True)
    original_filename = serializers.CharField(
        source="file_record.original_filename",
        read_only=True,
    )
    size_bytes = serializers.IntegerField(
        source="file_record.size_bytes",
        read_only=True,
    )
    content_type = serializers.CharField(
        source="file_record.content_type",
        read_only=True,
    )

    class Meta:
        model = LibraryDocumentFile
        fields = [
            "id",
            "file_id",
            "original_filename",
            "size_bytes",
            "content_type",
            "created_at",
        ]


class LibraryDocumentListSerializer(serializers.ModelSerializer):
    uploader_name = serializers.SerializerMethodField()
    stats = LibraryDocumentStatsSerializer(read_only=True)
    files = LibraryDocumentFileSerializer(many=True, read_only=True)
    user_interaction = serializers.SerializerMethodField()

    class Meta:
        model = LibraryDocument
        fields = [
            "id",
            "tenant_id",
            "uploader_user_id",
            "uploader_name",
            "title",
            "title_ur",
            "title_en",
            "author_source",
            "category",
            "subject",
            "description",
            "description_ur",
            "description_en",
            "language",
            "status",
            "published_at",
            "created_at",
            "updated_at",
            "stats",
            "files",
            "user_interaction",
        ]

    def get_uploader_name(self, obj):
        if obj.uploader_user:
            return obj.uploader_user.email or "Unknown"
        return "Unknown"

    def get_user_interaction(self, obj):
        return None


class LibraryDocumentCreateSerializer(serializers.Serializer):
    title = serializers.CharField(max_length=255, required=True)
    title_ur = serializers.CharField(max_length=255, required=False, allow_blank=True)
    title_en = serializers.CharField(max_length=255, required=False, allow_blank=True)
    author_source = serializers.CharField(
        max_length=255, required=False, allow_blank=True
    )
    category = serializers.ChoiceField(
        choices=LibraryDocument.Category.choices,
        default=LibraryDocument.Category.PDF_BOOK,
    )
    subject = serializers.CharField(max_length=100, required=False, allow_blank=True)
    description = serializers.CharField(required=False, allow_blank=True)
    description_ur = serializers.CharField(required=False, allow_blank=True)
    description_en = serializers.CharField(required=False, allow_blank=True)
    language = serializers.ChoiceField(
        choices=LibraryDocument.Language.choices,
        default=LibraryDocument.Language.UR,
    )
    compliance_acknowledged = serializers.BooleanField(required=True)
    file_id = serializers.UUIDField(required=False)
    file = serializers.FileField(required=False)

    def validate_compliance_acknowledged(self, value):
        if not value:
            raise serializers.ValidationError(
                "You must acknowledge that the uploaded content is legal, ethical, and compliant with platform rules."
            )
        return value

    def validate(self, attrs):
        if not attrs.get("file_id") and not attrs.get("file"):
            raise serializers.ValidationError(
                "Either a file upload or an existing file_id must be provided."
            )
        return attrs


class LibraryDocumentUpdateSerializer(serializers.ModelSerializer):
    class Meta:
        model = LibraryDocument
        fields = [
            "title",
            "title_ur",
            "title_en",
            "author_source",
            "category",
            "subject",
            "description",
            "description_ur",
            "description_en",
            "language",
            "status",
        ]


class ContentInteractionSerializer(serializers.Serializer):
    interaction_type = serializers.ChoiceField(
        choices=ContentInteraction.InteractionType.choices,
        required=True,
    )
    reason = serializers.CharField(required=False, allow_blank=True)

    def validate(self, attrs):
        itype = attrs.get("interaction_type")
        reason = attrs.get("reason")
        if itype == ContentInteraction.InteractionType.REPORT and not reason:
            raise serializers.ValidationError(
                {"reason": "A specific reason is required when reporting content."}
            )
        return attrs
