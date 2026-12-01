from django.utils import timezone
from rest_framework import serializers

from apps.announcements.models import PlatformAnnouncement, TenantEvent
from apps.library.models import ContentInteraction


class TenantEventSerializer(serializers.ModelSerializer):
    engagement = serializers.SerializerMethodField()
    user_interaction = serializers.SerializerMethodField()
    target_city_name = serializers.CharField(source="target_city.city", read_only=True)

    class Meta:
        model = TenantEvent
        fields = [
            "id",
            "tenant_id",
            "title",
            "description",
            "language",
            "title_ur",
            "title_en",
            "description_ur",
            "description_en",
            "event_date",
            "event_time",
            "location_type",
            "location_text",
            "event_link",
            "target_city",
            "target_city_name",
            "audience",
            "status",
            "pinned_until",
            "compliance_acknowledged_at",
            "published_at",
            "created_by_id",
            "created_at",
            "updated_at",
            "engagement",
            "user_interaction",
        ]

    def get_engagement(self, obj):
        return None

    def get_user_interaction(self, obj):
        user = self.context.get("request").user if self.context.get("request") else None
        if not user or not user.is_authenticated:
            return []
        return list(
            ContentInteraction.objects.filter(
                content_type=ContentInteraction.ContentType.TENANT_EVENT,
                content_id=obj.id,
                user=user,
                status=ContentInteraction.Status.ACTIVE,
            ).values_list("interaction_type", flat=True)
        )


class TenantEventWriteSerializer(serializers.ModelSerializer):
    title = serializers.CharField(max_length=200)
    description = serializers.CharField(required=False, allow_blank=True, max_length=5000)
    compliance_acknowledged = serializers.BooleanField(write_only=True, required=False)

    class Meta:
        model = TenantEvent
        fields = [
            "title",
            "description",
            "language",
            "title_ur",
            "title_en",
            "description_ur",
            "description_en",
            "event_date",
            "event_time",
            "location_type",
            "location_text",
            "event_link",
            "target_city",
            "audience",
            "status",
            "pinned_until",
            "compliance_acknowledged",
        ]
        extra_kwargs = {
            "description": {"required": False, "allow_blank": True},
            "status": {"required": False},
        }

    def validate_title(self, value):
        value = value.strip()
        if len(value) < 3:
            raise serializers.ValidationError("Title must contain at least 3 characters.")
        return value

    def validate(self, attrs):
        return attrs


class EventInteractionSerializer(serializers.Serializer):
    interaction_type = serializers.ChoiceField(choices=ContentInteraction.InteractionType.choices)
    reason = serializers.CharField(required=False, allow_blank=True, max_length=2000)

    def validate(self, attrs):
        if attrs["interaction_type"] == ContentInteraction.InteractionType.REPORT and not attrs.get("reason", "").strip():
            raise serializers.ValidationError({"reason": "A reason is required when reporting an event."})
        return attrs


class PlatformAnnouncementSerializer(serializers.ModelSerializer):
    target_city_name = serializers.CharField(source="target_city.city", read_only=True)

    class Meta:
        model = PlatformAnnouncement
        fields = [
            "id",
            "title",
            "body",
            "target_audience",
            "target_city",
            "target_city_name",
            "status",
            "send_at",
            "sent_at",
            "cancelled_at",
            "created_by_id",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "status", "sent_at", "cancelled_at", "created_by_id", "created_at", "updated_at"]


class PlatformAnnouncementCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model = PlatformAnnouncement
        fields = ["title", "body", "target_audience", "target_city", "send_at"]
        extra_kwargs = {"target_city": {"required": True, "allow_null": False}}

    def validate_title(self, value):
        value = value.strip()
        if len(value) < 3:
            raise serializers.ValidationError("Title must contain at least 3 characters.")
        return value

    def validate_body(self, value):
        value = value.strip()
        if len(value) < 10:
            raise serializers.ValidationError("Message body must contain at least 10 characters.")
        return value

    def validate_send_at(self, value):
        if value and value <= timezone.now():
            raise serializers.ValidationError("Scheduled delivery must be in the future.")
        return value


class PlatformAnnouncementUpdateSerializer(PlatformAnnouncementCreateSerializer):
    class Meta(PlatformAnnouncementCreateSerializer.Meta):
        extra_kwargs = {
            "title": {"required": False},
            "body": {"required": False},
            "target_audience": {"required": False},
            "send_at": {"required": False},
        }

    def validate(self, attrs):
        attrs = super().validate(attrs)
        send_at = attrs.get("send_at", self.instance.send_at if self.instance else None)
        if send_at is None:
            raise serializers.ValidationError({"send_at": "A scheduled announcement requires a delivery time."})
        return attrs
