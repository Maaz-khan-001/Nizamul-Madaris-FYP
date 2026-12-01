import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/reference_dto.dart';
import '../../../../providers/app_providers.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../../data/models/fee_dto.dart';
import '../../data/repositories/fee_repository.dart';

final feeRepositoryProvider = Provider<FeeRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  final api = ref.watch(apiClientProvider);
  return FeeRepository(api: api, storage: ref.watch(secureStorageProvider));
});

final feeStaffListProvider =
    FutureProvider.autoDispose<List<StaffAppointmentDto>>((ref) async {
      final paged = await ref.watch(staffListProvider.future);
      return paged.items;
    });

final feeStudentsListProvider = FutureProvider.autoDispose<List<StudentDto>>((
  ref,
) async {
  final res = await ref
      .watch(module2RepositoryProvider)
      .listStudents(perPage: 100);
  return res.items;
});

final feeStudentsByTrackProvider = FutureProvider.autoDispose
    .family<List<StudentDto>, String?>((ref, trackType) async {
      final res = await ref
          .watch(module2RepositoryProvider)
          .listStudents(trackType: trackType, perPage: 100);
      return res.items;
    });

@immutable
class FeeStudentScopeFilter {
  const FeeStudentScopeFilter.darja({required this.id})
    : schoolClassId = null,
      schoolSectionId = null;

  const FeeStudentScopeFilter.schoolClass({
    required this.id,
    this.schoolSectionId,
  }) : schoolClassId = id;

  final String id;
  final String? schoolClassId;
  final String? schoolSectionId;

  String? get darjaId => schoolClassId == null ? id : null;
  bool get isDarja => schoolClassId == null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeeStudentScopeFilter &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          schoolClassId == other.schoolClassId &&
          schoolSectionId == other.schoolSectionId;

  @override
  int get hashCode => Object.hash(id, schoolClassId, schoolSectionId);
}

final feeStudentsForScopeProvider = FutureProvider.autoDispose
    .family<List<StudentDto>, FeeStudentScopeFilter>((ref, filter) async {
      final res = await ref
          .watch(module2RepositoryProvider)
          .listStudents(
            darjaId: filter.darjaId,
            schoolClassId: filter.schoolClassId,
            schoolSectionId: filter.schoolSectionId,
            perPage: 100,
          );
      return res.items;
    });

final feeStudentsForTrackProvider = FutureProvider.autoDispose
    .family<List<StudentDto>, String>((ref, trackType) async {
      final res = await ref
          .watch(module2RepositoryProvider)
          .listStudents(trackType: trackType, perPage: 100);
      return res.items;
    });

final feeDarjaLevelsProvider =
    FutureProvider.autoDispose<List<DarjaReferenceDto>>((ref) async {
      final bundle = await ref.watch(registrationReferenceDataProvider.future);
      return bundle.darjaLevels;
    });

final feeProgrammesProvider =
    FutureProvider.autoDispose<List<ReferenceItemDto>>((ref) async {
      final bundle = await ref.watch(registrationReferenceDataProvider.future);
      return bundle.programmes;
    });

@immutable
class FeeStructureFilter {
  const FeeStructureFilter({
    this.status,
    this.search,
    this.feeType,
    this.trackType,
  });

  final String? status;
  final String? search;
  final String? feeType;
  final String? trackType;

  @override
  bool operator ==(Object other) {
    return false;
  }

  @override
  int get hashCode => Object.hash(status, search, feeType, trackType);
}

final feeStructuresProvider = FutureProvider.autoDispose
    .family<List<FeeStructureDto>, FeeStructureFilter>((ref, filter) async {
      final repo = ref.watch(feeRepositoryProvider);
      return repo.getFeeStructures(
        status: filter.status,
        search: filter.search,
        feeType: filter.feeType,
        trackType: filter.trackType,
      );
    });

@immutable
class FeeDueFilter {
  const FeeDueFilter({this.studentId, this.status, this.dateFrom, this.dateTo});

  final String? studentId;
  final String? status;
  final String? dateFrom;
  final String? dateTo;

  @override
  bool operator ==(Object other) {
    return false;
  }

  @override
  int get hashCode => Object.hash(studentId, status, dateFrom, dateTo);
}

final feeDueRecordsProvider = FutureProvider.autoDispose
    .family<List<FeeDueRecordDto>, FeeDueFilter>((ref, filter) async {
      final repo = ref.watch(feeRepositoryProvider);
      return repo.getDueRecords(
        studentId: filter.studentId,
        status: filter.status,
        dateFrom: filter.dateFrom,
        dateTo: filter.dateTo,
      );
    });

@immutable
class FeeDiscountFilter {
  const FeeDiscountFilter({this.studentId, this.discountType, this.status});

  final String? studentId;
  final String? discountType;
  final String? status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeeDiscountFilter &&
          runtimeType == other.runtimeType &&
          studentId == other.studentId &&
          discountType == other.discountType &&
          status == other.status;

  @override
  int get hashCode => Object.hash(studentId, discountType, status);
}

final feeDiscountsProvider = FutureProvider.autoDispose
    .family<List<FeeDiscountDto>, FeeDiscountFilter>((ref, filter) async {
      final repo = ref.watch(feeRepositoryProvider);
      return repo.getDiscounts(
        studentId: filter.studentId,
        discountType: filter.discountType,
        status: filter.status,
      );
    });

final feeAnalyticsProvider = FutureProvider.autoDispose
    .family<FeeAnalyticsDto, ({String period, String? track})>((
      ref,
      key,
    ) async {
      final repo = ref.watch(feeRepositoryProvider);
      return repo.getFeeAnalytics(period: key.period, trackType: key.track);
    });
