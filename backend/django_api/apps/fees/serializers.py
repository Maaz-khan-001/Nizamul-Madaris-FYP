from decimal import Decimal

from rest_framework import serializers

from apps.common.enums import FeeDiscountType, FeeFrequency, FeeLateFeeType, FeePaymentMethod, FeeType
from apps.fees.models import (
    FeeAssignment,
    FeeCollection,
    FeeDiscount,
    FeeDueRecord,
    FeeInstallment,
    FeeStructure,
    FeeStructureItem,
)
from apps.common.resolve import MadrasaScopedRelatedField, ReferenceRelatedField
from apps.references.models import RefDarjaLevel, RefProgramme
from apps.students.models import TenantSchoolClass, TenantSchoolSection, TenantStudent, TrackType


class FeeStructureItemSerializer(serializers.ModelSerializer):
    display_name = serializers.CharField(read_only=True)
    fee_type_display = serializers.CharField(source="get_fee_type_display", read_only=True)
    frequency_display = serializers.CharField(source="get_frequency_display", read_only=True)

    class Meta:
        model = FeeStructureItem
        fields = [
            "id",
            "fee_type",
            "fee_type_display",
            "custom_label",
            "display_name",
            "amount_pkr",
            "frequency",
            "frequency_display",
            "late_fee_type",
            "late_fee_value",
            "late_fee_grace_days",
            "created_at",
        ]
        read_only_fields = ["id", "created_at"]


class FeeStructureItemCreateSerializer(serializers.Serializer):
    fee_type = serializers.ChoiceField(choices=FeeType.choices)
    custom_label = serializers.CharField(max_length=100, required=False, allow_blank=True, allow_null=True)
    amount_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, min_value=Decimal("0.00"))
    frequency = serializers.ChoiceField(choices=FeeFrequency.choices, default=FeeFrequency.MONTHLY)
    late_fee_type = serializers.ChoiceField(choices=FeeLateFeeType.choices, default=FeeLateFeeType.NONE)
    late_fee_value = serializers.DecimalField(max_digits=12, decimal_places=2, required=False, allow_null=True, default=Decimal("0.00"))
    late_fee_grace_days = serializers.IntegerField(min_value=0, default=0)


class FeeStructureSerializer(serializers.ModelSerializer):
    items = FeeStructureItemSerializer(many=True, read_only=True)
    darja_name = serializers.CharField(source="darja.display_name", read_only=True)
    school_class_name = serializers.CharField(source="school_class.display_name", read_only=True)
    school_section_name = serializers.CharField(source="school_section.name", read_only=True)
    created_by_name = serializers.CharField(source="created_by.get_full_name", read_only=True)

    class Meta:
        model = FeeStructure
        fields = [
            "id",
            "track_type",
            "name",
            "programme",
            "darja",
            "darja_name",
            "school_class",
            "school_class_name",
            "school_section",
            "school_section_name",
            "status",
            "items",
            "created_by",
            "created_by_name",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "created_by", "created_at", "updated_at"]


class FeeStructureCreateSerializer(serializers.Serializer):
    name = serializers.CharField(max_length=150, required=False, allow_blank=True, default="")
    track_type = serializers.ChoiceField(choices=TrackType.choices, required=False, allow_null=True)
    programme_id = ReferenceRelatedField(model=RefProgramme, pk_only=True, required=False, allow_null=True)
    darja_id = ReferenceRelatedField(model=RefDarjaLevel, pk_only=True, required=False, allow_null=True)
    school_class_id = MadrasaScopedRelatedField(model=TenantSchoolClass, pk_only=True, required=False, allow_null=True)
    school_section_id = MadrasaScopedRelatedField(model=TenantSchoolSection, pk_only=True, required=False, allow_null=True)
    items = FeeStructureItemCreateSerializer(many=True, required=False, default=list)

    def validate(self, attrs):
        if not attrs.get("name"):
            items = attrs.get("items") or []
            if items:
                fee_type = items[0].get("fee_type", "fee")
                custom_label = items[0].get("custom_label", "")
                attrs["name"] = custom_label or fee_type.replace("_", " ").title()
            else:
                attrs["name"] = "Fee Structure"
        return attrs


class FeeAssignmentSerializer(serializers.ModelSerializer):
    student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    fee_item_name = serializers.CharField(source="fee_structure_item.display_name", read_only=True)
    effective_amount_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, read_only=True)

    class Meta:
        model = FeeAssignment
        fields = [
            "id",
            "tenant_student",
            "student_name",
            "fee_structure_item",
            "fee_item_name",
            "override_amount_pkr",
            "effective_amount_pkr",
            "status",
            "created_at",
        ]
        read_only_fields = ["id", "created_at"]


class FeeAssignmentCreateSerializer(serializers.Serializer):
    tenant_student_id = MadrasaScopedRelatedField(model=TenantStudent, pk_only=True)
    fee_structure_item_id = MadrasaScopedRelatedField(model=FeeStructureItem, pk_only=True)
    override_amount_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, required=False, allow_null=True)
    due_date = serializers.DateField(required=False, allow_null=True)
    period_label = serializers.CharField(max_length=20, required=False, allow_blank=True, allow_null=True)


