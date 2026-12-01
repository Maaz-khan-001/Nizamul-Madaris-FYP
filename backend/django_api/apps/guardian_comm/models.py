import uuid

from django.conf import settings
from django.db import models
from django.utils import timezone

from apps.common.enums import (
    GuardianChannel,
    GuardianCommStatus,
    GuardianConsentStatus,
    GuardianMessageType,
    GuardianRelationship,
)
from apps.common.models import BaseModel


_FEE_MESSAGE_TYPES = frozenset({"fee_reminder", "fee_overdue"})


class GuardianContact(BaseModel):

    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="guardian_contacts",
        db_index=True,
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="guardian_contacts",
        db_index=True,
    )

    name = models.CharField(max_length=255)
    relationship = models.CharField(
        max_length=20,
        choices=GuardianRelationship.choices,
        null=True,
        blank=True,
    )

    phone = models.CharField(max_length=30, null=True, blank=True)
    phone_normalised = models.CharField(max_length=20, blank=True, default="", db_default="")
    whatsapp_number = models.CharField(max_length=30, null=True, blank=True)
    email = models.EmailField(max_length=255, null=True, blank=True)

    is_primary = models.BooleanField(default=False)

    receives_summary = models.BooleanField(
        default=True,
        help_text="Receives monthly summary messages.",
    )
    receives_attendance = models.BooleanField(
        default=True,
        help_text="Receives absence alert messages.",
    )
    receives_fee = models.BooleanField(
        default=True,
        help_text="Receives fee reminder / overdue messages.",
    )
    receives_results = models.BooleanField(
        default=True,
        help_text="Receives result notification messages.",
    )

    consent_status = models.CharField(
        max_length=20,
        choices=GuardianConsentStatus.choices,
        default=GuardianConsentStatus.OPTED_IN,
        db_index=True,
    )
    consent_updated_at = models.DateTimeField(null=True, blank=True)

    deleted_at = models.DateTimeField(null=True, blank=True, db_index=True)

    class Meta:
        db_table = "guardian_contacts"
        ordering = ["-is_primary", "name"]
        indexes = [
            models.Index(
                fields=["tenant", "tenant_student"],
                name="idx_gcontact_tenant_student",
                condition=models.Q(deleted_at__isnull=True),
            ),
            models.Index(fields=["tenant", "phone_normalised"], name="idx_gcontact_tenant_phone"),
        ]

    def __str__(self) -> str:
        return f"{self.name} ({self.get_relationship_display() or 'Guardian'}) — {self.tenant_student}"

    @property
    def is_opted_in(self) -> bool:
        return self.consent_status == GuardianConsentStatus.OPTED_IN

    @property
    def consent_state(self) -> str:
        if self.consent_status == GuardianConsentStatus.OPTED_OUT:
            return "opted_out"
        if not self.phone:
            return "opted_in"
        for record in self.consent_records.all():
            if record.withdrawn_at is None:
                return "opted_in" if record.choice == "opted_in" else "opted_out"
        return "not_recorded"

    def can_receive(self, message_type: str, is_critical: bool = False) -> bool:
        return False


class GuardianConsentRecord(models.Model):

    class Choice(models.TextChoices):
        OPTED_IN = "opted_in", "Opted in"
        OPTED_OUT = "opted_out", "Opted out"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="guardian_consent_records")
    guardian_contact = models.ForeignKey(GuardianContact, on_delete=models.PROTECT, related_name="consent_records")
    phone_normalised = models.CharField(max_length=20)
    choice = models.CharField(max_length=10, choices=Choice.choices)
    recorded_by = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    recorded_at = models.DateTimeField(default=timezone.now)
    withdrawn_at = models.DateTimeField(null=True, blank=True)
    note = models.CharField(max_length=255, blank=True, default="")

    class Meta:
        db_table = "guardian_consent_records"
        ordering = ["recorded_at"]
        indexes = [models.Index(fields=["tenant", "phone_normalised"], name="idx_gconsent_tenant_phone")]

    def delete(self, *args, **kwargs):
        raise RuntimeError("A consent record is never deleted.")


class GuardianCommunicationLog(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)

    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="guardian_comm_logs",
        db_index=True,
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="guardian_comm_logs",
        db_index=True,
    )
    guardian_contact = models.ForeignKey(
        GuardianContact,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="comm_logs",
    )

    message_type = models.CharField(
        max_length=30,
        choices=GuardianMessageType.choices,
        db_index=True,
    )
    channel = models.CharField(
        max_length=10,
        choices=GuardianChannel.choices,
    )

    recipient_value = models.CharField(max_length=255)

    content_summary = models.TextField(null=True, blank=True)
    is_critical = models.BooleanField(default=False, db_index=True)

    status = models.CharField(
        max_length=10,
        choices=GuardianCommStatus.choices,
        default=GuardianCommStatus.QUEUED,
        db_index=True,
    )

    provider_reference = models.CharField(max_length=255, null=True, blank=True)
    provider_response = models.TextField(null=True, blank=True)

    trigger_key = models.CharField(max_length=255, null=True, blank=True, db_index=True)

    language = models.CharField(
        max_length=5,
        choices=[("ur", "Urdu"), ("en", "English")],
        default="ur",
    )

    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    sent_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "guardian_communication_log"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["tenant", "created_at"]),
            models.Index(fields=["tenant_student", "created_at"]),
            models.Index(fields=["status", "created_at"]),
        ]

    def __str__(self) -> str:
        return (
            f"{self.get_message_type_display()} [{self.get_channel_display()}] "
            f"→ {self.recipient_value} [{self.status}]"
        )


class TenantGuardianSettings(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.OneToOneField(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="guardian_settings",
    )

    monthly_summary_enabled = models.BooleanField(default=True)

    channels = models.JSONField(
        default=list,
        help_text="List of channels to use: 'sms', 'email', or both.",
    )

    summary_language = models.CharField(
        max_length=5,
        choices=[("ur", "Urdu"), ("en", "English")],
        default="ur",
    )

    absence_alert_threshold = models.PositiveSmallIntegerField(
        default=3,
        help_text="Number of consecutive absent days before an alert is sent.",
    )

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    updated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="+",
    )

    class Meta:
        db_table = "tenant_guardian_settings"
        verbose_name = "Tenant Guardian Settings"
        verbose_name_plural = "Tenant Guardian Settings"

    def __str__(self) -> str:
        return f"Guardian settings for {self.tenant}"

    @classmethod
    def get_or_create_defaults(cls, tenant) -> "TenantGuardianSettings":
        settings_obj, _ = cls.objects.get_or_create(
            tenant=tenant,
            defaults={"channels": ["sms"]},
        )
        return settings_obj
