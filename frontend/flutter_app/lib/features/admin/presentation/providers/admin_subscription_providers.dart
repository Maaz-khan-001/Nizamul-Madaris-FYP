import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/admin_subscription_dto.dart';
import 'admin_notifier.dart';

class AdminSubscriptionFilter {
  const AdminSubscriptionFilter({
    this.status,
    this.searchQuery = '',
    this.page = 1,
  });

  final String? status;
  final String searchQuery;
  final int page;

  AdminSubscriptionFilter copyWith({
    String? status,
    bool clearStatus = false,
    String? searchQuery,
    int? page,
  }) {
    return AdminSubscriptionFilter(
      status: clearStatus ? null : (status ?? this.status),
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
    );
  }
}

class AdminSubscriptionFilterNotifier
    extends Notifier<AdminSubscriptionFilter> {
  @override
  AdminSubscriptionFilter build() => const AdminSubscriptionFilter();

  void update(AdminSubscriptionFilter Function(AdminSubscriptionFilter) cb) {
    state = cb(state);
  }
}

final adminSubscriptionFilterProvider =
    NotifierProvider<AdminSubscriptionFilterNotifier, AdminSubscriptionFilter>(
      AdminSubscriptionFilterNotifier.new,
    );

class AdminSubscriptionListNotifier
    extends AsyncNotifier<List<AdminSubscriptionDto>> {
  @override
  Future<List<AdminSubscriptionDto>> build() async {
    final filter = ref.watch(adminSubscriptionFilterProvider);
    final repo = ref.read(adminRepositoryProvider);
    return await repo.listSubscriptions(
      status: filter.status,
      query: filter.searchQuery,
      page: filter.page,
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> loadSubscriptions() async {
    await refresh();
  }

  Future<void> applyAction(
    String id, {
    required String action,
    required String reason,
    DateTime? newPeriodEnd,
  }) async {}
}

final adminSubscriptionListProvider =
    AsyncNotifierProvider<
      AdminSubscriptionListNotifier,
      List<AdminSubscriptionDto>
    >(AdminSubscriptionListNotifier.new);

final adminDashboardSubscriptionsProvider =
    FutureProvider.autoDispose<List<AdminSubscriptionDto>>((ref) {
      return ref.watch(adminRepositoryProvider).listSubscriptions(perPage: 100);
    });

final adminBillingSnapshotProvider = FutureProvider.autoDispose
    .family<AdminBillingSnapshotDto, String>((ref, snapshotId) async {
      final repo = ref.watch(adminRepositoryProvider);
      return await repo.getBillingSnapshot(snapshotId);
    });

class AdminAuditLogFilter {
  const AdminAuditLogFilter({
    this.category,
    this.searchQuery = '',
    this.page = 1,
  });

  final String? category;
  final String searchQuery;
  final int page;

  AdminAuditLogFilter copyWith({
    String? category,
    bool clearCategory = false,
    String? searchQuery,
    int? page,
  }) {
    return AdminAuditLogFilter(
      category: clearCategory ? null : (category ?? this.category),
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
    );
  }
}

class AdminAuditLogFilterNotifier extends Notifier<AdminAuditLogFilter> {
  @override
  AdminAuditLogFilter build() => const AdminAuditLogFilter();

  void update(AdminAuditLogFilter Function(AdminAuditLogFilter) cb) {
    state = cb(state);
  }
}

final adminAuditLogFilterProvider =
    NotifierProvider<AdminAuditLogFilterNotifier, AdminAuditLogFilter>(
      AdminAuditLogFilterNotifier.new,
    );

class AdminAuditLogListNotifier extends AsyncNotifier<List<AdminAuditLogDto>> {
  @override
  Future<List<AdminAuditLogDto>> build() async {
    final filter = ref.watch(adminAuditLogFilterProvider);
    final repo = ref.read(adminRepositoryProvider);
    final logs = await repo.listAuditLogs(
      category: filter.category == 'last_24h' ? null : filter.category,
      query: filter.searchQuery,
      page: filter.page,
    );
    if (filter.category == 'last_24h') {
      final cutoff = DateTime.now().subtract(const Duration(hours: 24));
      return logs
          .where((l) => l.timestamp == null || l.timestamp!.isAfter(cutoff))
          .toList();
    }
    return logs;
  }

  Future<void> loadAuditLogs() async {
    ref.invalidateSelf();
    await future;
  }
}

final adminAuditLogListProvider =
    AsyncNotifierProvider<AdminAuditLogListNotifier, List<AdminAuditLogDto>>(
      AdminAuditLogListNotifier.new,
    );
