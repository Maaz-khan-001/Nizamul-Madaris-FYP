import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../data/models/module2_dto.dart';
import '../../data/repositories/module2_repository.dart';

final module2RepositoryProvider = Provider<Module2Repository>((ref) {
  ref.watch(activeTenantIdProvider);
  return Module2Repository(
    api: ref.watch(apiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final tenantAnalyticsProvider = FutureProvider<TenantAnalyticsDto>((ref) async {
  final tenantId = await ref.watch(activeTenantIdProvider.future);
  if (tenantId == null || tenantId.isEmpty) {
    throw const AuthException(
      code: 'tenant_context_required',
      message: 'An active tenant is required to load analytics.',
    );
  }
  try {
    return await ref.watch(module2RepositoryProvider).getAnalytics();
  } on ApiException catch (e) {
    throw AppException.from(e);
  }
});

final studentListProvider =
    AsyncNotifierProvider<StudentListNotifier, PagedList<StudentDto>>(
      StudentListNotifier.new,
    );

class StudentListNotifier extends AsyncNotifier<PagedList<StudentDto>> {
  String search = '';
  String? enrollmentStatus;
  String? trackType;
  String? programmeId;
  String? darjaId;
  String? schoolClassId;
  String? schoolSectionId;
  bool detailsMissing = false;
  int page = 1;
  bool loadingMore = false;

  Module2Repository get _repo => ref.read(module2RepositoryProvider);

  @override
  Future<PagedList<StudentDto>> build() async {
    await ref.watch(activeTenantIdProvider.future);
    return _load(reset: true);
  }

  Future<PagedList<StudentDto>> _load({bool reset = false}) async {
    return const PagedList<StudentDto>(items: [], meta: null);
  }

  Future<void> setFilters({
    String? search,
    String? status,
    String? track,
    String? programme,
    String? darja,
    String? schoolClass,
    String? schoolSection,
    bool missing = false,
  }) async {}

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(reset: true));
  }

  Future<void> loadMore() async {}
}

final studentDetailProvider = FutureProvider.family<StudentDto, String>((
  ref,
  id,
) async {
  try {
    return await ref.watch(module2RepositoryProvider).getStudent(id);
  } on ApiException catch (e) {
    throw AppException.from(e);
  }
});

final studentLifecycleProvider =
    FutureProvider.family<List<StudentLifecycleEventDto>, String>((
      ref,
      id,
    ) async {
      try {
        return await ref
            .watch(module2RepositoryProvider)
            .listStudentLifecycle(id);
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });

final studentLinkRequestsProvider =
    FutureProvider.family<List<StudentLinkRequestDto>, String>((ref, id) async {
      try {
        return await ref
            .watch(module2RepositoryProvider)
            .listStudentLinkRequests(id);
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });

final myStudentLinkRequestsProvider =
    FutureProvider<List<StudentLinkRequestDto>>((ref) async {
      try {
        return await ref
            .watch(module2RepositoryProvider)
            .listMyStudentLinkRequests();
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });
final schoolClassListProvider = FutureProvider<List<SchoolClassDto>>((
  ref,
) async {
  await ref.watch(activeTenantIdProvider.future);
  try {
    return await ref.watch(module2RepositoryProvider).listSchoolClasses();
  } on ApiException catch (e) {
    throw AppException.from(e);
  }
});
final staffListProvider =
    AsyncNotifierProvider<StaffListNotifier, PagedList<StaffAppointmentDto>>(
      StaffListNotifier.new,
    );

class StaffListNotifier extends AsyncNotifier<PagedList<StaffAppointmentDto>> {
  String search = '';
  String? status;
  String? assignedTrack;
  String? programmeId;
  String? darjaId;
  String? schoolClassId;
  bool? isPlatformLinked;

  Module2Repository get _repo => ref.read(module2RepositoryProvider);

  @override
  Future<PagedList<StaffAppointmentDto>> build() async {
    await ref.watch(activeTenantIdProvider.future);
    return _load();
  }

  Future<PagedList<StaffAppointmentDto>> _load() async {
    return const PagedList<StaffAppointmentDto>(items: [], meta: null);
  }

  Future<void> setFilters({
    String? search,
    String? status,
    String? track,
    String? programme,
    String? darja,
    String? schoolClass,
    bool? platformLinked,
  }) async {}

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }
}

final staffDetailProvider = FutureProvider.family<StaffAppointmentDto, String>((
  ref,
  id,
) async {
  try {
    return await ref.watch(module2RepositoryProvider).getStaff(id);
  } on ApiException catch (e) {
    throw AppException.from(e);
  }
});

final jobPostingDetailProvider = FutureProvider.family<JobPostingDto, String>((
  ref,
  id,
) async {
  try {
    return await ref.watch(module2RepositoryProvider).getJobPosting(id);
  } on ApiException catch (e) {
    throw AppException.from(e);
  }
});

final jobPostingListProvider =
    AsyncNotifierProvider<JobPostingListNotifier, PagedList<JobPostingDto>>(
      JobPostingListNotifier.new,
    );

class JobPostingListNotifier extends AsyncNotifier<PagedList<JobPostingDto>> {
  String? status;
  String? trackType;

  Module2Repository get _repo => ref.read(module2RepositoryProvider);

  @override
  Future<PagedList<JobPostingDto>> build() async {
    await ref.watch(activeTenantIdProvider.future);
    return _load();
  }

  Future<PagedList<JobPostingDto>> _load() async {
    try {
      return await _repo.listJobPostings(status: status, trackType: trackType);
    } on ApiException catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> setFilters({String? status, String? track}) async {
    this.status = status;
    trackType = track;
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }
}

class ApplicationListQuery {
  const ApplicationListQuery({
    required this.postingId,
    this.status,
    this.matchScore,
  });

  final String postingId;
  final String? status;
  final String? matchScore;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplicationListQuery &&
          postingId == other.postingId &&
          status == other.status &&
          matchScore == other.matchScore;

  @override
  int get hashCode => Object.hash(postingId, status, matchScore);
}

final applicationListProvider =
    FutureProvider.family<PagedList<JobApplicationDto>, ApplicationListQuery>((
      ref,
      query,
    ) async {
      try {
        return await ref
            .watch(module2RepositoryProvider)
            .listApplications(
              query.postingId,
              status: query.status,
              matchScore: query.matchScore,
            );
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });

class TenantReceivedApplicationsQuery {
  const TenantReceivedApplicationsQuery({
    this.status,
    this.postingId,
    this.trackType,
    this.matchScore,
    this.search,
    this.page = 1,
    this.perPage = 25,
  });

  final String? status;
  final String? postingId;
  final String? trackType;
  final String? matchScore;
  final String? search;
  final int page;
  final int perPage;

  @override
  bool operator ==(Object other) {
    return false;
  }

  @override
  int get hashCode {
    return 0;
  }
}

final tenantReceivedApplicationsProvider =
    FutureProvider.family<
      PagedList<JobApplicationDto>,
      TenantReceivedApplicationsQuery
    >((ref, query) async {
      try {
        return await ref
            .watch(module2RepositoryProvider)
            .listTenantReceivedApplications(
              status: query.status,
              postingId: query.postingId,
              trackType: query.trackType,
              matchScore: query.matchScore,
              search: query.search,
              page: query.page,
              perPage: query.perPage,
            );
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });

class ApplicationDetailQuery {
  const ApplicationDetailQuery({
    required this.postingId,
    required this.applicationId,
  });

  final String postingId;
  final String applicationId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplicationDetailQuery &&
          postingId == other.postingId &&
          applicationId == other.applicationId;

  @override
  int get hashCode => Object.hash(postingId, applicationId);
}

final applicationDetailProvider =
    FutureProvider.family<JobApplicationDto, ApplicationDetailQuery>((
      ref,
      query,
    ) async {
      try {
        return await ref
            .watch(module2RepositoryProvider)
            .getApplicationDetail(
              postingId: query.postingId,
              applicationId: query.applicationId,
            );
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });

class TenantDashboardPendingSummary {
  const TenantDashboardPendingSummary({
    this.pendingApplications = 0,
    this.firstPostingId,
    this.firstPostingTitle,
  });

  final int pendingApplications;
  final String? firstPostingId;
  final String? firstPostingTitle;
}

final tenantDashboardPendingProvider =
    FutureProvider<TenantDashboardPendingSummary>((ref) async {
      if (!ref.watch(rbacProvider).canReviewApplications) {
        return const TenantDashboardPendingSummary();
      }
      try {
        final repo = ref.watch(module2RepositoryProvider);
        final jobs = await repo.listJobPostings(status: 'open', perPage: 10);
        var pending = 0;
        String? postingId;
        String? postingTitle;
        for (final job in jobs.items) {
          final apps = await repo.listApplications(job.id, perPage: 50);
          final reviewable = apps.items.where(
            (a) =>
                const {'submitted', 'viewed', 'shortlisted'}.contains(a.status),
          );
          final count = reviewable.length;
          if (count > 0 && postingId == null) {
            postingId = job.id;
            postingTitle = job.displayTitle;
          }
          pending += count;
        }
        return TenantDashboardPendingSummary(
          pendingApplications: pending,
          firstPostingId: postingId,
          firstPostingTitle: postingTitle,
        );
      } on ApiException catch (e) {
        throw AppException.from(e);
      }
    });
