import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../providers/app_providers.dart';
import '../../data/models/registration_case_dto.dart';
import '../../data/models/admin_moderation_dto.dart';
import '../../data/repositories/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(api: ref.watch(apiClientProvider));
});

class RegistrationListFilter {
  const RegistrationListFilter({this.status, this.page = 1, this.perPage = 20});

  final ReviewCaseStatus? status;
  final int page;
  final int perPage;

  RegistrationListFilter copyWith({
    ReviewCaseStatus? status,
    bool clearStatus = false,
    int? page,
    int? perPage,
  }) {
    return RegistrationListFilter(
      status: clearStatus ? null : (status ?? this.status),
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }
}

final registrationListFilterProvider =
    NotifierProvider<RegistrationListFilterNotifier, RegistrationListFilter>(
      RegistrationListFilterNotifier.new,
    );

class RegistrationListFilterNotifier extends Notifier<RegistrationListFilter> {
  @override
  RegistrationListFilter build() => const RegistrationListFilter();

  void setStatus(ReviewCaseStatus? status) =>
      state = RegistrationListFilter(status: status, page: 1);

  void nextPage() => state = state.copyWith(page: state.page + 1);

  void previousPage() =>
      state = state.copyWith(page: state.page <= 1 ? 1 : state.page - 1);

  void resetPage() => state = state.copyWith(page: 1);
}

final registrationListProvider =
    AsyncNotifierProvider<RegistrationListNotifier, List<RegistrationCaseDto>>(
      RegistrationListNotifier.new,
    );

final registrationDetailProvider = FutureProvider.autoDispose
    .family<RegistrationCaseDto, String>((ref, caseId) async {
      final repo = ref.read(adminRepositoryProvider);
      try {
        return await repo.getRegistration(caseId);
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });

class RegistrationListNotifier
    extends AsyncNotifier<List<RegistrationCaseDto>> {
  AdminRepository get _repo => ref.read(adminRepositoryProvider);

  @override
  Future<List<RegistrationCaseDto>> build() async {
    final filter = ref.watch(registrationListFilterProvider);
    try {
      return await _repo.listRegistrations(
        status: filter.status?.value,
        page: filter.page,
        perPage: filter.perPage,
      );
    } on ApiException catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> decide(String caseId, RegistrationDecisionRequest req) async {}

  Future<void> bulkReject(BulkRejectRequest req) async {}
}

final adminCredentialListProvider =
    AsyncNotifierProvider<
      AdminCredentialListNotifier,
      List<AdminCredentialDto>
    >(AdminCredentialListNotifier.new);

class AdminCredentialListNotifier
    extends AsyncNotifier<List<AdminCredentialDto>> {
  AdminRepository get _repository => ref.read(adminRepositoryProvider);

  @override
  Future<List<AdminCredentialDto>> build() =>
      _repository.listCredentials(perPage: 100);

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> decide(
    String credentialId,
    CredentialDecisionRequest request,
  ) async {
    await _repository.decideCredential(credentialId, request);
    state = state.whenData(
      (items) => items.where((item) => item.id != credentialId).toList(),
    );
  }
}

final adminCredentialDetailProvider = FutureProvider.autoDispose
    .family<AdminCredentialDto, String>((ref, credentialId) async {
      final cached = ref.watch(adminCredentialListProvider).asData?.value;
      for (final item in cached ?? const <AdminCredentialDto>[]) {
        if (item.id == credentialId) {
          return item;
        }
      }
      final items = await ref
          .read(adminRepositoryProvider)
          .listCredentials(perPage: 100);
      return items.firstWhere(
        (item) => item.id == credentialId,
        orElse: () => throw const NotFoundException(
          code: 'NOT_FOUND',
          message: 'Credential not found.',
        ),
      );
    });

final adminContentReportListProvider =
    AsyncNotifierProvider<
      AdminContentReportListNotifier,
      List<ContentReportDto>
    >(AdminContentReportListNotifier.new);

class AdminContentReportListNotifier
    extends AsyncNotifier<List<ContentReportDto>> {
  AdminRepository get _repository => ref.read(adminRepositoryProvider);

  @override
  Future<List<ContentReportDto>> build() =>
      _repository.listContentReports(perPage: 100);

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> decide(
    String caseId,
    ContentModerationDecisionRequest request,
  ) async {
    await _repository.decideContentReport(caseId, request);
    ref.invalidate(adminPlatformAnalyticsProvider);
    state = state.whenData(
      (items) => items.where((item) => item.id != caseId).toList(),
    );
  }
}

final adminPlatformAnalyticsProvider =
    FutureProvider.autoDispose<AdminPlatformAnalyticsDto>(
      (ref) => ref.read(adminRepositoryProvider).getPlatformAnalytics(),
    );
