import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/reference_dto.dart';
import '../../../../providers/app_providers.dart';
import '../../../tenant/data/models/module2_dto.dart'
    show PagedList, SchoolClassDto;
import '../../../tenant/data/repositories/module2_repository.dart';
import '../../data/models/exam_dto.dart';
import '../../data/repositories/examination_repository.dart';

final examinationRepositoryProvider = Provider<ExaminationRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  return ExaminationRepository(
    api: ref.watch(apiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

class ExaminationListFilter {
  const ExaminationListFilter({
    this.status,
    this.trackType,
    this.sessionLabel,
    this.page = 1,
  });

  final String? status;
  final String? trackType;
  final String? sessionLabel;
  final int page;

  @override
  bool operator ==(Object other) =>
      other is ExaminationListFilter &&
      status == other.status &&
      trackType == other.trackType &&
      sessionLabel == other.sessionLabel &&
      page == other.page;

  @override
  int get hashCode => Object.hash(status, trackType, sessionLabel, page);
}

final examinationsListProvider = FutureProvider.autoDispose
    .family<PagedList<ExamDto>, ExaminationListFilter>((ref, filter) {
      return ref
          .watch(examinationRepositoryProvider)
          .listExams(
            status: filter.status,
            trackType: filter.trackType,
            sessionLabel: filter.sessionLabel,
            page: filter.page,
          );
    });

final examinationDetailProvider = FutureProvider.autoDispose
    .family<ExamDto, String>((ref, examId) {
      return ref.watch(examinationRepositoryProvider).getExam(examId);
    });

final examinationDarjaLevelsProvider =
    FutureProvider.autoDispose<List<DarjaReferenceDto>>((ref) {
      return ref.watch(referenceRepositoryProvider).fetchDarjaLevels();
    });

final examinationSchoolClassesProvider =
    FutureProvider.autoDispose<List<SchoolClassDto>>((ref) {
      return Module2Repository(
        api: ref.watch(apiClientProvider),
      ).listSchoolClasses();
    });
