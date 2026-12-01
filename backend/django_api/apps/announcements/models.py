import uuid

from django.conf import settings
from django.db import models


class TenantEvent(models.Model):

    class Language(models.TextChoices):
        UR = "ur", "Urdu"
        EN = "en", "English"
        BILINGUAL = "bilingual", "Bilingual"

    class LocationType(models.TextChoices):
        PHYSICAL = "physical", "Physical"
        ONLINE = "online", "Online"
        NOT_APPLICABLE = "not_applicable", "Not Applicable"

    class Audience(models.TextChoices):
        OPEN_TO_ALL = "open_to_all", "Open to All"
        ENROLLED_STUDENTS_ONLY = "enrolled_students_only", "Enrolled Students Only"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        PUBLISHED = "published", "Published"
        ARCHIVED = "archived", "Archived"
        REMOVED = "removed", "Removed"
        DELETED = "deleted", "Deleted"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="events",
    )
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True, default="")
    language = models.CharField(max_length=20, choices=Language.choices, default=Language.UR)
    title_ur = models.CharField(max_length=255, null=True, blank=True)
    title_en = models.CharField(max_length=255, null=True, blank=True)
    description_ur = models.TextField(null=True, blank=True)
    description_en = models.TextField(null=True, blank=True)
    event_date = models.DateField(null=True, blank=True)
    event_time = models.TimeField(null=True, blank=True)
    location_type = models.CharField(
        max_length=20,
        choices=LocationType.choices,
        default=LocationType.NOT_APPLICABLE,
    )
    location_text = models.CharField(max_length=500, null=True, blank=True)
    event_link = models.URLField(max_length=500, null=True, blank=True)
    target_city = models.ForeignKey(
        "references.RefLocation",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="targeted_tenant_events",
        help_text="City whose users should receive this event notification.",
    )
    audience = models.CharField(
        max_length=30,
        choices=Audience.choices,
        default=Audience.OPEN_TO_ALL,
    )
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.DRAFT)
    pinned_until = models.DateTimeField(null=True, blank=True)
    compliance_acknowledged_at = models.DateTimeField(null=True, blank=True)
    published_at = models.DateTimeField(null=True, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="created_tenant_events",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "tenant_events"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["tenant", "status"]),
            models.Index(fields=["status", "published_at"]),
        ]

    def __str__(self) -> str:
        return f"{self.title} [{self.status}]"


class PlatformAnnouncement(models.Model):

    class TargetAudience(models.TextChoices):
        MADRASAS = "madrasas", "Madrasas"
        HYBRID = "hybrid", "Hybrid Institutions"
        TEACHERS = "teachers", "Teachers"
        STUDENTS = "students", "Students / Public"
        ALL = "all", "All Users"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        SCHEDULED = "scheduled", "Scheduled"
        SENT = "sent", "Sent"
        CANCELLED = "cancelled", "Cancelled"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    title = models.CharField(max_length=200)
    body = models.TextField()
    target_audience = models.CharField(max_length=20, choices=TargetAudience.choices)
    target_city = models.ForeignKey(
        "references.RefLocation",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="targeted_platform_announcements",
    )
    status = models.CharField(max_length=20, choices=Status.choices, db_index=True)
    send_at = models.DateTimeField(null=True, blank=True, db_index=True)
    sent_at = models.DateTimeField(null=True, blank=True)
    cancelled_at = models.DateTimeField(null=True, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="platform_announcements",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "platform_announcements"
        ordering = ["-created_at"]
        indexes = [models.Index(fields=["status", "send_at"])]

    def __str__(self) -> str:
        return f"{self.title} [{self.status}]"
