from datetime import timedelta
from pathlib import Path

import environ
from corsheaders.defaults import default_headers

BASE_DIR = Path(__file__).resolve().parent.parent.parent

env = environ.Env(DEBUG=(bool, False))
environ.Env.read_env(BASE_DIR / ".env")

from config.firebase import initialize_firebase
initialize_firebase()

SECRET_KEY = env("SECRET_KEY")
DEBUG = env("DEBUG")
ALLOWED_HOSTS = env.list("ALLOWED_HOSTS", default=["localhost", "127.0.0.1"])

APPEND_SLASH = False


AUTH_USER_MODEL = "identity.User"

DJANGO_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
]

THIRD_PARTY_APPS = [
    "rest_framework",
    "rest_framework_simplejwt",
    "rest_framework_simplejwt.token_blacklist",
    "corsheaders",
]

LOCAL_APPS = [
    "apps.common",
    "apps.core_app",
    "apps.identity.apps.IdentityConfig",
    "apps.tenants",
    "apps.membership",
    "apps.verification",
    "apps.discovery",
    "apps.teachers",
    "apps.students",
    "apps.academics",
    "apps.attendance",
    "apps.subscriptions",
    "apps.files",
    "apps.notifications",
    "apps.announcements",
    "apps.complaints",
    "apps.analytics",
    "apps.admin_ops",
    "apps.references",
    "apps.finance",
    "apps.fees",
    "apps.examinations",
    "apps.guardian_comm",
    "apps.portfolio",
    "apps.library",
]

# NM-LTGEF
INSTALLED_APPS = DJANGO_APPS + THIRD_PARTY_APPS + LOCAL_APPS

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "corsheaders.middleware.CorsMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "apps.common.db_context.DatabaseContextMiddleware",
    "apps.common.app_version.AppVersionMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
    "apps.core_app.middleware.RequestLoggingMiddleware",
    "apps.core_app.middleware.TenantContextMiddleware",
    "apps.core_app.middleware.RateLimitMiddleware",
    "apps.core_app.middleware.SubscriptionWriteLockMiddleware",
    "apps.core_app.middleware.FrozenAccountMiddleware",
    "apps.core_app.middleware.AuditLogMiddleware",
    "apps.core_app.middleware.ModuleReleaseEnforcementMiddleware",
]

ROOT_URLCONF = "config.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "config.wsgi.application"

DB_ROLE_SPLIT = env.bool("DB_ROLE_SPLIT", default=True)

import os as _os

from config.settings.db_roles import build_databases, role_login
from config.settings.environment import resolve_environment

_PRODUCTION = resolve_environment(_os.environ.get("DJANGO_ENV")) == "production"
DATABASES = build_databases(env, split=DB_ROLE_SPLIT, production=_PRODUCTION)
DATABASE_ROUTERS = ["apps.common.db_context.PlatformAliasRouter"]
DATABASE_ROLE_LOGINS = {
    role: role_login(env, role, production=_PRODUCTION) for role in ("app", "platform")
} if DB_ROLE_SPLIT else {}
PLATFORM_DB_ALIAS = "platform"
RLS_CONTEXT_GUARD = "log"
REQUEST_TRANSACTION_EXEMPT_PREFIXES = (
    "/api/v1/tenant/subscription/pay/",
    "/api/v1/subscriptions/confirm-attempt/",
    "/api/v1/webhooks/",
    "/payment/",
    "/health/",
)

CACHES = {
    "default": {
        "BACKEND": "django.core.cache.backends.redis.RedisCache",
        "LOCATION": env("REDIS_URL"),
    }
}

TRUSTED_PROXY_IPS = env.list("TRUSTED_PROXY_IPS", default=[])

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "en-us"
TIME_ZONE = "UTC"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
MEDIA_URL = "media/"
MEDIA_ROOT = BASE_DIR / "media"

FILE_UPLOAD_MAX_MEMORY_SIZE = 5 * 1024 * 1024
FILE_UPLOAD_HANDLERS = [
    "apps.common.upload_limits.SizeLimitUploadHandler",
    "django.core.files.uploadhandler.MemoryFileUploadHandler",
    "django.core.files.uploadhandler.TemporaryFileUploadHandler",
]
DATA_UPLOAD_MAX_MEMORY_SIZE = 5 * 1024 * 1024
RESEND_VERIFICATION_MAX_PER_HOUR = env.int(
    "RESEND_VERIFICATION_MAX_PER_HOUR",
    default=5,
)

REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": (
        "apps.identity.authentication.AccountStateJWTAuthentication",
    ),
    "DEFAULT_PERMISSION_CLASSES": (
        "apps.common.access.engine.AccessGate",
    ),
    "DEFAULT_RENDERER_CLASSES": (
        "rest_framework.renderers.JSONRenderer",
    ),
    "DEFAULT_PAGINATION_CLASS": "apps.common.pagination.StandardPagination",
    "EXCEPTION_HANDLER": "apps.common.exceptions.custom_exception_handler",
}

SIMPLE_JWT = {
    "ACCESS_TOKEN_LIFETIME": timedelta(minutes=15),
    "REFRESH_TOKEN_LIFETIME": timedelta(days=7),
    "ROTATE_REFRESH_TOKENS": True,
    "BLACKLIST_AFTER_ROTATION": True,
    "UPDATE_LAST_LOGIN": True,
    "ALGORITHM": "HS256",
    "SIGNING_KEY": SECRET_KEY,
    "AUTH_HEADER_TYPES": ("Bearer",),
    "USER_ID_FIELD": "id",
    "USER_ID_CLAIM": "user_id",
}

CORS_ALLOWED_ORIGINS = env.list(
    "CORS_ALLOWED_ORIGINS",
    default=["http://localhost:3000", "http://127.0.0.1:3000"],
)
CORS_ALLOW_CREDENTIALS = True
CORS_ALLOW_HEADERS = (
    *default_headers, "x-tenant-id", "x-track-type", "idempotency-key", "x-base-updated-at", "x-reauth-token",
    "x-app-version",)


MIN_APP_VERSION = env("MIN_APP_VERSION", default="0.0.0")

CELERY_BROKER_URL = env("REDIS_URL")
CELERY_RESULT_BACKEND = env("REDIS_URL")
CELERY_ACCEPT_CONTENT = ["json"]
CELERY_TASK_SERIALIZER = "json"
CELERY_RESULT_SERIALIZER = "json"
CELERY_TIMEZONE = "UTC"

from celery.schedules import crontab

CELERY_BEAT_SCHEDULE = {
    "dispatch-domain-events": {
        "task": "apps.common.tasks.dispatch_domain_events",
        "schedule": 30.0,
    },
    "dispatch-scheduled-announcements": {
        "task": "apps.announcements.tasks.dispatch_scheduled_announcements",
        "schedule": 30.0,
    },
    "rescan-pending-files": {
        "task": "apps.files.tasks.rescan_pending_files",
        "schedule": 60.0,
    },
    "subscription-billing-cycles": {
        "task": "apps.subscriptions.tasks.generate_due_billing_cycles",
        "schedule": crontab(hour=0, minute=5),
    },
    "subscription-state-progression": {
        "task": "apps.subscriptions.tasks.progress_subscription_states",
        "schedule": crontab(hour=0, minute=20),
    },
    "subscription-reminders": {
        "task": "apps.subscriptions.tasks.dispatch_subscription_reminders",
        "schedule": crontab(hour=8, minute=0),
    },
    "subscription-failed-payment-retry": {
        "task": "apps.subscriptions.tasks.retry_failed_saved_method_payments",
        "schedule": crontab(hour="*/1", minute=15),
    },
    "safepay-retry-unprocessed-events": {
        "task": "apps.subscriptions.tasks.retry_unprocessed_gateway_events",
        "schedule": 120.0,
    },
    "safepay-reconcile-pending-attempts": {
        "task": "apps.subscriptions.tasks.reconcile_pending_payment_attempts",
        "schedule": crontab(minute="*/10"),
        "options": {"expires": 540},
    },
    "monthly-guardian-summaries": {
        "task": "apps.guardian_comm.tasks.send_monthly_guardian_summaries",
        "schedule": crontab(hour=18, minute=59, day_of_month="28-31"),
    },
    "attendance-month-lock": {
        "task": "apps.attendance.tasks.lock_attendance_months",
        "schedule": crontab(minute=5),
    },
    "exam-status-progression": {
        "task": "apps.examinations.tasks.advance_exam_statuses",
        "schedule": crontab(minute=10),
    },
    "exam-timetable-notices": {
        "task": "apps.examinations.tasks.flush_timetable_notices",
        "schedule": 60.0,
        "options": {"expires": 55},
    },
    "evaluate-consecutive-absence-alerts": {
        "task": "apps.guardian_comm.tasks.evaluate_consecutive_absence_alerts",
        "schedule": crontab(hour=18, minute=30),
    },
}

