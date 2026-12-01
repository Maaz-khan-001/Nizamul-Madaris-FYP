from django.apps import AppConfig


class CommonConfig(AppConfig):
    name = 'apps.common'

    def ready(self) -> None:
        from django.db.models.signals import post_migrate

        from apps.common import app_version
        from apps.common import db_context
        from apps.common.protected_records import connect_guards
        from apps.common.rls import apply_role_grants

        connect_guards()
        post_migrate.connect(apply_role_grants, sender=self, dispatch_uid="rls_apply_role_grants")
