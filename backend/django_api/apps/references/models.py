import uuid

from django.db import models

from apps.common.enums import ProgrammeTypeFamily


class RefBase(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    active = models.BooleanField(default=True, db_index=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        abstract = True


class RefLocation(RefBase):

    country_code = models.CharField(max_length=5, default="PK")
    province = models.CharField(max_length=100)
    district = models.CharField(max_length=100)
    city = models.CharField(max_length=100, null=True, blank=True)

    class Meta:
        db_table = "ref_locations"
        ordering = ["province", "district", "city"]
        indexes = [
            models.Index(fields=["province", "district"]),
        ]

    def __str__(self) -> str:
        parts = [self.district, self.province, self.country_code]
        if self.city:
            parts.insert(0, self.city)
        return ", ".join(parts)


class RefMaslak(RefBase):
    code = models.CharField(max_length=50, unique=True)
    name = models.CharField(max_length=100)

    class Meta:
        db_table = "ref_maslak"
        ordering = ["name"]

    def __str__(self) -> str:
        return self.name


class RefMadrasaCategory(RefBase):
    code = models.CharField(max_length=50, unique=True)
    name = models.CharField(max_length=100)
    name_ur = models.CharField(max_length=150, blank=True, default="")

    class Meta:
        db_table = "ref_madrasa_categories"
        ordering = ["name"]

    def __str__(self) -> str:
        return self.name


class RefProgramme(RefBase):
    code = models.CharField(max_length=50, unique=True)
    name = models.CharField(max_length=100)
    name_ur = models.CharField(max_length=150, blank=True, default="")

    class Meta:
        db_table = "ref_programmes"
        ordering = ["name"]

    def __str__(self) -> str:
        return self.name


class RefProgrammeType(RefBase):
    code = models.CharField(max_length=80, unique=True)
    name = models.CharField(max_length=150)
    family = models.CharField(max_length=20, choices=ProgrammeTypeFamily.choices)

    class Meta:
        db_table = "ref_programme_types"
        ordering = ["family", "name"]

    def __str__(self) -> str:
        return f"{self.name} ({self.family})"


class RefDarjaLevel(RefBase):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="tenant_darja_levels",
        db_index=True,
    )
    programme = models.ForeignKey(
        RefProgramme,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="darja_levels",
    )
    code = models.CharField(max_length=100, blank=True, default="")
    display_name = models.CharField(max_length=150)
    name_ur = models.CharField(max_length=150, blank=True, default="")
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        db_table = "ref_darja_levels"
        ordering = ["sort_order", "display_name"]
        indexes = [
            models.Index(fields=["tenant", "active"]),
        ]

    def __str__(self) -> str:
        name = self.display_name
        if self.name_ur:
            name = f"{name} ({self.name_ur})"
        return f"{self.sort_order}. {name}" if self.sort_order else name


class RefSubject(RefBase):
    tenant = models.ForeignKey(
        "tenants.Tenant",
        null=True,
        blank=True,
        on_delete=models.PROTECT,
        related_name="tenant_subjects",
        db_index=True,
    )
    code = models.CharField(max_length=100, blank=True, default="")
    name = models.CharField(max_length=150)
    name_ur = models.CharField(max_length=150, blank=True, default="")

    class Meta:
        db_table = "ref_subjects"
        ordering = ["name"]
        indexes = [
            models.Index(fields=["tenant", "active"]),
        ]

    def __str__(self) -> str:
        if self.name_ur:
            return f"{self.name} ({self.name_ur})"
        return self.name


class RefGradeBand(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    version_number = models.PositiveSmallIntegerField()
    code = models.CharField(max_length=50)
    label = models.CharField(max_length=100)
    min_percentage = models.DecimalField(max_digits=5, decimal_places=2)
    max_percentage = models.DecimalField(max_digits=5, decimal_places=2)
    active = models.BooleanField(default=True, db_index=True)
    effective_from = models.DateField()
    effective_to = models.DateField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "ref_grade_bands"
        ordering = ["-version_number", "-min_percentage"]

    def __str__(self) -> str:
        return f"v{self.version_number} {self.label} ({self.min_percentage}%–{self.max_percentage}%)"
