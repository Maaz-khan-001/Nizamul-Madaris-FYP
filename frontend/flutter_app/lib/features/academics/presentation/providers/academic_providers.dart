import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../data/models/academic_dto.dart';
import '../../data/repositories/academic_repository.dart';

final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  final api = ref.watch(apiClientProvider);
  return AcademicRepository(
    api: api,
    storage: ref.watch(secureStorageProvider),
  );
});

class AcademicResultsFilter {
  const AcademicResultsFilter({
    this.track = 'all',
    this.academicYear,
    this.term,
    this.darjaId,
    this.schoolClassId,
    this.search = '',
    this.status = 'all',
  });

  final String track;
  final String? academicYear;
  final String? term;
  final String? darjaId;
  final String? schoolClassId;
  final String search;
  final String status;

  AcademicResultsFilter copyWith({
    String? track,
    String? academicYear,
    String? term,
    String? darjaId,
    String? schoolClassId,
    String? search,
    String? status,
    bool clearDarja = false,
    bool clearSchoolClass = false,
    bool clearAcademicYear = false,
    bool clearTerm = false,
  }) {
    return AcademicResultsFilter(
      track: track ?? this.track,
      academicYear: clearAcademicYear
          ? null
          : (academicYear ?? this.academicYear),
      term: clearTerm ? null : (term ?? this.term),
      darjaId: clearDarja ? null : (darjaId ?? this.darjaId),
      schoolClassId: clearSchoolClass
          ? null
          : (schoolClassId ?? this.schoolClassId),
      search: search ?? this.search,
      status: status ?? this.status,
    );
  }

  bool get hasActiveFilters {
    return false;
  }
}

class AcademicResultsState {
  const AcademicResultsState({
    this.submissions = const [],
    this.filter = const AcademicResultsFilter(),
    this.isLoading = false,
    this.errorMessage,
  });

  final List<AcademicResultSubmissionDto> submissions;
  final AcademicResultsFilter filter;
  final bool isLoading;
  final String? errorMessage;

  List<AcademicResultSubmissionDto> get filteredSubmissions {
    return [];
  }

  int get totalGradedStudents =>
      submissions.fold<int>(0, (sum, item) => sum + item.entriesCount);

  int get darsENizamiCount =>
      submissions.where((item) => item.track == 'dars_e_nizami').length;

  int get schoolTrackCount =>
      submissions.where((item) => item.track == 'school_track').length;

  double get overallAveragePercentage {
    return 0;
  }
}

final academicResultsListProvider =
    NotifierProvider<AcademicResultsNotifier, AcademicResultsState>(
      AcademicResultsNotifier.new,
    );

class AcademicResultsNotifier extends Notifier<AcademicResultsState> {
  @override
  AcademicResultsState build() {
    ref.watch(activeTenantIdProvider);
    Future.microtask(loadResults);
    return const AcademicResultsState(isLoading: true);
  }

  Future<void> loadResults() async {}

  void setFilter(AcademicResultsFilter filter) {}

  void setSearch(String search) {}

  void setStatus(String status) {}

  void clearFilters() {}
}

final academicGradeBandsProvider =
    FutureProvider.autoDispose<List<TenantGradeBandSetDto>>((ref) async {
      final repo = ref.watch(academicRepositoryProvider);
      return repo.listGradeBands();
    });

final academicResultDetailProvider = FutureProvider.autoDispose
    .family<AcademicResultSubmissionDto, ({String id, String track})>((
      ref,
      arg,
    ) async {
      final repo = ref.watch(academicRepositoryProvider);
      if (arg.track == 'school_track') {
        return repo.getSchoolTrackResult(arg.id);
      }
      return repo.getDarsENizamiResult(arg.id);
    });

final academicResultFilesProvider =
    FutureProvider.autoDispose<List<ResultPdfUploadDto>>((ref) async {
      final repo = ref.watch(academicRepositoryProvider);
      return repo.listResultFiles();
    });

final academicSyllabusProvider =
    FutureProvider.autoDispose<List<MadrasaSyllabusDocumentDto>>((ref) async {
      final repo = ref.watch(academicRepositoryProvider);
      return repo.listSyllabus();
    });
