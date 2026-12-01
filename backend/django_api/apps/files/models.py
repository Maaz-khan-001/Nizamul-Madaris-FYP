import hashlib
import uuid

from django.conf import settings
from django.db import models


class FileRecord(models.Model):

    class Visibility(models.TextChoices):
        PRIVATE = "private", "Private"
        TENANT_ONLY = "tenant_only", "Tenant Only"
        PLATFORM_STAFF = "platform_staff", "Platform Staff"
        PUBLIC = "public", "Public"
        REGISTERED_USERS_ONLY = "registered_users_only", "Registered Users Only"

    class Status(models.TextChoices):
        UPLOADING = "uploading", "Uploading"
        AVAILABLE = "available", "Available"
        QUARANTINED = "quarantined", "Quarantined"
        REJECTED = "rejected", "Rejected"
        DELETED = "deleted", "Deleted"

    class ScanStatus(models.TextChoices):
        PENDING = "pending", "Pending"
        CLEAN = "clean", "Clean"
        INFECTED = "infected", "Infected"
        FAILED = "failed", "Failed"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="files",
    )
    owner_type = models.CharField(max_length=100)
    owner_id = models.UUIDField()
    uploaded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="uploaded_files",
    )
    storage_key = models.CharField(max_length=500, unique=True)
    original_filename = models.CharField(max_length=255)
    content_type = models.CharField(max_length=100)
    size_bytes = models.BigIntegerField()
    checksum_sha256 = models.CharField(max_length=64)
    visibility = models.CharField(
        max_length=30,
        choices=Visibility.choices,
        default=Visibility.PRIVATE,
    )
    status = models.CharField(
        max_length=20,
        choices=Status.choices,
        default=Status.AVAILABLE,
    )
    scan_status = models.CharField(
        max_length=20,
        choices=ScanStatus.choices,
        default=ScanStatus.PENDING,
    )
    scan_attempt_count = models.PositiveSmallIntegerField(default=0)
    scan_last_attempt_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "files"
        indexes = [
            models.Index(fields=["owner_type", "owner_id"]),
            models.Index(fields=["checksum_sha256"]),
        ]

    @staticmethod
    def checksum_for(content: bytes) -> str:
        return hashlib.sha256(content).hexdigest()
