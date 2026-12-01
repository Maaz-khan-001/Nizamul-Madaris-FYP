import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../../tenant/data/models/module2_dto.dart' show StaffAppointmentDto;
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../../data/models/finance_dto.dart';
import '../../data/repositories/finance_repository.dart';

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  final api = ref.watch(apiClientProvider);
  return FinanceRepository(api: api, storage: ref.watch(secureStorageProvider));
});

final financeStaffListProvider =
    FutureProvider.autoDispose<List<StaffAppointmentDto>>((ref) async {
      final paged = await ref.watch(staffListProvider.future);
      return paged.items;
    });

@immutable
class FinanceDashboardQuery {
  const FinanceDashboardQuery({this.period = 'this_month', this.trackType});

  final String period;
  final String? trackType;

  @override
  bool operator ==(Object other) =>
      other is FinanceDashboardQuery &&
      other.period == period &&
      other.trackType == trackType;

  @override
  int get hashCode => Object.hash(period, trackType);
}

final financeDashboardProvider = FutureProvider.autoDispose
    .family<FinanceDashboardDto, FinanceDashboardQuery>((ref, query) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getDashboardMetrics(
        period: query.period,
        trackType: query.trackType,
      );
    });

final financeIncomeSummaryProvider = FutureProvider.autoDispose
    .family<FinanceIncomeSummaryDto, FinanceDashboardQuery>((ref, query) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getIncomeSummary(
        period: query.period,
        trackType: query.trackType,
      );
    });

final financeCategoriesProvider = FutureProvider.autoDispose
    .family<List<FinanceCategoryDto>, String?>((ref, kind) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getCategories(kind: kind);
    });

@immutable
class FinanceIncomeFilter {
  const FinanceIncomeFilter({
    this.categoryId,
    this.dateFrom,
    this.dateTo,
    this.search,
    this.status,
    this.trackType,
    this.source,
  });

  final String? categoryId;
  final String? dateFrom;
  final String? dateTo;
  final String? search;
  final String? status;
  final String? trackType;

  final String? source;

  @override
  bool operator ==(Object other) {
    return false;
  }

  @override
  int get hashCode {
    return 0;
  }
}

final financeIncomeListProvider = FutureProvider.autoDispose
    .family<List<FinanceIncomeRecordDto>, FinanceIncomeFilter>((
      ref,
      filter,
    ) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getIncomeRecords(
        categoryId: filter.categoryId,
        dateFrom: filter.dateFrom,
        dateTo: filter.dateTo,
        search: filter.search,
        status: filter.status,
        trackType: filter.trackType,
        source: filter.source,
      );
    });

@immutable
class FinanceExpenseFilter {
  const FinanceExpenseFilter({
    this.categoryId,
    this.dateFrom,
    this.dateTo,
    this.search,
    this.status,
    this.trackType,
  });

  final String? categoryId;
  final String? dateFrom;
  final String? dateTo;
  final String? search;
  final String? status;
  final String? trackType;

  @override
  bool operator ==(Object other) {
    return false;
  }

  @override
  int get hashCode =>
      Object.hash(categoryId, dateFrom, dateTo, search, status, trackType);
}

final financeExpenseListProvider = FutureProvider.autoDispose
    .family<List<FinanceExpenseRecordDto>, FinanceExpenseFilter>((
      ref,
      filter,
    ) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getExpenseRecords(
        categoryId: filter.categoryId,
        dateFrom: filter.dateFrom,
        dateTo: filter.dateTo,
        search: filter.search,
        status: filter.status,
        trackType: filter.trackType,
      );
    });

@immutable
class FinanceDonorFilter {
  const FinanceDonorFilter({this.donationType, this.isRecurring, this.search});

  final String? donationType;
  final bool? isRecurring;
  final String? search;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinanceDonorFilter &&
          runtimeType == other.runtimeType &&
          donationType == other.donationType &&
          isRecurring == other.isRecurring &&
          search == other.search;

  @override
  int get hashCode => Object.hash(donationType, isRecurring, search);
}

final financeDonorsListProvider = FutureProvider.autoDispose
    .family<List<FinanceDonorDto>, FinanceDonorFilter>((ref, filter) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getDonors(
        donationType: filter.donationType,
        isRecurring: filter.isRecurring,
        search: filter.search,
      );
    });

final financeDonorDetailProvider = FutureProvider.autoDispose
    .family<FinanceDonorDto, String>((ref, donorId) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getDonorDetail(donorId);
    });

@immutable
class FinanceBudgetFilter {
  const FinanceBudgetFilter({
    this.periodType = 'MONTHLY',
    this.periodLabel = '',
  });

  final String periodType;
  final String periodLabel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinanceBudgetFilter &&
          runtimeType == other.runtimeType &&
          periodType == other.periodType &&
          periodLabel == other.periodLabel;

  @override
  int get hashCode => Object.hash(periodType, periodLabel);
}

final financeBudgetsListProvider = FutureProvider.autoDispose
    .family<List<FinanceBudgetDto>, FinanceBudgetFilter>((ref, filter) async {
      final repo = ref.watch(financeRepositoryProvider);
      return repo.getBudgets(
        periodType: filter.periodType,
        periodLabel: filter.periodLabel.isEmpty ? null : filter.periodLabel,
      );
    });
