from __future__ import annotations

import uuid

from django.conf import settings
from django.db import models

from apps.common.enums import ExamStatus
from apps.common.tenant_links import ParentTenantManager, ParentTenantMixin


class Exam(models.Model):

    class TrackType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        SCHOOL = "school", "School"

    class Type(models.TextChoices):
        FIRST_TERM = "first_term", "First Term"
        SECOND_TERM = "second_term", "Second Term"
        MONTHLY = "monthly", "Monthly"
        QUARTERLY = "quarterly", "Quarterly"
        HALF_YEARLY = "half_yearly", "Half-Yearly"
        ANNUAL = "annual", "Annual"
        ENTRY_TEST = "entry_test", "Entry Test"
        CUSTOM = "custom", "Custom"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="exams",
        db_index=True,
    )
    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.MADRASA,
        db_index=True,
    )
    name = models.CharField(max_length=150)
    exam_type = models.CharField(max_length=20, choices=Type.choices)
    session_label = models.CharField(max_length=20)
    start_date = models.DateField(null=True, blank=True)
    end_date = models.DateField(null=True, blank=True)
    status = models.CharField(
        max_length=20,
        choices=ExamStatus.choices,
        default=ExamStatus.DRAFT,
        db_index=True,
    )
    timetable_published_at = models.DateTimeField(null=True, blank=True)
    timetable_dirty_at = models.DateTimeField(null=True, blank=True)
    cancel_reason = models.TextField(blank=True, default="", db_default="")
    cancelled_at = models.DateTimeField(null=True, blank=True)
    completed_at = models.DateTimeField(null=True, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="created_exams",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    deleted_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "exams"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["tenant", "track_type", "status"]),
            models.Index(fields=["tenant", "session_label"]),
        ]

    def __str__(self) -> str:
        return f"{self.name} ({self.session_label})"


class ExamApplicableScope(ParentTenantMixin, models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    TENANT_PARENT = "exam"

    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    exam = models.ForeignKey(Exam, on_delete=models.CASCADE, related_name="applicable_scopes")
    darja = models.ForeignKey(
        "references.RefDarjaLevel",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="exam_applicable_scopes",
    )
    school_class = models.ForeignKey(
        "students.TenantSchoolClass",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="exam_applicable_scopes",
    )

    objects = ParentTenantManager()

    class Meta:
        db_table = "exam_applicable_scopes"
        indexes = [models.Index(fields=["exam"])]

    def __str__(self) -> str:
        return str(self.darja or self.school_class)


class ExamTimetableEntry(ParentTenantMixin, models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    TENANT_PARENT = "exam"

    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    exam = models.ForeignKey(Exam, on_delete=models.PROTECT, related_name="timetable_entries")
    subject = models.ForeignKey(
        "references.RefSubject",
        on_delete=models.PROTECT,
        related_name="exam_timetable_entries",
    )
    darja = models.ForeignKey(
        "references.RefDarjaLevel",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="exam_timetable_entries",
    )
    school_class = models.ForeignKey(
        "students.TenantSchoolClass",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="exam_timetable_entries",
    )
    exam_date = models.DateField()
    start_time = models.TimeField(null=True, blank=True)
    end_time = models.TimeField(null=True, blank=True)
    room_number = models.CharField(max_length=50, blank=True, default="")
    created_at = models.DateTimeField(auto_now_add=True)

    objects = ParentTenantManager()

    class Meta:
        db_table = "exam_timetable_entries"
        ordering = ["exam_date", "start_time", "id"]
        indexes = [models.Index(fields=["exam", "exam_date"])]

    def __str__(self) -> str:
        return f"{self.exam}: {self.subject} on {self.exam_date}"
