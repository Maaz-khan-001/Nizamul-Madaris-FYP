import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/api_client.dart';
import 'package:flutter_app/features/tenant/data/models/module2_dto.dart'
    show PagedList;
import '../models/notification_event_dto.dart';

class NotificationEventRepository {
  const NotificationEventRepository({required this.api});

  final ApiClient api;

  Future<PagedList<AppNotificationDto>> listNotifications({
    int page = 1,
    int perPage = 50,
    bool unreadOnly = false,
    String? type,
  }) async {
    return const PagedList<AppNotificationDto>(items: [], meta: null);
  }

  Future<void> markNotificationRead(String notificationId) async {
    await api.patch<Map<String, dynamic>>(
      ApiEndpoints.notificationRead(notificationId),
      data: const {},
      fromData: _map,
    );
  }

  Future<int> markAllNotificationsRead() async {
    return 0;
  }

  Future<PagedList<TenantEventDto>> listTenantEvents({
    int page = 1,
    int perPage = 20,
    String? status,
    String? query,
  }) async {
    return const PagedList<TenantEventDto>(items: [], meta: null);
  }

  Future<PagedList<TenantEventDto>> listPublicEvents({
    required String tenantId,
    int page = 1,
    int perPage = 20,
    String? query,
  }) async {
    return const PagedList<TenantEventDto>(items: [], meta: null);
  }

  Future<TenantEventDto> getEvent(String eventId) async {
    return TenantEventDto.fromJson(const <String, dynamic>{});
  }

  Future<TenantEventDto> createEvent(Map<String, dynamic> data) async {
    return TenantEventDto.fromJson(const <String, dynamic>{});
  }

  Future<TenantEventDto> updateEvent(
    String eventId,
    Map<String, dynamic> data,
  ) async {
    return TenantEventDto.fromJson(const <String, dynamic>{});
  }

  Future<void> interactWithEvent(
    String eventId,
    String interactionType, {
    String? reason,
  }) async {}

  Future<PagedList<PlatformAnnouncementDto>> listAdminAnnouncements({
    int page = 1,
    int perPage = 20,
    String? status,
  }) async {
    return const PagedList<PlatformAnnouncementDto>(items: [], meta: null);
  }

  Future<Map<String, dynamic>> createAdminAnnouncement(
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<PlatformAnnouncementDto> updateAdminAnnouncement(
    String announcementId,
    Map<String, dynamic> data,
  ) async {
    return PlatformAnnouncementDto.fromJson(const <String, dynamic>{});
  }

  Future<void> cancelAdminAnnouncement(String announcementId) async {
    await api.delete<void>(
      ApiEndpoints.adminAnnouncementDetail(announcementId),
      fromData: (_) {},
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      Map<String, dynamic>.from(value as Map? ?? const {});
}
