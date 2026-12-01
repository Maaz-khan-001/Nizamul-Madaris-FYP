import uuid

from django.conf import settings
from django.db import models

from apps.common.models import TenantOwnedModel
from apps.common.tenant_links import ParentTenantManager, ParentTenantMixin


class MadrasaSyllabusDocument(models.Model):

    class TrackType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        SCHOOL = "school", "School"

    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        ARCHIVED = "archived", "Archived"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="syllabus_documents",
    )
    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.MADRASA,
    )
    file = models.ForeignKey(
        "files.FileRecord",
        on_delete=models.PROTECT,
        related_name="syllabus_documents",
    )
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True)
    programme = models.ForeignKey(
        "references.RefProgramme",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="syllabus_documents",
    )
    status = models.CharField(
        max_length=20,
        choices=Status.choices,
        default=Status.ACTIVE,
    )
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="created_syllabus_documents",
    )
    created_at = models.DateTimeField(auto_now_add=True)
    archived_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "madrasa_syllabus_documents"
        ordering = ["-created_at"]
        indexes = [
            models.Index(
                fields=["tenant", "track_type", "status"],
                name="idx_syllabus_tnt_track_st",
            ),
        ]


class TenantGradeBandSet(TenantOwnedModel):

    class OwnerType(models.TextChoices):
        SCHOOL_TRACK = "school_track", "School Track"
        MADRASA_TRACK = "madrasa_track", "Madrasa Track"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        ACTIVE = "active", "Active"
        RETIRED = "retired", "Retired"

    owner_type = models.CharField(
        max_length=30,
        choices=OwnerType.choices,
        default=OwnerType.SCHOOL_TRACK,
    )
    version_number = models.IntegerField(default=1)
    name = models.CharField(max_length=100)
    status = models.CharField(
        max_length=20,
        choices=Status.choices,
        default=Status.DRAFT,
        db_index=True,
    )
    pass_threshold_pct = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        default=40.00,
    )
    effective_from = models.DateField()
    effective_to = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "tenant_grade_band_sets"
        indexes = [
            models.Index(fields=["tenant", "owner_type", "status"]),
        ]
        ordering = ["-version_number"]

    def __str__(self) -> str:
        return f"{self.name} (v{self.version_number})"


class TenantGradeBandItem(ParentTenantMixin, models.Model):

    TENANT_PARENT = "grade_band_set"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    grade_band_set = models.ForeignKey(
        TenantGradeBandSet,
        on_delete=models.CASCADE,
        related_name="items",
    )
    code = models.CharField(max_length=20)
    label = models.CharField(max_length=100, null=True, blank=True)
    label_ur = models.CharField(max_length=100, blank=True, default="")
    min_percentage = models.DecimalField(max_digits=5, decimal_places=2)
    max_percentage = models.DecimalField(max_digits=5, decimal_places=2)
    points = models.DecimalField(max_digits=4, decimal_places=2, null=True, blank=True)
    is_passing = models.BooleanField(default=True)
    sort_order = models.SmallIntegerField(default=0)

    objects = ParentTenantManager()

    class Meta:
        db_table = "tenant_grade_band_items"
        ordering = ["-min_percentage", "sort_order"]

    def __str__(self) -> str:
        return f"{self.code}: {self.min_percentage}% - {self.max_percentage}%"


class AcademicResultSubmission(TenantOwnedModel):

    class TrackType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        SCHOOL = "school", "School"

    class ExamPeriod(models.TextChoices):
        HALF_YEAR = "half_year", "Half Year"
        ANNUAL = "annual", "Annual"

    class GradeBandSource(models.TextChoices):
        PLATFORM = "platform", "Platform"
        TENANT = "tenant", "Tenant"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        SUBMITTED = "submitted", "Submitted"
        LOCKED = "locked", "Locked"

    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.MADRASA,
        db_index=True,
    )
    programme = models.ForeignKey(
        "references.RefProgramme",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="academic_result_submissions",
    )
    school_section = models.ForeignKey(
        "students.TenantSchoolSection",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="academic_result_submissions",
    )
    darja = models.ForeignKey(
        "references.RefDarjaLevel",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="academic_result_submissions",
    )
    school_class = models.ForeignKey(
        "students.TenantSchoolClass",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="academic_result_submissions",
    )
    exam = models.ForeignKey(
        "examinations.Exam",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="result_submissions",
    )
    exam_period = models.CharField(
        max_length=20,
        choices=ExamPeriod.choices,
        null=True,
        blank=True,
    )
    grade_band_source = models.CharField(
        max_length=20,
        choices=GradeBandSource.choices,
        default=GradeBandSource.PLATFORM,
    )
    grade_band_version = models.SmallIntegerField(null=True, blank=True)
    tenant_grade_band_set = models.ForeignKey(
        TenantGradeBandSet,
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="result_submissions",
    )
    session_label = models.CharField(max_length=20)
    status = models.CharField(
        max_length=40,
        choices=Status.choices,
        default=Status.DRAFT,
        db_index=True,
    )
    submitted_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="submitted_academic_results",
    )
    submitted_at = models.DateTimeField(null=True, blank=True)
    locked_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "academic_result_submissions"
        indexes = [
            models.Index(fields=["tenant", "track_type", "status"]),
            models.Index(fields=["tenant", "darja", "session_label"]),
            models.Index(fields=["tenant", "school_class", "session_label"]),
        ]
        ordering = ["-created_at"]

    def __str__(self) -> str:
        scope = self.darja or self.school_class
        return f"{self.session_label} - {scope} ({self.status})"

    def pass_threshold(self):
        return self.tenant_grade_band_set.pass_threshold_pct