class FeeBulkAssignmentCreateSerializer(serializers.Serializer):
    fee_structure_item_id = MadrasaScopedRelatedField(model=FeeStructureItem, pk_only=True)
    programme_id = ReferenceRelatedField(model=RefProgramme, pk_only=True, required=False, allow_null=True)
    darja_id = ReferenceRelatedField(model=RefDarjaLevel, pk_only=True, required=False, allow_null=True)
    school_class_id = MadrasaScopedRelatedField(model=TenantSchoolClass, pk_only=True, required=False, allow_null=True)
    school_section_id = MadrasaScopedRelatedField(model=TenantSchoolSection, pk_only=True, required=False, allow_null=True)
    due_date = serializers.DateField(required=False, allow_null=True)
    period_label = serializers.CharField(max_length=20, required=False, allow_blank=True, allow_null=True)

    def validate(self, attrs):
        if not any(attrs.get(field) for field in ("programme_id", "darja_id", "school_class_id")):
            raise serializers.ValidationError(
                "A programme, darja, or school class must be provided for bulk assignment."
            )
        return attrs


class FeeInstallmentSerializer(serializers.ModelSerializer):
    status_display = serializers.CharField(source="get_status_display", read_only=True)
    balance_due_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, read_only=True)

    class Meta:
        model = FeeInstallment
        fields = [
            "id",
            "sequence_no",
            "amount_pkr",
            "due_date",
            "amount_paid_pkr",
            "balance_due_pkr",
            "status",
            "status_display",
            "created_at",
        ]
        read_only_fields = ["id", "created_at"]


class FeeCollectionSerializer(serializers.ModelSerializer):
    student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    received_by_name = serializers.CharField(source="received_by.get_full_name", read_only=True)
    payment_method_display = serializers.CharField(source="get_payment_method_display", read_only=True)

    class Meta:
        model = FeeCollection
        fields = [
            "id",
            "tenant_student",
            "student_name",
            "fee_due_record",
            "fee_installment",
            "amount_received_pkr",
            "paid_on",
            "payment_method",
            "payment_method_display",
            "reference_number",
            "receipt_number",
            "receipt_serial",
            "received_by",
            "received_by_name",
            "entry_type",
            "offsets_collection",
            "void_reason",
            "status",
            "created_at",
        ]
        read_only_fields = [
            "id", "receipt_number", "receipt_serial", "entry_type", "offsets_collection", "status", "created_at",
        ]


class FeeCollectionCreateSerializer(serializers.Serializer):
    fee_due_record_id = MadrasaScopedRelatedField(model=FeeDueRecord, pk_only=True)
    fee_installment_id = MadrasaScopedRelatedField(model=FeeInstallment, pk_only=True, required=False, allow_null=True)
    amount_received_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, min_value=Decimal("0.01"))
    payment_method = serializers.ChoiceField(choices=FeePaymentMethod.choices, default=FeePaymentMethod.CASH)
    paid_on = serializers.DateField(required=False, allow_null=True)
    reference_number = serializers.CharField(max_length=100, required=False, allow_blank=True, allow_null=True)


class FeeCollectionVoidSerializer(serializers.Serializer):
    reason = serializers.CharField(min_length=3, help_text="Mandatory justification for voiding collection.")


class FeeDiscountSerializer(serializers.ModelSerializer):
    student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    applied_by_name = serializers.CharField(source="applied_by.get_full_name", read_only=True)
    discount_type_display = serializers.CharField(source="get_discount_type_display", read_only=True)

    class Meta:
        model = FeeDiscount
        fields = [
            "id",
            "tenant_student",
            "student_name",
            "fee_due_record",
            "fee_structure_item",
            "discount_type",
            "discount_type_display",
            "discount_value",
            "reason",
            "applied_by",
            "applied_by_name",
            "created_at",
        ]
        read_only_fields = ["id", "created_at"]


class FeeDiscountCreateSerializer(serializers.Serializer):
    fee_due_record_id = MadrasaScopedRelatedField(model=FeeDueRecord, pk_only=True)
    discount_type = serializers.ChoiceField(choices=FeeDiscountType.choices)
    discount_value = serializers.DecimalField(max_digits=12, decimal_places=2, required=False, allow_null=True)
    reason = serializers.CharField(min_length=3, help_text="Mandatory justification for audit log.")


class FeeDueRecordSerializer(serializers.ModelSerializer):
    student_name = serializers.CharField(source="tenant_student.full_name", read_only=True)
    student_code = serializers.CharField(source="tenant_student.local_student_code", read_only=True)
    fee_item_name = serializers.CharField(source="fee_assignment.fee_structure_item.display_name", read_only=True)
    fee_type = serializers.CharField(source="fee_assignment.fee_structure_item.fee_type", read_only=True)
    total_due_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, read_only=True)
    net_payable_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, read_only=True)
    balance_due_pkr = serializers.DecimalField(max_digits=12, decimal_places=2, read_only=True)
    status_display = serializers.CharField(source="get_status_display", read_only=True)

    class Meta:
        model = FeeDueRecord
        fields = [
            "id",
            "tenant_student",
            "student_name",
            "student_code",
            "fee_assignment",
            "fee_item_name",
            "fee_type",
            "period_label",
            "amount_due_pkr",
            "late_fee_pkr",
            "discount_pkr",
            "amount_paid_pkr",
            "total_due_pkr",
            "net_payable_pkr",
            "balance_due_pkr",
            "due_date",
            "status",
            "status_display",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "created_at", "updated_at"]


class FeeDueRecordDetailSerializer(FeeDueRecordSerializer):
    installments = FeeInstallmentSerializer(many=True, read_only=True)
    collections = FeeCollectionSerializer(many=True, read_only=True)
    discounts = FeeDiscountSerializer(many=True, read_only=True)

    class Meta(FeeDueRecordSerializer.Meta):
        fields = FeeDueRecordSerializer.Meta.fields + [
            "installments",
            "collections",
            "discounts",
        ]
