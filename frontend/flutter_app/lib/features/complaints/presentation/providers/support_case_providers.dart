import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../../tenant/data/models/module2_dto.dart' show PagedList;
import '../../data/models/support_case_dto.dart';
import '../../data/repositories/support_case_repository.dart';

final supportCaseRepositoryProvider = Provider<SupportCaseRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  return SupportCaseRepository(api: ref.watch(apiClientProvider));
});

final ownSupportCasesProvider = FutureProvider.autoDispose
    .family<PagedList<SupportCaseDto>, int>((ref, page) {
      return ref.watch(supportCaseRepositoryProvider).listOwnCases(page: page);
    });

final ownSupportCaseDetailProvider = FutureProvider.autoDispose
    .family<SupportCaseDto, String>((ref, caseId) {
      return ref.watch(supportCaseRepositoryProvider).getOwnCase(caseId);
    });

class AdminSupportCaseFilter {
  const AdminSupportCaseFilter({
    this.caseType,
    this.status,
    this.submitterType,
    this.submittedAfter,
    this.page = 1,
  });

  final String? caseType;
  final String? status;
  final String? submitterType;
  final String? submittedAfter;
  final int page;

  @override
  bool operator ==(Object other) =>
      other is AdminSupportCaseFilter &&
      caseType == other.caseType &&
      status == other.status &&
      submitterType == other.submitterType &&
      submittedAfter == other.submittedAfter &&
      page == other.page;

  @override
  int get hashCode =>
      Object.hash(caseType, status, submitterType, submittedAfter, page);
}

final adminSupportCasesProvider = FutureProvider.autoDispose
    .family<PagedList<SupportCaseDto>, AdminSupportCaseFilter>((ref, filter) {
      return ref
          .watch(supportCaseRepositoryProvider)
          .listAdminCases(
            caseType: filter.caseType,
            status: filter.status,
            submitterType: filter.submitterType,
            submittedAfter: filter.submittedAfter,
            page: filter.page,
          );
    });

final adminSupportCaseDetailProvider = FutureProvider.autoDispose
    .family<SupportCaseDto, String>((ref, caseId) {
      return ref.watch(supportCaseRepositoryProvider).getAdminCase(caseId);
    });

final adminDashboardSupportCasesProvider =
    FutureProvider.autoDispose<PagedList<SupportCaseDto>>((ref) {
      return ref
          .watch(supportCaseRepositoryProvider)
          .listAdminCases(perPage: 100);
    });
