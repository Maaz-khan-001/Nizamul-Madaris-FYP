import logging
from typing import TYPE_CHECKING

from django.db import transaction

from apps.tenants.models import MadrasaProfile, Tenant

if TYPE_CHECKING:
    from apps.identity.models import User

logger = logging.getLogger(__name__)


class TenantProfileService:

    PROFILE_FILE_OWNER_TYPES = {
        "madrasa_profile",
        "madrasa_profile_pending",
        "madrasa_profile_logo",
        "madrasa_profile_gallery",
    }

    @staticmethod
    def get_profile(tenant: Tenant) -> MadrasaProfile | None:
        try:
            return MadrasaProfile.objects.select_related(
                "location", "maslak", "tenant", "logo_file"
            ).get(tenant=tenant)
        except MadrasaProfile.DoesNotExist:
            return None


    @classmethod
    @transaction.atomic
    def update_profile(
        cls,
        tenant: Tenant,
        actor: "User",
        validated_data: dict,
        request=None,
    ) -> dict:
        return {}

    @classmethod
    @transaction.atomic
    def apply_approved_version(cls, tenant: Tenant, profile: MadrasaProfile, data: dict) -> None:
        return None
