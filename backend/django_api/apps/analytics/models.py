import uuid

from django.db import models


class AnalyticsDailyTenantMetric(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="daily_analytics_metrics",
    )
    metric_date = models.DateField(db_index=True)
    active_students_count = models.PositiveIntegerField(default=0)
    active_students_madrasa = models.PositiveIntegerField(default=0)
    active_students_school = models.PositiveIntegerField(default=0)
    active_staff_count = models.PositiveIntegerField(default=0)
    attendance_rate_pct = models.DecimalField(
        max_digits=5, decimal_places=2, null=True, blank=True
    )
    attendance_rate_madrasa = models.DecimalField(
        max_digits=5, decimal_places=2, null=True, blank=True
    )
    attendance_rate_school = models.DecimalField(
        max_digits=5, decimal_places=2, null=True, blank=True
    )
    profile_views = models.PositiveIntegerField(default=0)
    open_job_postings = models.PositiveIntegerField(default=0)
    fee_collected_pkr = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    fee_outstanding_pkr = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    finance_income_pkr = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    finance_expense_pkr = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "analytics_daily_tenant_metrics"
        indexes = [models.Index(fields=["tenant", "metric_date"])]
        ordering = ["-metric_date"]

    def __str__(self) -> str:
        return f"{self.tenant_id} @ {self.metric_date}"
