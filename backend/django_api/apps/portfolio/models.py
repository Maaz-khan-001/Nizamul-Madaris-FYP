from django.conf import settings
from django.db import models

from apps.common.models import TenantOwnedModel


class DisciplineCategory(models.TextChoices):
    WARNING = "warning", "Warning"
    MISCONDUCT = "misconduct", "Misconduct"
    SUSPENSION = "suspension", "Suspension"
    OTHER = "other", "Other"


class DisciplineRecord(TenantOwnedModel):

    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="discipline_records",
    )
    category = models.CharField(
        max_length=20,
        choices=DisciplineCategory.choices,
        default=DisciplineCategory.WARNING,
        db_index=True,
    )
    date = models.DateField(db_index=True)
    description = models.TextField()

    class Meta:
        db_table = "student_discipline_records"
        ordering = ["-date", "-created_at"]
        indexes = [
            models.Index(fields=["tenant", "tenant_student"]),
            models.Index(fields=["tenant_student", "date"]),
            models.Index(fields=["tenant", "category"]),
        ]

    def __str__(self) -> str:
        return f"{self.tenant_student.full_name} - {self.get_category_display()} ({self.date})"


class AchievementRecord(TenantOwnedModel):

    tenant_student = models.ForeignKey(
        "students.TenantStudent",
        on_delete=models.PROTECT,
        related_name="achievement_records",
    )
    title = models.CharField(max_length=150)
    date = models.DateField(db_index=True)
    description = models.TextField()
    awarded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="awarded_achievements",
    )

    class Meta:
        db_table = "student_achievement_records"
        ordering = ["-date", "-created_at"]
        indexes = [
            models.Index(fields=["tenant", "tenant_student"]),
            models.Index(fields=["tenant_student", "date"]),
        ]

    def __str__(self) -> str:
        return f"{self.tenant_student.full_name} - {self.title} ({self.date})"
