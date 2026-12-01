"""Urls.py urls."""
from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.urls import include, path

from apps.subscriptions.views import payment_return_page
from config.health import liveness_check, readiness_check


urlpatterns = [
    path("admin/", admin.site.urls),
    path("health/", liveness_check, name="health-check"),
    path("health/live/", liveness_check, name="liveness-check"),
    path("health/ready/", readiness_check, name="readiness-check"),
    path("payment/return/<str:result>/", payment_return_page, name="payment-return"),
    path("api/v1/auth/", include("apps.identity.urls")),
    path("api/v1/tenant/", include("apps.tenants.urls")),
    path("api/v1/tenant/", include("apps.academics.urls")),
    path("api/v1/academic/", include("apps.academics.urls")),
    path("api/v1/tenant/", include("apps.membership.urls")),
    path("api/v1/admin/", include("apps.verification.urls")),
    path("api/v1/admin/", include("apps.admin_ops.urls")),
    path("api/v1/platform/", include("apps.core_app.urls")),
    path("api/v1/account/", include("apps.identity.account_urls")),
    path("api/v1/notifications/", include("apps.notifications.urls")),
    path("api/v1/reference/", include("apps.references.urls")),
    path("api/v1/files/", include("apps.files.urls")),
    path("api/v1/students/", include("apps.students.urls")),
    path("api/v1/teacher/", include("apps.teachers.urls")),
    path("api/v1/", include("apps.discovery.urls")),
    path("api/v1/", include("apps.library.urls")),
    path("api/v1/attendance/", include("apps.attendance.urls")),
    path("api/v1/tenant/attendance/", include("apps.attendance.urls")),
    path("api/v1/portfolio/", include("apps.portfolio.urls")),
    path("api/v1/finance/", include("apps.finance.urls")),
    path("api/v1/fees/", include("apps.fees.urls")),
    path("api/v1/tenant/fees/", include("apps.fees.urls")),
    path("api/v1/", include("apps.examinations.urls")),
    path("api/v1/", include("apps.complaints.urls")),
    path("api/v1/", include("apps.announcements.urls")),
    path("api/v1/", include("apps.subscriptions.urls")),
    path("api/v1/", include("apps.guardian_comm.urls")),
]
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
