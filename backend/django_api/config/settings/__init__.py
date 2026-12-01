import os

from config.settings.environment import resolve_environment

_env = resolve_environment(os.environ.get("DJANGO_ENV"))

if _env == "production":
    from config.settings.production import *
elif _env == "development":
    from config.settings.development import *
