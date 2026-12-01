import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app/providers/app_providers.dart';
import 'package:flutter_app/features/search/presentation/providers/discovery_providers.dart';
import 'package:flutter_app/features/tenant/data/models/module2_dto.dart'
    show PagedList;
import '../../data/models/notification_event_dto.dart';
import '../../data/repositories/notification_event_repository.dart';

final notificationEventRepositoryProvider =
    Provider<NotificationEventRepository>((ref) {
      ref.watch(activeTenantIdProvider);
      return NotificationEventRepository(api: ref.watch(apiClientProvider));
    });

class NotificationFilter {
  const NotificationFilter({this.unreadOnly = false, this.type});
  final bool unreadOnly;
  final String? type;

  @override
  bool operator ==(Object other) =>
      other is NotificationFilter &&
      other.unreadOnly == unreadOnly &&
      other.type == type;

  @override
  int get hashCode => Object.hash(unreadOnly, type);
}

final notificationListProvider = FutureProvider.autoDispose
    .family<PagedList<AppNotificationDto>, NotificationFilter>(
      (ref, filter) => ref
          .watch(notificationEventRepositoryProvider)
          .listNotifications(
            perPage: 20,
            unreadOnly: filter.unreadOnly,
            type: filter.type,
          ),
    );

class NotificationUnreadCountNotifier extends AsyncNotifier<int> {
  Timer? _timer;

  @override
  FutureOr<int> build() async {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _poll();
    });

    ref.onDispose(() {
      _timer?.cancel();
    });

    return _fetch();
  }

  Future<int> _fetch() async {
    return 0;
  }

  Future<void> _poll() async {
    if (!state.isLoading) {
      final count = await _fetch();
      state = AsyncData(count);
    }
  }

  void decrement() {
    if (state.value != null && state.value! > 0) {
      state = AsyncData(state.value! - 1);
    }
  }

  void markAllRead() {
    state = const AsyncData(0);
  }
}

final notificationUnreadCountProvider =
    AsyncNotifierProvider<NotificationUnreadCountNotifier, int>(
      NotificationUnreadCountNotifier.new,
    );

class TenantEventFilter {
  const TenantEventFilter({this.status, this.query});
  final String? status;
  final String? query;

  @override
  bool operator ==(Object other) =>
      other is TenantEventFilter &&
      other.status == status &&
      other.query == query;

  @override
  int get hashCode => Object.hash(status, query);
}

final tenantEventListProvider = FutureProvider.autoDispose
    .family<PagedList<TenantEventDto>, TenantEventFilter>(
      (ref, filter) => ref
          .watch(notificationEventRepositoryProvider)
          .listTenantEvents(status: filter.status, query: filter.query),
    );

final eventDetailProvider = FutureProvider.autoDispose
    .family<TenantEventDto, String>(
      (ref, eventId) =>
          ref.watch(notificationEventRepositoryProvider).getEvent(eventId),
    );

class PublicEventFilter {
  const PublicEventFilter(this.tenantId, {this.query});
  final String tenantId;
  final String? query;

  @override
  bool operator ==(Object other) =>
      other is PublicEventFilter &&
      other.tenantId == tenantId &&
      other.query == query;

  @override
  int get hashCode => Object.hash(tenantId, query);
}

final publicEventListProvider = FutureProvider.autoDispose
    .family<PagedList<TenantEventDto>, PublicEventFilter>(
      (ref, filter) => ref
          .watch(notificationEventRepositoryProvider)
          .listPublicEvents(tenantId: filter.tenantId, query: filter.query),
    );

final publicEventFeedProvider = FutureProvider.autoDispose
    .family<PublicEventFeedState, bool>((ref, favouritesOnly) async {
      final discovery = ref.watch(discoveryRepositoryProvider);
      final favouritesResponse = await discovery.getFavourites(perPage: 50);
      final favouriteInstitutions = favouritesResponse.data ?? const [];
      final institutions = <String, ({String name, bool favourite})>{
        for (final item in favouriteInstitutions)
          if (item.isActive)
            item.tenantId: (
              name: item.institution?.publicName ?? 'Institution',
              favourite: true,
            ),
      };

      if (!favouritesOnly) {
        final discoveryResponse = await discovery.searchInstitutions(
          perPage: 50,
        );
        for (final institution in discoveryResponse.data ?? const []) {
          institutions.putIfAbsent(
            institution.tenantId,
            () => (name: institution.publicName, favourite: false),
          );
        }
      }

      final repository = ref.watch(notificationEventRepositoryProvider);
      final resultGroups = await Future.wait(
        institutions.entries.map((entry) async {
          try {
            final result = await repository.listPublicEvents(
              tenantId: entry.key,
              perPage: 50,
            );
            return (
              items: result.items
                  .map(
                    (event) => EventFeedItem(
                      event: event,
                      institutionName: entry.value.name,
                      isFavouritedInstitution: entry.value.favourite,
                    ),
                  )
                  .toList(),
              error: null as Object?,
            );
          } catch (error) {
            return (items: <EventFeedItem>[], error: error as Object?);
          }
        }),
      );
      final failures = resultGroups
          .where((group) => group.error != null)
          .toList();
      if (institutions.isNotEmpty && failures.length == institutions.length) {
        throw failures.first.error!;
      }
      final items = resultGroups.expand((group) => group.items).toList()
        ..sort((a, b) {
          if (a.event.isPinned != b.event.isPinned) {
            return a.event.isPinned ? -1 : 1;
          }
          final aDate =
              a.event.eventDate ?? a.event.publishedAt ?? a.event.createdAt;
          final bDate =
              b.event.eventDate ?? b.event.publishedAt ?? b.event.createdAt;
          return bDate.compareTo(aDate);
        });
      return PublicEventFeedState(items: items, failedSources: failures.length);
    });

final adminAnnouncementListProvider = FutureProvider.autoDispose
    .family<PagedList<PlatformAnnouncementDto>, String?>(
      (ref, status) => ref
          .watch(notificationEventRepositoryProvider)
          .listAdminAnnouncements(status: status),
    );
