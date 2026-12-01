from rest_framework import serializers


class ContentDecisionSerializer(serializers.Serializer):
    action = serializers.ChoiceField(
        choices=("ignore", "remove", "suspend_user", "delete_account", "escalate")
    )
    reason = serializers.CharField(min_length=3, max_length=2000)
    reauth_token = serializers.CharField(required=False, allow_blank=False)


class CredentialDecisionSerializer(serializers.Serializer):
    decision = serializers.ChoiceField(choices=("approve", "reject"))
    reason = serializers.CharField(min_length=3, max_length=2000)


class UserStatusSerializer(serializers.Serializer):
    status = serializers.ChoiceField(choices=("active", "suspended", "deleted"))
    reason = serializers.CharField(min_length=3, max_length=2000)
    reauth_token = serializers.CharField(required=False, allow_blank=False)


class SubscriptionOverrideSerializer(serializers.Serializer):
    action = serializers.ChoiceField(choices=("activate", "extend", "suspend", "cancel"))
    reason = serializers.CharField(min_length=3, max_length=2000)
    new_period_end = serializers.DateTimeField(required=False)
    reauth_token = serializers.CharField(required=False, allow_blank=False)

    def validate(self, attrs):
        if attrs["action"] == "extend" and not attrs.get("new_period_end"):
            raise serializers.ValidationError({"new_period_end": "This field is required when extending."})
        return attrs


class BillingAdjustmentSerializer(serializers.Serializer):
    manual_adjustment_pkr = serializers.DecimalField(max_digits=12, decimal_places=2)
    manual_adjustment_reason = serializers.CharField(min_length=3, max_length=2000)


class ReferenceMutationSerializer(serializers.Serializer):

    def to_internal_value(self, data):
        if not isinstance(data, dict):
            raise serializers.ValidationError("A JSON object is required.")
        return dict(data)
