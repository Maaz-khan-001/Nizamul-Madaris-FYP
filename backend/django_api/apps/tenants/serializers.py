from django.conf import settings
from rest_framework import serializers

from apps.common.enums import MadrasaProfileVisibility
from apps.tenants.models import MadrasaProfile, MadrasaProfileVersion, Tenant


class TenantSerializer(serializers.ModelSerializer):

    class Meta:
        model = Tenant
        fields = ["id", "public_id", "name", "name_ur", "institution_type", "school_fee_enabled", "status", "created_at"]
        read_only_fields = fields


class MadrasaProfileSerializer(serializers.ModelSerializer):

    public_id = serializers.CharField(source="tenant.public_id", read_only=True)
    institution_type = serializers.CharField(source="tenant.institution_type", read_only=True)
    school_fee_enabled = serializers.BooleanField(source="tenant.school_fee_enabled", read_only=True)
    tenant_status = serializers.CharField(source="tenant.status", read_only=True)
    location = serializers.SerializerMethodField()
    maslak_code = serializers.CharField(source="maslak.code", default=None, read_only=True)
    maslak_name = serializers.CharField(source="maslak.name", default=None, read_only=True)
    categories = serializers.SerializerMethodField()
    registration_documents = serializers.SerializerMethodField()
    gallery_photos = serializers.SerializerMethodField()
    logo_url = serializers.SerializerMethodField()
    logo_file_id = serializers.SerializerMethodField()

    class Meta:
        model = MadrasaProfile
        fields = [
            "id",
            "public_id",
            "tenant_id",
            "institution_type",
            "school_fee_enabled",
            "tenant_status",
            "public_name",
            "public_name_ur",
            "founding_year",
            "location",
            "full_address",
            "maslak_code",
            "maslak_name",
            "availability_open",
            "head_name",
            "head_phone",
            "board_affiliation",
            "contact_phone",
            "contact_whatsapp",
            "contact_email",
            "description",
            "description_ur",
            "admission_card_details",
            "logo_url",
            "logo_file_id",
            "visibility_status",
            "identity_verified",
            "identity_verified_at",
            "categories",
            "registration_documents",
            "gallery_photos",
            "created_at",
            "updated_at",
        ]
        read_only_fields = fields

    def get_location(self, obj: MadrasaProfile) -> dict | None:
        loc = obj.location
        if not loc:
            return None
        return {
            "id": str(loc.id),
            "province": loc.province,
            "district": loc.district,
            "city": loc.city,
            "country_code": loc.country_code,
        }

    def get_categories(self, obj: MadrasaProfile) -> list[dict]:
        return [
            {"id": str(c.category.id), "code": c.category.code, "name": c.category.name, "name_ur": c.category.name_ur}
            for c in obj.tenant.categories.select_related("category").all()
        ]

    def _serialize_files(self, obj: MadrasaProfile, owner_type: str) -> list[dict]:
        return []

    def get_registration_documents(self, obj: MadrasaProfile) -> list[dict]:
        return self._serialize_files(obj, "madrasa_profile")

    def get_gallery_photos(self, obj: MadrasaProfile) -> list[dict]:
        return self._serialize_files(obj, "madrasa_profile_gallery")

    def get_logo_url(self, obj: MadrasaProfile) -> str | None:
        if obj.logo_file_id is None:
            return None
        request = self.context.get("request")
        if request is None:
            return None
        return request.build_absolute_uri(
            f"/{settings.MEDIA_URL.lstrip('/')}{obj.logo_file.storage_key}"
        )

    def get_logo_file_id(self, obj: MadrasaProfile) -> str | None:
        return str(obj.logo_file_id) if obj.logo_file_id else None


class MadrasaProfileUpdateSerializer(serializers.Serializer):

    contact_phone = serializers.CharField(max_length=30, required=False, allow_blank=True)
    contact_whatsapp = serializers.CharField(max_length=30, required=False, allow_blank=True)
    contact_email = serializers.EmailField(required=False, allow_blank=True)
    description = serializers.CharField(required=False, allow_blank=True)
    description_ur = serializers.CharField(required=False, allow_blank=True)
    admission_card_details = serializers.CharField(required=False, allow_blank=True)
    availability_open = serializers.BooleanField(required=False)
    visibility_status = serializers.ChoiceField(
        choices=MadrasaProfileVisibility.choices,
        required=False,
    )

    public_name = serializers.CharField(max_length=255, required=False)
    public_name_ur = serializers.CharField(max_length=255, required=False, allow_blank=True)
    founding_year = serializers.IntegerField(min_value=1800, max_value=2100, required=False, allow_null=True)
    location_id = serializers.UUIDField(required=False, allow_null=True)
    full_address = serializers.CharField(required=False, allow_blank=True)
    maslak_id = serializers.UUIDField(required=False, allow_null=True)
    board_affiliation = serializers.CharField(max_length=255, required=False, allow_blank=True)
    head_name = serializers.CharField(max_length=255, required=False, allow_blank=True)
    head_phone = serializers.CharField(max_length=30, required=False, allow_blank=True)
    institution_type = serializers.ChoiceField(choices=["madrasa_only", "hybrid"], required=False)
    school_fee_enabled = serializers.BooleanField(required=False)

    category_ids = serializers.ListField(
        child=serializers.UUIDField(),
        required=False,
        allow_empty=True,
    )
    document_ids = serializers.ListField(
        child=serializers.UUIDField(),
        required=False,
        allow_empty=True,
    )
    gallery_photo_ids = serializers.ListField(
        child=serializers.UUIDField(),
        required=False,
        allow_empty=True,
    )
    logo_file_id = serializers.UUIDField(required=False, allow_null=True)


    def validate(self, attrs: dict) -> dict:
        return attrs


class MadrasaProfileVersionSerializer(serializers.ModelSerializer):

    class Meta:
        model = MadrasaProfileVersion
        fields = [
            "id", "tenant_id", "version_number", "data_json", "status",
            "submitted_by_id", "submitted_at",
            "reviewed_by_id", "reviewed_at", "review_reason_code", "review_notes",
            "created_at",
        ]
        read_only_fields = fields
