import uuid
from decimal import Decimal
from rest_framework import serializers

from apps.common.enums import FinancePaymentMethod
from apps.finance.models import (
    FinanceBudget,
    FinanceCategory,
    FinanceDonor,
    FinanceExpenseRecord,
    FinanceIncomeRecord,
)
from apps.common.resolve import MadrasaScopedRelatedField, resolve_body_id
from apps.files.models import FileRecord


def _uuid_like(raw) -> bool:
    try:
        uuid.UUID(str(raw).strip())
    except (ValueError, AttributeError, TypeError):
        return False
    return True


def check_donor(request, raw, name: str = "donor_id"):
    if raw in (None, "") or not _uuid_like(raw):
        return raw
    return resolve_body_id(FinanceDonor, request, raw, name=name).pk


def member_user(request, raw, name: str):
    return None


class FinanceCategorySerializer(serializers.ModelSerializer):
    is_custom = serializers.SerializerMethodField()

    class Meta:
        model = FinanceCategory
        fields = [
            "id",
            "tenant",
            "kind",
            "code",
            "name",
            "track_type",
            "active",
            "is_custom",
            "created_at",
        ]
        read_only_fields = ["id", "tenant", "created_at", "is_custom"]

    def get_is_custom(self, obj: FinanceCategory) -> bool:
        return obj.tenant_id is not None


class FinanceDonorSerializer(serializers.ModelSerializer):
    total_donated = serializers.DecimalField(
        max_digits=12,
        decimal_places=2,
        read_only=True,
    )
    donation_count = serializers.IntegerField(read_only=True)

    class Meta:
        model = FinanceDonor
        fields = [
            "id",
            "tenant",
            "name",
            "contact_phone",
            "address",
            "default_donation_type",
            "is_recurring",
            "notes",
            "total_donated",
            "donation_count",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "tenant", "created_at", "updated_at", "total_donated", "donation_count"]

    def to_internal_value(self, data):
        normalized = dict(data) if isinstance(data, dict) else {}
        if "phone" in normalized and "contact_phone" not in normalized:
            normalized["contact_phone"] = normalized["phone"]
        if "donation_type" in normalized and "default_donation_type" not in normalized:
            normalized["default_donation_type"] = normalized["donation_type"]
        if "default_donation_type" in normalized and isinstance(normalized["default_donation_type"], str):
            normalized["default_donation_type"] = normalized["default_donation_type"].lower().strip()
        if "purpose" in normalized and "notes" not in normalized:
            normalized["notes"] = normalized["purpose"]
        return super().to_internal_value(normalized)


class FinanceIncomeRecordSerializer(serializers.ModelSerializer):
    fee_collection_id = serializers.UUIDField(read_only=True)
    category = FinanceCategorySerializer(read_only=True)
    donor = FinanceDonorSerializer(read_only=True)
    recorded_by_name = serializers.CharField(source="recorded_by.get_full_name", read_only=True)
    received_by_name = serializers.CharField(source="received_by.get_full_name", read_only=True)

    class Meta:
        model = FinanceIncomeRecord
        fields = [
            "id",
            "tenant",
            "track_type",
            "category",
            "donor",
            "fee_collection_id",
            "amount_pkr",
            "received_on",
            "received_date_known",
            "recorded_on",
            "received_by",
            "received_by_name",
            "recorded_by",
            "recorded_by_name",
            "payment_method",
            "reference_number",
            "description",
            "file",
            "entry_type",
            "offsets_record",
            "void_reason",
            "status",
            "created_at",
        ]
        read_only_fields = [
            "id",
            "tenant",
            "entry_type",
            "offsets_record",
            "void_reason",
            "status",
            "recorded_on",
            "recorded_by",
            "created_at",
        ]


