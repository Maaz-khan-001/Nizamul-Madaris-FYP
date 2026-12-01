from django.apps import AppConfig


class GuardianCommConfig(AppConfig):
    name = "apps.guardian_comm"

    def ready(self):
        from apps.guardian_comm import checks
