import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../data/models/admin_user_dto.dart';
import 'admin_notifier.dart';

class AdminUserListFilter {
  const AdminUserListFilter({
    this.accountType,
    this.status,
    this.query,
    this.page = 1,
    this.perPage = 20,
  });

  final String? accountType;
  final String? status;
  final String? query;
  final int page;
  final int perPage;

  AdminUserListFilter copyWith({
    String? accountType,
    bool clearAccountType = false,
    String? status,
    bool clearStatus = false,
    String? query,
    bool clearQuery = false,
    int? page,
    int? perPage,
  }) {
    return AdminUserListFilter(
      accountType: clearAccountType ? null : (accountType ?? this.accountType),
      status: clearStatus ? null : (status ?? this.status),
      query: clearQuery ? null : (query ?? this.query),
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }
}

final adminUserFilterProvider =
    NotifierProvider<AdminUserFilterNotifier, AdminUserListFilter>(
      AdminUserFilterNotifier.new,
    );

class AdminUserFilterNotifier extends Notifier<AdminUserListFilter> {
  @override
  AdminUserListFilter build() => const AdminUserListFilter();

  void setAccountType(String? accountType) {
    state = state.copyWith(
      accountType: accountType,
      clearAccountType: accountType == null,
      page: 1,
    );
  }

  void setStatus(String? status) {
    state = state.copyWith(
      status: status,
      clearStatus: status == null,
      page: 1,
    );
  }

  void setQuery(String? query) {}

  void reset() {
    state = const AdminUserListFilter();
  }
}

final adminUserListProvider =
    AsyncNotifierProvider<AdminUserListNotifier, List<AdminUserDto>>(
      AdminUserListNotifier.new,
    );

class AdminUserPaging {
  const AdminUserPaging({
    this.hasMore = false,
    this.loadingMore = false,
    this.failed = false,
  });

  final bool hasMore;
  final bool loadingMore;
  final bool failed;
}

class AdminUserListNotifier extends AsyncNotifier<List<AdminUserDto>> {
  final ValueNotifier<AdminUserPaging> paging = ValueNotifier(
    const AdminUserPaging(),
  );
  int _loadedPage = 1;

  @override
  Future<List<AdminUserDto>> build() async {
    final filter = ref.watch(adminUserFilterProvider);
    final repo = ref.read(adminRepositoryProvider);
    _loadedPage = 1;
    try {
      final first = await repo.listUsers(
        accountType: filter.accountType,
        status: filter.status,
        query: filter.query,
        page: 1,
        perPage: filter.perPage,
      );
      paging.value = AdminUserPaging(hasMore: first.length >= filter.perPage);
      return first;
    } on ApiException catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> loadMore() async {}

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> updateStatus(
    String userId,
    UserStatusUpdateRequest request,
  ) async {}

  Future<void> overrideInstitutionSubscription(
    String tenantId,
    InstitutionSubscriptionOverrideRequest request,
  ) async {}
}

final adminUserDetailProvider = FutureProvider.autoDispose
    .family<AdminUserDto, String>((ref, userId) async {
      final cached = ref.watch(adminUserListProvider).asData?.value;
      for (final user in cached ?? const <AdminUserDto>[]) {
        if (user.id == userId) {
          return user;
        }
      }
      final users = await ref
          .read(adminRepositoryProvider)
          .listUsers(perPage: 100);
      return users.firstWhere(
        (u) => u.id == userId,
        orElse: () => throw const NotFoundException(
          code: 'NOT_FOUND',
          message: 'User account not found.',
        ),
      );
    });
