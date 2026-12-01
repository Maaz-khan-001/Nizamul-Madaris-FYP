from django.utils import timezone
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly
from apps.common.access.engine import AccessGate
from apps.common.pagination import paginated_list
from apps.common.resolve import get_own
from apps.common.responses import success_response
from apps.notifications.models import Notification
from apps.notifications.serializers import NotificationPreferenceUpdateSerializer, NotificationSerializer
from apps.notifications.services import NotificationPreferenceService


class NotificationListView(APIView):

    access = OwnRecordsOnly("the caller's own inbox: the queryset filters user=request.user", action_group="read")
    permission_classes = [AccessGate]

    def get(self, request: Request):
        queryset = Notification.objects.filter(user=request.user)
        unread_only = str(request.query_params.get("unread_only", "")).lower()
        if unread_only in {"1", "true", "yes"}:
            queryset = queryset.filter(read_at__isnull=True)
        event_type = request.query_params.get("type")
        if event_type:
            queryset = queryset.filter(event_type=event_type)
        queryset = queryset.order_by("-is_critical", "-created_at")
        return paginated_list(request, queryset, serializer_class=NotificationSerializer)


class NotificationReadView(APIView):

    access = {"PATCH": OwnRecordsOnly("the caller's own notification (get_own: another account's id is a 404)", action_group="support")}
    permission_classes = [AccessGate]

    def patch(self, request: Request, notification_id):
        notification = get_own(Notification, request.user, notification_id)
        if notification.read_at is None:
            notification.read_at = timezone.now()
            notification.save(update_fields=["read_at"])
        return success_response(data={"id": str(notification.id), "read_at": notification.read_at})


class NotificationReadAllView(APIView):

    access = {"PATCH": OwnRecordsOnly("marks only the caller's own notifications read (update filters user=request.user)", action_group="support")}
    permission_classes = [AccessGate]

    def patch(self, request: Request):
        read_at = timezone.now()
        updated = Notification.objects.filter(user=request.user, read_at__isnull=True).update(read_at=read_at)
        return success_response(data={"updated": updated, "read_at": read_at})


class NotificationPreferenceView(APIView):

    access = {
        "GET": OwnRecordsOnly("the caller's own notification preferences (get_or_create_for(request.user))", action_group="read"),
        "PATCH": OwnRecordsOnly("the caller's own notification preferences", action_group="support"),
    }
    permission_classes = [AccessGate]

    def get(self, request: Request):
        pref = NotificationPreferenceService.get_or_create_for(request.user)
        return success_response(
            data=NotificationPreferenceService.serialize(pref),
        )

    def patch(self, request: Request):
        serializer = NotificationPreferenceUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        pref = NotificationPreferenceService.update(
            request.user,
            serializer.validated_data,
        )
        return success_response(
            data=NotificationPreferenceService.serialize(pref),
        )