class AcademicResultEntry(ParentTenantMixin, models.Model):

    TENANT_PARENT = "submission"

    class PassStatus(models.TextChoices):
        PASS = "pass", "Pass"
        FAIL = "fail", "Fail"
        ABSENT = "absent", "Absent"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    submission = models.ForeignKey(
        AcademicResultSubmission,
        on_delete=models.CASCADE,
        related_name="entries",
    )
    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="academic_result_entries",
    )
    student_identity = models.ForeignKey(
        "students.StudentIdentity",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="academic_result_entries",
    )
    total_obtained = models.DecimalField(
        max_digits=8,
        decimal_places=2,
        default=0.00,
    )
    total_marks = models.DecimalField(
        max_digits=8,
        decimal_places=2,
    )
    overall_percentage = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        default=0.00,
    )
    division_code = models.CharField(max_length=50, null=True, blank=True)
    pass_status = models.CharField(
        max_length=20,
        choices=PassStatus.choices,
        default=PassStatus.PASS,
    )
    is_corrected = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    objects = ParentTenantManager()

    class Meta:
        db_table = "academic_result_entries"
        indexes = [
            models.Index(fields=["student_identity"]),
            models.Index(fields=["submission"]),
        ]
        ordering = ["tenant_student__full_name"]

    def __str__(self) -> str:
        return f"{self.tenant_student.full_name} - {self.overall_percentage}% ({self.pass_status})"


class AcademicResultEntryMark(ParentTenantMixin, models.Model):

    TENANT_PARENT = "result_entry"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey("tenants.Tenant", on_delete=models.PROTECT, related_name="+")
    result_entry = models.ForeignKey(
        AcademicResultEntry,
        on_delete=models.CASCADE,
        related_name="marks",
    )
    subject = models.ForeignKey(
        "references.RefSubject",
        on_delete=models.PROTECT,
        related_name="academic_marks",
    )
    obtained_marks = models.DecimalField(max_digits=8, decimal_places=2)
    is_absent = models.BooleanField(default=False)
    total_marks = models.DecimalField(max_digits=8, decimal_places=2)
    subject_percentage = models.DecimalField(max_digits=5, decimal_places=2)

    objects = ParentTenantManager()

    class Meta:
        db_table = "academic_result_entry_marks"
        ordering = ["subject__name"]

    def __str__(self) -> str:
        return f"{self.subject.name}: {self.obtained_marks}/{self.total_marks}"


class ResultPdfUpload(TenantOwnedModel):

    class TrackType(models.TextChoices):
        MADRASA = "madrasa", "Madrasa"
        SCHOOL = "school", "School"

    track_type = models.CharField(
        max_length=20,
        choices=TrackType.choices,
        default=TrackType.MADRASA,
        db_index=True,
    )
    file = models.ForeignKey(
        "files.FileRecord",
        on_delete=models.PROTECT,
        related_name="result_pdf_uploads",
    )
    programme = models.ForeignKey(
        "references.RefProgramme",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="result_pdf_uploads",
    )
    session_label = models.CharField(max_length=20, null=True, blank=True)
    description = models.TextField(blank=True, default="")

    class Meta:
        db_table = "result_pdf_uploads"
        indexes = [
            models.Index(fields=["tenant", "programme"]),
            models.Index(fields=["tenant", "track_type"]),
        ]
        ordering = ["-created_at"]

    def __str__(self) -> str:
        return f"Result PDF: {self.session_label or 'N/A'}"
