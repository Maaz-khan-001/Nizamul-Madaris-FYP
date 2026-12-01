from rest_framework import status
from rest_framework.exceptions import NotFound, PermissionDenied
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.views import APIView

from apps.announcements.models import PlatformAnnouncement, TenantEvent
from apps.announcements.serializers import (
    EventInteractionSerializer,
    PlatformAnnouncementCreateSerializer,
    PlatformAnnouncementSerializer,
    PlatformAnnouncementUpdateSerializer,
    TenantEventSerializer,
    TenantEventWriteSerializer,
)
from apps.announcements.services import PlatformAnnouncementService, TenantEventService
from apps.common.pagination import StandardPagination
from apps.common.responses import error_response, success_response
from apps.common.pagination import paginated_list


def _is_super_admin(user) -> bool:
    return bool(
        user
        and user.is_authenticated
        and user.platform_role_assignments.filter(
            platform_role__code="super_admin",
            revoked_at__isnull=True,
        ).exists()
    )


class TenantEventListCreateView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        queryset = TenantEvent.objects.none()
        return paginated_list(request, queryset, serializer_class=TenantEventSerializer)

    def post(self, request):
        serializer = TenantEventWriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TenantEventDetailView(APIView):
    permission_classes = [AllowAny]

    def _get_event(self, request, event_id):
        return None

    def get(self, request, event_id):
        event = self._get_event(request, event_id)
        event.interaction_counts = TenantEventService.interaction_counts([event.id])[event.id]
        return success_response(TenantEventSerializer(event, context={"request": request}).data)

    def patch(self, request, event_id):
        serializer = TenantEventWriteSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class TenantEventInteractionView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, event_id):
        serializer = EventInteractionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class PlatformAnnouncementListCreateView(APIView):
    permission_classes = [IsAuthenticated]

    def _check_permission(self, request):
        if not _is_super_admin(request.user):
            raise PermissionDenied("Only super_admin can manage platform announcements.")

    def get(self, request):
        self._check_permission(request)
        queryset = PlatformAnnouncement.objects.all()
        requested_status = request.query_params.get("status")
        if requested_status:
            queryset = queryset.filter(status=requested_status)
        pager = StandardPagination.from_request(request)
        return pager.response(PlatformAnnouncementSerializer(pager.slice(queryset), many=True).data)

    def post(self, request):
        serializer = PlatformAnnouncementCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class PlatformAnnouncementDetailView(APIView):
    permission_classes = [IsAuthenticated]

    def _get(self, request, announcement_id):
        if not _is_super_admin(request.user):
            raise PermissionDenied("Only super_admin can manage platform announcements.")
        announcement = PlatformAnnouncement.objects.filter(id=announcement_id).first()
        if announcement is None:
            raise NotFound("Announcement not found.")
        return announcement

    def patch(self, request, announcement_id):
        serializer = PlatformAnnouncementUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request, announcement_id):
        announcement = self._get(request, announcement_id)
        try:
            PlatformAnnouncementService.cancel(announcement=announcement, actor=request.user, request=request)
        except RuntimeError as exc:
            return error_response("announcement_already_sent", str(exc), status.HTTP_409_CONFLICT)
        return success_response(PlatformAnnouncementSerializer(announcement).data, message="Announcement cancelled.")
