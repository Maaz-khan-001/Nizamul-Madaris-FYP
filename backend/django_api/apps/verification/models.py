import uuid

from django.conf import settings
from django.db import models


class ReviewCase(models.Model):

    class CaseType(models.TextChoices):
        REGISTRATION = "registration", "Registration"
        PROFILE_CHANGE = "profile_change", "Profile Change"
        CREDENTIAL_VERIFICATION = "credential_verification", "Credential Verification"
        CONTENT_REPORT = "content_report", "Content Report"
        EVENT_REPORT = "event_report", "Event Report"
        COMPLAINT = "complaint", "Complaint"
        FEEDBACK = "feedback", "Feedback"
        BILLING_EXCEPTION = "billing_exception", "Billing Exception"

    class CaseStatus(models.TextChoices):
        OPEN = "open", "Open"
        ASSIGNED = "assigned", "Assigned"
        UNDER_REVIEW = "under_review", "Under Review"
        CHANGES_REQUESTED = "changes_requested", "Changes Requested"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"
        NEEDS_INFO = "needs_info", "Needs Info"
        CLOSED = "closed", "Closed"

    class Priority(models.TextChoices):
        LOW = "low", "Low"
        NORMAL = "normal", "Normal"
        HIGH = "high", "High"
        URGENT = "urgent", "Urgent"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="review_cases",
    )
    case_type = models.CharField(max_length=40, choices=CaseType.choices, db_index=True)
    subject_type = models.CharField(max_length=100)
    subject_id = models.UUIDField()
    status = models.CharField(
        max_length=25,
        choices=CaseStatus.choices,
        default=CaseStatus.OPEN,
        db_index=True,
    )
    priority = models.CharField(
        max_length=10,
        choices=Priority.choices,
        default=Priority.NORMAL,
    )
    assigned_to = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="assigned_review_cases",
    )
    sla_due_at = models.DateTimeField(null=True, blank=True)
    payload = models.JSONField(default=dict, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="created_review_cases",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    closed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "review_cases"
        indexes = [
            models.Index(fields=["case_type", "status", "sla_due_at"]),
            models.Index(fields=["assigned_to", "status"]),
            models.Index(fields=["tenant", "case_type"]),
        ]

    def __str__(self) -> str:
        return f"[{self.case_type}] {self.status} — {self.id}"


class ReviewDecision(models.Model):

    class Decision(models.TextChoices):
        APPROVE = "approve", "Approve"
        REJECT = "reject", "Reject"
        REQUEST_CHANGES = "request_changes", "Request Changes"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    review_case = models.ForeignKey(
        ReviewCase,
        on_delete=models.CASCADE,
        related_name="decisions",
    )
    decision = models.CharField(max_length=20, choices=Decision.choices)
    reason_code = models.CharField(max_length=50, null=True, blank=True)
    notes = models.TextField(null=True, blank=True)
    decided_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="review_decisions",
    )
    decided_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "review_decisions"
        indexes = [models.Index(fields=["review_case"])]

    def __str__(self) -> str:
        return f"{self.decision} on {self.review_case_id} by {self.decided_by_id}"


class ReviewComment(models.Model):

    class Visibility(models.TextChoices):
        INTERNAL = "internal", "Internal"
        APPLICANT_VISIBLE = "applicant_visible", "Applicant Visible"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    review_case = models.ForeignKey(
        ReviewCase,
        on_delete=models.CASCADE,
        related_name="comments",
    )
    visibility = models.CharField(
        max_length=25,
        choices=Visibility.choices,
        default=Visibility.INTERNAL,
    )
    body = models.TextField()
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="review_comments",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "review_comments"

    def __str__(self) -> str:
        return f"{self.visibility} comment on {self.review_case_id}"
