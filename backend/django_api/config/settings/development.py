from .development_policy import development_periodic_schedule
from .base import *

DEBUG = True

ALLOWED_HOSTS = ["*"]

CORS_ALLOW_ALL_ORIGINS = True

MODULE_RELEASE_MATRIX = {
    module_key: True for module_key in MODULE_RELEASE_MATRIX
}

ENABLE_DEVELOPMENT_BUSINESS_AUTOMATION = env.bool(
    "ENABLE_DEVELOPMENT_BUSINESS_AUTOMATION",
    default=False,
)
CELERY_BEAT_SCHEDULE = development_periodic_schedule(
    CELERY_BEAT_SCHEDULE,
    business_automation_enabled=ENABLE_DEVELOPMENT_BUSINESS_AUTOMATION,
)

EMAIL_BACKEND = "django.core.mail.backends.console.EmailBackend"

LOGGING["loggers"]["django.db.backends"]["level"] = "DEBUG"

if not FIELD_ENCRYPTION_KEY:
    FIELD_ENCRYPTION_KEY = "ItiTW3v_bDgZCViE2FPLMRgRtB12mTBFwHOVoTkEXbE="
if not CNIC_HMAC_KEY:
    CNIC_HMAC_KEY = "dev-hmac-key-replace-in-production-32ch"
