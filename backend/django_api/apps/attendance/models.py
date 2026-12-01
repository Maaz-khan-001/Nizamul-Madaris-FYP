import uuid

from django.conf import settings
from django.db import models

from apps.common.models import TenantOwnedModel
from apps.common.tenant_links import ParentTenantManager, ParentTenantMixin


class TrackType(models.TextChoices):
    MADRASA = "madrasa", "Madrasa"
    SCHOOL = "school", "School"


class SessionStatus(models.TextChoices):
    SUBMITTED = "submitted", "Submitted"
    LOCKED = "locked", "Locked"
    CORRECTED = "corrected", "Corrected"


class AttendanceStatus(models.TextChoices):
    PRESENT = "present", "Present"
    ABSENT = "absent", "Absent"
    LEAVE = "leave", "Leave"


class AttendanceSession(TenantOwnedModel):

    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.MADRASA,
        db_index=True,
    )
    darja = models.ForeignKey(
        "references.RefDarjaLevel",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="attendance_sessions",
    )
    school_class = models.ForeignKey(
        "students.TenantSchoolClass",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="attendance_sessions",
    )
    school_section = models.ForeignKey(
        "students.TenantSchoolSection",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="attendance_sessions",
    )
    subject = models.ForeignKey(
        "references.RefSubject",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="attendance_sessions",
    )
    session_date = models.DateField(db_index=True)
    status = models.CharField(
        max_length=20,
        choices=SessionStatus.choices,
        default=SessionStatus.SUBMITTED,
        db_index=True,
    )
    submitted_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="submitted_attendance_sessions",
    )
    submitted_at = models.DateTimeField(auto_now_add=True)
    locked_at = models.DateTimeField(null=True, blank=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "attendance_sessions"
        indexes = [
            models.Index(fields=["tenant", "track_type", "session_date"]),
            models.Index(fields=["tenant", "status", "session_date"]),
        ]
        ordering = ["-session_date", "-created_at"]

    def __str__(self) -> str:
        scope_str = self.darja.display_name if self.darja else (self.school_class.display_name if self.school_class else "Custom")
        return f"{self.tenant.name} | {scope_str} | {self.session_date} ({self.status})"


class AttendanceEntry(ParentTenantMixin, models.Model):

    TENANT_PARENT = "attendance_session"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    attendance_session = models.ForeignKey(
        AttendanceSession,
        on_delete=models.PROTECT,
        related_name="entries",
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="attendance_entries",
    )
    status = models.CharField(
        max_length=20,
        choices=AttendanceStatus.choices,
        default=AttendanceStatus.PRESENT,
    )
    marked_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="marked_attendance_entries",
    )
    marked_at = models.DateTimeField(auto_now_add=True)

    objects = ParentTenantManager()

    class Meta:
        db_table = "attendance_entries"
        indexes = [
            models.Index(fields=["attendance_session"]),
            models.Index(fields=["tenant_student"]),
        ]
        ordering = ["tenant_student__full_name"]

    def __str__(self) -> str:
        return f"{self.tenant_student.full_name}: {self.status}"


class AttendanceCorrection(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="attendance_corrections",
    )
    attendance_session = models.ForeignKey(
        AttendanceSession,
        on_delete=models.PROTECT,
        related_name="corrections",
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="attendance_corrections",
    )
    old_status = models.CharField(
        max_length=20,
        choices=AttendanceStatus.choices,
        blank=True,
    )
    new_status = models.CharField(
        max_length=20,
        choices=AttendanceStatus.choices,
    )
    reason = models.TextField(blank=True, default="")
    subject = models.ForeignKey(
        "references.RefSubject", null=True, blank=True, on_delete=models.PROTECT, related_name="+",
    )
    school_section = models.ForeignKey(
        "students.TenantSchoolSection", null=True, blank=True, on_delete=models.PROTECT, related_name="+",
    )
    is_added_entry = models.BooleanField(default=False)
    corrected_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="corrected_attendance_entries",
    )
    corrected_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "attendance_corrections"
        indexes = [
            models.Index(fields=["attendance_session", "tenant_student"]),
            models.Index(fields=["tenant", "corrected_at"]),
        ]
        ordering = ["-corrected_at"]

    def __str__(self) -> str:
        return f"Correction for {self.tenant_student.full_name}: {self.old_status} -> {self.new_status}"


class TenantAttendanceSetting(models.Model):

    tenant = models.OneToOneField(
        "tenants.Tenant",
        primary_key=True,
        on_delete=models.PROTECT,
        related_name="attendance_setting",
    )
    low_attendance_threshold_pct = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        default=75.00,
    )
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "tenant_attendance_settings"

    def __str__(self) -> str:
        return f"{self.tenant.name}: Threshold {self.low_attendance_threshold_pct}%"


class MonthLockState(models.TextChoices):
    LOCKED = "locked", "Locked"
    UNLOCKED = "unlocked", "Unlocked"


class AttendanceMonthLock(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="attendance_month_locks")
    month = models.DateField(help_text="First day of the locked month.")
    state = models.CharField(max_length=10, choices=MonthLockState.choices, default=MonthLockState.LOCKED)
    locked_at = models.DateTimeField()

    class Meta:
        db_table = "attendance_month_locks"
        indexes = [models.Index(fields=["tenant", "state"], name="idx_att_month_lock_state")]
        ordering = ["-month"]


class AttendanceSettingsHistory(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    low_attendance_threshold_pct = models.DecimalField(max_digits=5, decimal_places=2)
    effective_from = models.DateField()
    changed_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="+",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "attendance_settings_history"
        indexes = [models.Index(fields=["tenant", "effective_from"], name="idx_att_settings_hist")]
        ordering = ["-effective_from", "-created_at"]
