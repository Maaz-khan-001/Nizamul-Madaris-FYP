import uuid

from django.conf import settings
from django.db import models


class UserFavourite(models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="favourites",
    )
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.PROTECT,
        related_name="favourited_by",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "user_favourites"
        verbose_name = "User Favourite"
        verbose_name_plural = "User Favourites"
        indexes = [
            models.Index(fields=["user", "-created_at"]),
            models.Index(fields=["tenant"]),
        ]
        ordering = ["-created_at"]

    def __str__(self) -> str:
        return f"Favourite: User {self.user_id} -> Tenant {self.tenant_id}"
