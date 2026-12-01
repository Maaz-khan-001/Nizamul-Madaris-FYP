import logging
import uuid

from django.conf import settings
from django.db import models

logger = logging.getLogger(__name__)


class BaseModel(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    updated_at = models.DateTimeField(auto_now=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="+",
        db_column="created_by_id",
    )
    updated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="+",
        db_column="updated_by_id",
    )

    class Meta:
        abstract = True
        ordering = ["-created_at"]


class TenantOwnedModel(BaseModel):

    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="+",
        db_index=True,
    )

    class Meta:
        abstract = True


class ImmutableModel(BaseModel):

    class Meta:
        abstract = True

    def save(self, *args, **kwargs) -> None:
        from apps.common.exceptions import ImmutableUpdateError

        if self.pk and self.__class__.objects.filter(pk=self.pk).exists():
            raise ImmutableUpdateError(
                f"{self.__class__.__name__} records are immutable and cannot be updated."
            )
        super().save(*args, **kwargs)

    def delete(self, *args, **kwargs) -> None:
        from apps.common.exceptions import ImmutableDeleteError

        raise ImmutableDeleteError(
            f"{self.__class__.__name__} records are immutable and cannot be deleted."
        )


class VersionedModel(models.Model):

    version = models.PositiveIntegerField(default=1, db_default=1)

    class Meta:
        abstract = True

    def save(self, *args, **kwargs) -> None:
        return super().save(*args, **kwargs)


class DomainEvent(models.Model):

    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        PROCESSING = "processing", "Processing"
        PROCESSED = "processed", "Processed"
        FAILED = "failed", "Failed"
        QUARANTINED = "quarantined", "Quarantined"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    event_type = models.CharField(max_length=100, db_index=True)
    schema_version = models.PositiveSmallIntegerField(default=1, db_default=1)
    aggregate_type = models.CharField(max_length=100)
    aggregate_id = models.UUIDField()
    tenant_id = models.UUIDField(null=True, blank=True)
    actor_id = models.UUIDField(null=True, blank=True)
    payload = models.JSONField(default=dict)
    status = models.CharField(
        max_length=15,
        choices=Status.choices,
        default=Status.PENDING,
        db_index=True,
    )
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    processed_at = models.DateTimeField(null=True, blank=True)
    processing_started_at = models.DateTimeField(null=True, blank=True, db_index=True)
    error_message = models.TextField(null=True, blank=True)
    retry_count = models.SmallIntegerField(default=0)

    class Meta:
        db_table = "domain_events"
        indexes = [
            models.Index(fields=["status", "created_at"]),
            models.Index(fields=["event_type", "aggregate_id"]),
        ]

    def __str__(self) -> str:
        return f"{self.event_type} [{self.status}] @ {self.aggregate_id}"


class EventConsumption(models.Model):

    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        DONE = "done", "Done"
        FAILED = "failed", "Failed"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    event = models.ForeignKey(DomainEvent, on_delete=models.CASCADE, related_name="consumptions")
    consumer = models.CharField(max_length=100)
    tenant_id = models.UUIDField(null=True, blank=True)
    status = models.CharField(
        max_length=15, choices=Status.choices, default=Status.PENDING, db_default=Status.PENDING
    )
    attempts = models.PositiveSmallIntegerField(default=0, db_default=0)
    last_error = models.TextField(blank=True, default="", db_default="")
    created_at = models.DateTimeField(auto_now_add=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "event_consumptions"
        indexes = [models.Index(fields=["status", "created_at"], name="event_cons_status_idx")]

    def __str__(self) -> str:
        return f"{self.consumer} [{self.status}] for {self.event_id}"
