from __future__ import annotations

import uuid

from django.conf import settings
from django.db import models

from apps.common.tenant_links import ParentTenantManager, ParentTenantMixin


class SupportCase(models.Model):

    class SubmitterType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        TEACHER = "teacher", "Teacher"
        STUDENT = "student", "Student"

    class CaseType(models.TextChoices):
        COMPLAINT = "complaint", "Complaint"
        BILLING_SUPPORT = "billing_support", "Billing Support"
        TECHNICAL_SUPPORT = "technical_support", "Technical Support"
        CONTENT_REPORT = "content_report", "Content Report"
        ACADEMIC_DISPUTE = "academic_dispute", "Academic Dispute"
        ACCOUNT_ISSUE = "account_issue", "Account Issue"
        FEATURE_REQUEST = "feature_request", "Feature Request"
        GENERAL_FEEDBACK = "general_feedback", "General Feedback"
        PRIVACY_REQUEST = "privacy_request", "Privacy Request"

    class Priority(models.TextChoices):
        LOW = "low", "Low"
        NORMAL = "normal", "Normal"
        HIGH = "high", "High"
        URGENT = "urgent", "Urgent"

    class Status(models.TextChoices):
        OPEN = "open", "Open"
        ASSIGNED = "assigned", "Assigned"
        WAITING_ON_USER = "waiting_on_user", "Waiting on User"
        WAITING_ON_INTERNAL_REVIEW = (
            "waiting_on_internal_review",
            "Waiting on Internal Review",
        )
        RESOLVED = "resolved", "Resolved"
        REJECTED = "rejected", "Rejected"
        REOPENED = "reopened", "Reopened"
        ARCHIVED = "archived", "Archived"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="support_cases",
    )
    created_by_user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="submitted_support_cases",
    )
    submitter_type = models.CharField(
        max_length=20,
        choices=SubmitterType.choices,
        db_index=True,
    )
    case_type = models.CharField(max_length=40, choices=CaseType.choices, db_index=True)
    subject = models.CharField(max_length=255)
    description = models.TextField()
    priority = models.CharField(
        max_length=10,
        choices=Priority.choices,
        default=Priority.NORMAL,
    )
    status = models.CharField(
        max_length=35,
        choices=Status.choices,
        default=Status.OPEN,
        db_index=True,
    )
    assigned_to = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="assigned_support_cases",
    )
    linked_entity_type = models.CharField(max_length=100, null=True, blank=True)
    linked_entity_id = models.UUIDField(null=True, blank=True)
    reference_number = models.CharField(max_length=50, unique=True, editable=False)
    sla_due_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    closed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "support_cases"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["status", "sla_due_at"]),
            models.Index(fields=["assigned_to", "status"]),
            models.Index(fields=["created_by_user"]),
            models.Index(
                fields=["tenant"],
                condition=models.Q(tenant__isnull=False),
                name="support_case_tenant_idx",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.reference_number} — {self.subject}"

    def save(self, *args, **kwargs):
        from apps.common.id_generator import PREFIX_SUPPORT_CASE, save_with_public_id_retry

        return save_with_public_id_retry(
            self,
            PREFIX_SUPPORT_CASE,
            "reference_number",
            super().save,
            *args,
            **kwargs,
        )


class SupportCaseMessage(ParentTenantMixin, models.Model):

    class Visibility(models.TextChoices):
        INTERNAL = "internal", "Internal"
        USER_VISIBLE = "user_visible", "User Visible"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    TENANT_PARENT = "support_case"

    tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+",
    )
    support_case = models.ForeignKey(
        SupportCase,
        on_delete=models.CASCADE,
        related_name="messages",
    )
    visibility = models.CharField(
        max_length=20,
        choices=Visibility.choices,
        default=Visibility.USER_VISIBLE,
    )
    body = models.TextField()
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="support_case_messages",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    objects = ParentTenantManager()

    class Meta:
        db_table = "support_case_messages"
        ordering = ["created_at"]
        indexes = [models.Index(fields=["support_case", "created_at"])]

    def __str__(self) -> str:
        return f"{self.visibility} message on {self.support_case_id}"


class SupportCaseFile(ParentTenantMixin, models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    TENANT_PARENT = "support_case"

    tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+",
    )
    support_case = models.ForeignKey(
        SupportCase,
        on_delete=models.CASCADE,
        related_name="attachments",
    )
    file = models.ForeignKey(
        "files.FileRecord",
        on_delete=models.PROTECT,
        related_name="support_case_links",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    objects = ParentTenantManager()

    class Meta:
        db_table = "support_case_files"

    def __str__(self) -> str:
        return f"{self.support_case_id} / {self.file_id}"
