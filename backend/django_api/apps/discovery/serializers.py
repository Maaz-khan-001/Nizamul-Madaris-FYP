from django.conf import settings
from rest_framework import serializers

from apps.discovery.models import UserFavourite
from apps.files.models import FileRecord
from apps.teachers.models import StaffAppointment
from apps.tenants.models import MadrasaProfile


class PublicLocationSerializer(serializers.Serializer):
    id = serializers.UUIDField()
    province = serializers.CharField()
    district = serializers.CharField()
    city = serializers.CharField(allow_null=True)
    country_code = serializers.CharField()


class PublicMaslakSerializer(serializers.Serializer):
    id = serializers.UUIDField()
    code = serializers.CharField()
    name = serializers.CharField()


class PublicCategorySerializer(serializers.Serializer):
    id = serializers.UUIDField()
    code = serializers.CharField()
    name = serializers.CharField()
    name_ur = serializers.CharField(allow_blank=True)


class PublicSyllabusItemSerializer(serializers.Serializer):
    id = serializers.UUIDField()
    track_type = serializers.CharField()
    title = serializers.CharField()
    description = serializers.CharField(allow_blank=True)
    programme_name = serializers.CharField(allow_null=True)
    programme_code = serializers.CharField(allow_null=True)
    file_id = serializers.UUIDField(source="file.id")


class PublicStaffItemSerializer(serializers.Serializer):
    id = serializers.UUIDField()
    display_name = serializers.CharField()
    display_name_urdu = serializers.CharField(allow_blank=True)
    assigned_track = serializers.CharField()
    years_experience = serializers.IntegerField()
    bio = serializers.CharField(allow_blank=True)
    photo_url = serializers.SerializerMethodField()
    subjects = serializers.SerializerMethodField()

    def get_photo_url(self, obj: StaffAppointment) -> str | None:
        photo = obj.photo_file
        if (
            photo is None
            or photo.visibility != FileRecord.Visibility.PUBLIC
            or not photo.storage_key
        ):
            return None
        media_path = f"/{settings.MEDIA_URL.lstrip('/')}{photo.storage_key}"
        request = self.context.get("request")
        return request.build_absolute_uri(media_path) if request else media_path

    def get_subjects(self, obj: StaffAppointment) -> list[dict]:
        return [
            {"id": str(s.id), "code": s.code, "name": s.name}
            for s in obj.assigned_subjects.all()
        ]


class PublicMadrasaListSerializer(serializers.ModelSerializer):

    tenant_id = serializers.UUIDField(source="tenant.id", read_only=True)
    institution_type = serializers.CharField(source="tenant.institution_type", read_only=True)
    location = serializers.SerializerMethodField()
    maslak = serializers.SerializerMethodField()
    categories = serializers.SerializerMethodField()
    logo_url = serializers.SerializerMethodField()
    is_favourited = serializers.SerializerMethodField()
    student_count = serializers.SerializerMethodField()
    programme_count = serializers.SerializerMethodField()
    programmes = serializers.SerializerMethodField()

    class Meta:
        model = MadrasaProfile
        fields = [
            "id",
            "tenant_id",
            "public_name",
            "public_name_ur",
            "institution_type",
            "founding_year",
            "location",
            "full_address",
            "maslak",
            "availability_open",
            "categories",
            "identity_verified",
            "logo_url",
            "visibility_status",
            "is_favourited",
            "description_ur",
            "student_count",
            "programme_count",
            "programmes",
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

    def get_maslak(self, obj: MadrasaProfile) -> dict | None:
        m = obj.maslak
        if not m:
            return None
        return {
            "id": str(m.id),
            "code": m.code,
            "name": m.name,
        }

    def get_categories(self, obj: MadrasaProfile) -> list[dict]:
        return [
            {
                "id": str(c.category.id),
                "code": c.category.code,
                "name": c.category.name,
                "name_ur": c.category.name_ur,
            }
            for c in obj.tenant.categories.select_related("category").all()
        ]

    def get_logo_url(self, obj: MadrasaProfile) -> str | None:
        if not obj.logo_file_id:
            return None
        request = self.context.get("request")
        try:
            if obj.logo_file and obj.logo_file.storage_key:
                media_path = f"/{settings.MEDIA_URL.lstrip('/')}{obj.logo_file.storage_key}"
                return request.build_absolute_uri(media_path) if request else media_path
        except Exception:
            return None
        return None

    def get_is_favourited(self, obj: MadrasaProfile) -> bool:
        fav_set = self.context.get("favourite_tenant_ids")
        if fav_set is not None:
            return str(obj.tenant_id) in fav_set or obj.tenant_id in fav_set

        request = self.context.get("request")
        if request and getattr(request, "user", None) and request.user.is_authenticated:
            return UserFavourite.objects.filter(user=request.user, tenant_id=obj.tenant_id).exists()
        return False

    def get_student_count(self, obj: MadrasaProfile) -> int:
        from apps.common.db_context import madrasa_context

        with madrasa_context(obj.tenant_id):
            return self._student_count(obj)

    def _student_count(self, obj: MadrasaProfile) -> int:
        return 0

    def get_programmes(self, obj: MadrasaProfile) -> list[dict]:
        return []

    def get_programme_count(self, obj: MadrasaProfile) -> int:
        return len(self.get_programmes(obj))


class PublicMadrasaDetailSerializer(PublicMadrasaListSerializer):

    darja_levels = serializers.SerializerMethodField()
    school_classes = serializers.SerializerMethodField()
    syllabus = serializers.SerializerMethodField()
    staff = serializers.SerializerMethodField()
    events = serializers.SerializerMethodField()

    class Meta:
        model = MadrasaProfile
        fields = [
            "id",
            "tenant_id",
            "public_name",
            "public_name_ur",
            "institution_type",
            "founding_year",
            "location",
            "full_address",
            "maslak",
            "availability_open",
            "head_name",
            "board_affiliation",
            "contact_phone",
            "contact_whatsapp",
            "contact_email",
            "description",
            "description_ur",
            "admission_card_details",
            "categories",
            "identity_verified",
            "identity_verified_at",
            "logo_url",
            "visibility_status",
            "is_favourited",
            "student_count",
            "programme_count",
            "programmes",
            "darja_levels",
            "school_classes",
            "syllabus",
            "staff",
            "events",
            "created_at",
            "updated_at",
        ]
        read_only_fields = fields

    def get_darja_levels(self, obj: MadrasaProfile) -> list[dict]:
        return []

    def get_school_classes(self, obj: MadrasaProfile) -> list[dict]:
        return []

    def get_syllabus(self, obj: MadrasaProfile) -> list[dict]:
        return []

    def get_staff(self, obj: MadrasaProfile) -> list[dict]:
        return []

    def get_events(self, obj: MadrasaProfile) -> list[dict]:
        return []


class UserFavouriteSerializer(serializers.ModelSerializer):

    tenant_id = serializers.UUIDField(source="tenant.id", read_only=True)
    is_active = serializers.SerializerMethodField()
    institution = serializers.SerializerMethodField()

    class Meta:
        model = UserFavourite
        fields = [
            "id",
            "tenant_id",
            "is_active",
            "institution",
            "created_at",
        ]
        read_only_fields = fields

    def get_is_active(self, obj: UserFavourite) -> bool:
        return obj.tenant.status == "active"

    def get_institution(self, obj: UserFavourite) -> dict | None:
        return None


class CreateFavouriteSerializer(serializers.Serializer):

    tenant_id = serializers.UUIDField(required=True)