class FinanceIncomeCreateSerializer(serializers.Serializer):
    track_type = serializers.ChoiceField(
        choices=FinanceIncomeRecord.TrackType.choices, required=False, allow_null=True, default=None,
    )
    category_id = serializers.CharField(required=False, allow_null=True, allow_blank=True, default=None)
    donor_id = serializers.CharField(required=False, allow_null=True, allow_blank=True, default=None)
    amount_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, required=True, min_value=Decimal("0.01"))
    received_on = serializers.DateField(required=False, allow_null=True, default=None)
    received_by_id = serializers.CharField(required=False, allow_null=True, allow_blank=True, default=None)
    payment_method = serializers.ChoiceField(
        choices=FinancePaymentMethod.choices,
        default=FinancePaymentMethod.UNKNOWN,
    )
    reference_number = serializers.CharField(max_length=100, required=False, allow_blank=True, default="")
    description = serializers.CharField(required=False, allow_blank=True, default="")
    file_id = MadrasaScopedRelatedField(model=FileRecord, pk_only=True, required=False, allow_null=True, default=None)

    def validate(self, attrs):
        request = self.context.get("request")
        if attrs.get("donor_id") not in (None, ""):
            attrs["donor_id"] = resolve_body_id(FinanceDonor, request, attrs["donor_id"], name="donor_id").pk
        else:
            attrs["donor_id"] = None
        if attrs.get("received_by_id") not in (None, ""):
            attrs["received_by_id"] = member_user(request, attrs["received_by_id"], "received_by_id")
        return attrs

    def to_internal_value(self, data):
        return super().to_internal_value(data)


class FinanceExpenseRecordSerializer(serializers.ModelSerializer):
    category = FinanceCategorySerializer(read_only=True)
    recorded_by_name = serializers.CharField(source="recorded_by.get_full_name", read_only=True)
    approved_by_name = serializers.CharField(source="approved_by.get_full_name", read_only=True)

    class Meta:
        model = FinanceExpenseRecord
        fields = [
            "id",
            "tenant",
            "track_type",
            "category",
            "amount_pkr",
            "spent_on",
            "spent_date_known",
            "recorded_on",
            "approved_by",
            "approved_by_name",
            "recorded_by",
            "recorded_by_name",
            "payment_method",
            "reference_number",
            "description",
            "file",
            "entry_type",
            "offsets_record",
            "void_reason",
            "status",
            "created_at",
        ]
        read_only_fields = [
            "id",
            "tenant",
            "entry_type",
            "offsets_record",
            "void_reason",
            "status",
            "recorded_on",
            "recorded_by",
            "created_at",
        ]


class FinanceExpenseCreateSerializer(serializers.Serializer):
    track_type = serializers.ChoiceField(
        choices=FinanceExpenseRecord.TrackType.choices, required=False, allow_null=True, default=None,
    )
    category_id = serializers.CharField(required=False, allow_null=True, allow_blank=True, default=None)
    amount_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, required=True, min_value=Decimal("0.01"))
    spent_on = serializers.DateField(required=False, allow_null=True, default=None)
    approved_by_id = serializers.CharField(required=False, allow_null=True, allow_blank=True, default=None)
    payment_method = serializers.ChoiceField(
        choices=FinancePaymentMethod.choices,
        default=FinancePaymentMethod.UNKNOWN,
    )
    reference_number = serializers.CharField(max_length=100, required=False, allow_blank=True, default="")
    description = serializers.CharField(required=False, allow_blank=True, default="")
    file_id = MadrasaScopedRelatedField(model=FileRecord, pk_only=True, required=False, allow_null=True, default=None)

    def validate(self, attrs):
        request = self.context.get("request")
        if attrs.get("approved_by_id") not in (None, ""):
            attrs["approved_by_id"] = member_user(request, attrs["approved_by_id"], "approved_by_id")
        return attrs

    def to_internal_value(self, data):
        return super().to_internal_value(data)


class FinanceBudgetSerializer(serializers.ModelSerializer):
    category = FinanceCategorySerializer(read_only=True)
    category_id = serializers.CharField(write_only=True, required=False, allow_null=True, default=None)

    class Meta:
        model = FinanceBudget
        fields = [
            "id",
            "tenant",
            "category",
            "category_id",
            "period_type",
            "period_label",
            "budget_amount_pkr",
            "alert_threshold_pct",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "tenant", "created_at", "updated_at"]

    def to_internal_value(self, data):
        normalized = dict(data) if isinstance(data, dict) else {}
        if "budget_amount" in normalized and "budget_amount_pkr" not in normalized:
            normalized["budget_amount_pkr"] = normalized["budget_amount"]
        if "alert_threshold_percent" in normalized and "alert_threshold_pct" not in normalized:
            normalized["alert_threshold_pct"] = normalized["alert_threshold_percent"]
        if "period_type" in normalized and isinstance(normalized["period_type"], str):
            normalized["period_type"] = normalized["period_type"].lower()
        if "category" in normalized and "category_id" not in normalized:
            normalized["category_id"] = normalized["category"]
        return super().to_internal_value(normalized)


class RecordVoidSerializer(serializers.Serializer):
    reason = serializers.CharField(required=True, min_length=3, max_length=500)