EMAIL_BACKEND = env("EMAIL_BACKEND", default="django.core.mail.backends.smtp.EmailBackend")
EMAIL_HOST = env("EMAIL_HOST", default="")
EMAIL_PORT = env.int("EMAIL_PORT", default=587)
EMAIL_USE_TLS = env.bool("EMAIL_USE_TLS", default=True)
EMAIL_HOST_USER = env("EMAIL_HOST_USER", default="")
EMAIL_HOST_PASSWORD = env("EMAIL_HOST_PASSWORD", default="")
DEFAULT_FROM_EMAIL = env("DEFAULT_FROM_EMAIL", default="noreply@example.com")

FIELD_ENCRYPTION_KEY = env("FIELD_ENCRYPTION_KEY", default="")
CNIC_HMAC_KEY = env("CNIC_HMAC_KEY", default="")

FRONTEND_URL = env("FRONTEND_URL", default="http://localhost:3000")

GOOGLE_OAUTH_CLIENT_ID = env("GOOGLE_OAUTH_CLIENT_ID", default="")
GOOGLE_OAUTH_CLIENT_SECRET = env("GOOGLE_OAUTH_CLIENT_SECRET", default="")
ENABLE_GOOGLE_OAUTH = env.bool("ENABLE_GOOGLE_OAUTH", default=False)

ENABLE_SMS_GATEWAY = env.bool("ENABLE_SMS_GATEWAY", default=False)
SMS_PROVIDER_CLASS = env(
    "SMS_PROVIDER_CLASS",
    default="apps.guardian_comm.sms_providers.DisabledSmsProvider",
)
SMS_RATE_LIMIT_PER_MINUTE = env.int("SMS_RATE_LIMIT_PER_MINUTE", default=60)
SMS_HTTP_TIMEOUT_SECONDS = env.int("SMS_HTTP_TIMEOUT_SECONDS", default=15)
SMS_MAX_RESPONSE_BYTES = env.int("SMS_MAX_RESPONSE_BYTES", default=65536)
SMS_SENDER_ID = env("SMS_SENDER_ID", default="")
TWILIO_ACCOUNT_SID = env("TWILIO_ACCOUNT_SID", default="")
TWILIO_AUTH_TOKEN = env("TWILIO_AUTH_TOKEN", default="")
TWILIO_FROM_NUMBER = env("TWILIO_FROM_NUMBER", default="")
TWILIO_MESSAGING_SERVICE_SID = env("TWILIO_MESSAGING_SERVICE_SID", default="")
SMS_HTTP_API_URL = env("SMS_HTTP_API_URL", default="")
SMS_HTTP_API_KEY = env("SMS_HTTP_API_KEY", default="")
SMS_HTTP_AUTH_HEADER = env("SMS_HTTP_AUTH_HEADER", default="Authorization")
SMS_HTTP_AUTH_SCHEME = env("SMS_HTTP_AUTH_SCHEME", default="Bearer")
SMS_HTTP_RECIPIENT_FIELD = env("SMS_HTTP_RECIPIENT_FIELD", default="recipient_number")
SMS_HTTP_MESSAGE_FIELD = env("SMS_HTTP_MESSAGE_FIELD", default="message_body")
SMS_HTTP_REFERENCE_FIELD = env("SMS_HTTP_REFERENCE_FIELD", default="reference_id")
ENABLE_SAFEPAY = env.bool("ENABLE_SAFEPAY", default=False)
SAFEPAY_ENVIRONMENT = env("SAFEPAY_ENVIRONMENT", default="sandbox")
SAFEPAY_PUBLIC_KEY = env("SAFEPAY_PUBLIC_KEY", default="")
SAFEPAY_SECRET_KEY = env("SAFEPAY_SECRET_KEY", default="")
SAFEPAY_WEBHOOK_SECRET = env("SAFEPAY_WEBHOOK_SECRET", default="")
SAFEPAY_API_BASE_URL = env("SAFEPAY_API_BASE_URL", default="")
SAFEPAY_CHECKOUT_BASE_URL = env("SAFEPAY_CHECKOUT_BASE_URL", default="")
SAFEPAY_RETURN_BASE_URL = env("SAFEPAY_RETURN_BASE_URL", default="").rstrip("/")
SAFEPAY_SUCCESS_URL = env(
    "SAFEPAY_SUCCESS_URL",
    default=(
        f"{SAFEPAY_RETURN_BASE_URL}/payment/return/success/"
        if SAFEPAY_RETURN_BASE_URL else f"{FRONTEND_URL}/payment/success"
    ),
)
SAFEPAY_CANCEL_URL = env(
    "SAFEPAY_CANCEL_URL",
    default=(
        f"{SAFEPAY_RETURN_BASE_URL}/payment/return/cancel/"
        if SAFEPAY_RETURN_BASE_URL else f"{FRONTEND_URL}/payment/cancel"
    ),
)
SAFEPAY_HTTP_TIMEOUT_SECONDS = env.int("SAFEPAY_HTTP_TIMEOUT_SECONDS", default=15)
SAFEPAY_RECONCILE_STALE_MINUTES = env.int("SAFEPAY_RECONCILE_STALE_MINUTES", default=15)
SAFEPAY_RECONCILE_EXPIRE_HOURS = env.int("SAFEPAY_RECONCILE_EXPIRE_HOURS", default=24)
SAFEPAY_RECONCILE_LOOKBACK_HOURS = env.int("SAFEPAY_RECONCILE_LOOKBACK_HOURS", default=72)
SAFEPAY_RECONCILE_BATCH_SIZE = env.int("SAFEPAY_RECONCILE_BATCH_SIZE", default=50)
SAFEPAY_WEBHOOK_SECRET_PREVIOUS = env("SAFEPAY_WEBHOOK_SECRET_PREVIOUS", default="")
SUBSCRIPTION_PAYMENT_GATEWAY_CLASS = env(
    "SUBSCRIPTION_PAYMENT_GATEWAY_CLASS",
    default=(
        "apps.subscriptions.gateways.SafepayGateway"
        if ENABLE_SAFEPAY
        else "apps.subscriptions.gateways.SandboxSafepayGateway"
        if DEBUG
        else "apps.subscriptions.gateways.DisabledSafepayGateway"
    ),
)
ENABLE_WHATSAPP_API = False

