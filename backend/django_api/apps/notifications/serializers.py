from rest_framework import serializers

from apps.notifications.models import Notification


class NotificationSerializer(serializers.ModelSerializer):

    data_json = serializers.SerializerMethodField()

    class Meta:
        model = Notification
        fields = [
            "id",
            "tenant_id",
            "event_type",
            "title",
            "body",
            "data_json",
            "is_critical",
            "status",
            "read_at",
            "created_at",
            "sent_at",
        ]
        read_only_fields = fields

    def get_data_json(self, obj):
        return {key: value for key, value in obj.data_json.items() if not key.startswith("_")}


class NotificationPreferenceUpdateSerializer(serializers.Serializer):

    master_enabled = serializers.BooleanField(required=False)
    prefs_json = serializers.DictField(required=False)
