from __future__ import annotations

from django.db import transaction

from apps.announcements.models import PlatformAnnouncement, TenantEvent


class TenantEventService:

    @staticmethod
    @transaction.atomic
    def create(*, tenant, actor, validated_data: dict, request=None) -> TenantEvent:
        return None

    @staticmethod
    @transaction.atomic
    def update(*, event: TenantEvent, actor, validated_data: dict, request=None) -> TenantEvent:
        return None


    @staticmethod
    @transaction.atomic
    def interact(*, event: TenantEvent, user, interaction_type: str, reason: str = "", request=None):
        return None

    @staticmethod
    def interaction_counts(event_ids):
        return None


class PlatformAnnouncementService:

    @staticmethod
    @transaction.atomic
    def create(*, actor, validated_data: dict, request=None) -> PlatformAnnouncement:
        return None

    @staticmethod
    @transaction.atomic
    def update(*, announcement: PlatformAnnouncement, actor, validated_data: dict, request=None):
        return None

    @staticmethod
    @transaction.atomic
    def cancel(*, announcement: PlatformAnnouncement, actor, request=None) -> None:
        return None