MODULE_RELEASE_MATRIX = {
    "finance_module": env.bool("ENABLE_FINANCE_MODULE", default=False),
    "fee_management": env.bool("ENABLE_FEE_MANAGEMENT", default=False),
    "examination_management": env.bool("ENABLE_EXAMINATIONS", default=False),
    "parent_communication": env.bool("ENABLE_PARENT_COMMUNICATION", default=False),
}

_ALL_OPTIONAL_MODULES = (
    "finance_module", "fee_management", "examination_management", "parent_communication",
)
MODULE_PLAN_ENTITLEMENTS = {
    "institution_monthly_v2": _ALL_OPTIONAL_MODULES,
}
MODULE_DEFAULTS_WITHOUT_PLAN = _ALL_OPTIONAL_MODULES

AUDIT_LOG_RETENTION_YEARS = env.int("AUDIT_LOG_RETENTION_YEARS", default=7)
OUTBOX_DISPATCH_BATCH_SIZE = env.int("OUTBOX_DISPATCH_BATCH_SIZE", default=50)
EVENT_REGISTRY_STRICT = env.bool("EVENT_REGISTRY_STRICT", default=False)
SUBSCRIPTION_LIFECYCLE_BATCH_SIZE = env.int(
    "SUBSCRIPTION_LIFECYCLE_BATCH_SIZE", default=100
)
NOTIFICATION_AUDIENCE_CHUNK_SIZE = env.int(
    "NOTIFICATION_AUDIENCE_CHUNK_SIZE", default=200
)

CLAMAV_HOST = env("CLAMAV_HOST", default="")
CLAMAV_PORT = env.int("CLAMAV_PORT", default=3310)
FILE_SCAN_MAX_ATTEMPTS = env.int("FILE_SCAN_MAX_ATTEMPTS", default=5)
FILE_DOWNLOAD_URL_TTL_SECONDS = env.int("FILE_DOWNLOAD_URL_TTL_SECONDS", default=300)

LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "verbose": {
            "format": "{levelname} {asctime} {module} {process:d} {thread:d} {message}",
            "style": "{",
        },
        "simple": {
            "format": "{levelname} {message}",
            "style": "{",
        },
    },
    "handlers": {
        "console": {
            "class": "logging.StreamHandler",
            "formatter": "verbose",
        },
    },
    "root": {
        "handlers": ["console"],
        "level": "INFO",
    },
    "loggers": {
        "django": {"handlers": ["console"], "level": "INFO", "propagate": False},
        "django.db.backends": {"handlers": ["console"], "level": "WARNING", "propagate": False},
        "apps": {"handlers": ["console"], "level": "DEBUG", "propagate": False},
        "celery": {"handlers": ["console"], "level": "INFO", "propagate": False},
    },
}
