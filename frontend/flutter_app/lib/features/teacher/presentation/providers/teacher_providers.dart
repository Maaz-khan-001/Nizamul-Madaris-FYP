import '../../../auth/presentation/providers/auth_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/app_providers.dart';
import '../../data/models/teacher_dto.dart';
import '../../data/repositories/teacher_repository.dart';

final teacherRepositoryProvider = Provider<TeacherRepository>((ref) {
  return TeacherRepository(
    ref.watch(apiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final teacherProfileProvider =
    AsyncNotifierProvider<TeacherProfileNotifier, TeacherProfileDto?>(
      TeacherProfileNotifier.new,
    );

class TeacherProfileNotifier extends AsyncNotifier<TeacherProfileDto?> {
  @override
  Future<TeacherProfileDto?> build() async {
    final auth = ref.watch(authStateProvider).asData?.value;
    if (auth is! Authenticated) return null;

    final response = await ref.read(teacherRepositoryProvider).getProfile();
    if (response.success) {
      return response.data;
    }
    return null;
  }

  Future<void> refresh() async {}

  Future<String?> updateProfile(Map<String, dynamic> payload) async {
    return null;
  }

  Future<bool> uploadCredential({
    required String credentialType,
    String? title,
    required String fileId,
  }) async {
    return false;
  }
}

class TeacherJobFilterState {
  const TeacherJobFilterState({
    this.matchCategory,
    this.subjectId,
    this.locationId,
    this.maslakId,
    this.searchQuery,
    this.selectedCity,
    this.selectedMaslak,
    this.selectedSubjects = const [],
  });

  final String? matchCategory;
  final String? subjectId;
  final String? locationId;
  final String? maslakId;
  final String? searchQuery;
  final String? selectedCity;
  final String? selectedMaslak;
  final List<String> selectedSubjects;

  TeacherJobFilterState copyWith({
    String? matchCategory,
    String? subjectId,
    String? locationId,
    String? maslakId,
    String? searchQuery,
    String? selectedCity,
    String? selectedMaslak,
    List<String>? selectedSubjects,
    bool clearCity = false,
    bool clearMaslak = false,
    bool clearMatchCategory = false,
  }) {
    return TeacherJobFilterState(
      matchCategory: clearMatchCategory
          ? null
          : (matchCategory ?? this.matchCategory),
      subjectId: subjectId ?? this.subjectId,
      locationId: locationId ?? this.locationId,
      maslakId: maslakId ?? this.maslakId,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCity: clearCity ? null : (selectedCity ?? this.selectedCity),
      selectedMaslak: clearMaslak
          ? null
          : (selectedMaslak ?? this.selectedMaslak),
      selectedSubjects: selectedSubjects ?? this.selectedSubjects,
    );
  }
}

final teacherJobFilterProvider =
    NotifierProvider<TeacherJobFilterNotifier, TeacherJobFilterState>(
      TeacherJobFilterNotifier.new,
    );

class TeacherJobFilterNotifier extends Notifier<TeacherJobFilterState> {
  @override
  TeacherJobFilterState build() => const TeacherJobFilterState();

  void updateFilters(TeacherJobFilterState newState) => state = newState;
  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);
  void setLocation(String location) =>
      state = state.copyWith(locationId: location, selectedCity: location);
  void setCity(String? city) =>
      state = state.copyWith(selectedCity: city, clearCity: city == null);
  void setMaslak(String? maslak) => state = state.copyWith(
    selectedMaslak: maslak,
    clearMaslak: maslak == null,
  );
  void setMatchCategory(String? match) => state = state.copyWith(
    matchCategory: match,
    clearMatchCategory: match == null,
  );

  void toggleSubject(String subject) {}

  void removeSubject(String subject) {
    final current = List<String>.from(state.selectedSubjects);
    current.remove(subject);
    state = state.copyWith(selectedSubjects: current);
  }

  void reset() => state = const TeacherJobFilterState();
}

final teacherJobBrowseProvider =
    AsyncNotifierProvider<TeacherJobBrowseNotifier, List<TeacherJobPostingDto>>(
      TeacherJobBrowseNotifier.new,
    );

class TeacherJobBrowseNotifier
    extends AsyncNotifier<List<TeacherJobPostingDto>> {
  @override
  Future<List<TeacherJobPostingDto>> build() async {
    final auth = ref.watch(authStateProvider).asData?.value;
    if (auth is! Authenticated) return [];

    final filters = ref.watch(teacherJobFilterProvider);
    final response = await ref
        .read(teacherRepositoryProvider)
        .getJobPostings(
          matchCategory: filters.matchCategory,
          subjectId: filters.subjectId,
          locationId: filters.locationId,
          maslakId: filters.maslakId,
        );

    if (response.success) {
      var items = response.data ?? [];

      final q = filters.searchQuery?.trim().toLowerCase();
      if (q != null && q.isNotEmpty) {
        items = items.where((job) {
          return job.title.toLowerCase().contains(q) ||
              job.description.toLowerCase().contains(q) ||
              job.additionalRequirements.toLowerCase().contains(q) ||
              job.institutionName.toLowerCase().contains(q) ||
              job.location.toLowerCase().contains(q);
        }).toList();
      }

      final city = filters.selectedCity?.trim().toLowerCase();
      if (city != null && city.isNotEmpty) {
        items = items.where((job) {
          final loc = job.location.toLowerCase();
          final addr = job.fullAddress.toLowerCase();
          final cleanCity = city.split(',')[0].trim();
          return loc.contains(cleanCity) || addr.contains(cleanCity);
        }).toList();
      }

      final maslak = filters.selectedMaslak?.trim().toLowerCase();
      if (maslak != null && maslak.isNotEmpty) {
        items = items.where((job) {
          final mName = job.maslak.toLowerCase();
          return mName.contains(maslak);
        }).toList();
      }

      if (filters.selectedSubjects.isNotEmpty) {
        items = items.where((job) {
          final titleLower = job.title.toLowerCase();
          final descLower = job.description.toLowerCase();
          final reqLower = job.additionalRequirements.toLowerCase();
          return filters.selectedSubjects.any((subj) {
            final sLower = subj.toLowerCase();
            return titleLower.contains(sLower) ||
                descLower.contains(sLower) ||
                reqLower.contains(sLower);
          });
        }).toList();
      }

      final match = filters.matchCategory?.trim().toLowerCase();
      if (match != null && match.isNotEmpty && match != 'all') {
        items = items.where((job) {
          return job.matchCategory.toLowerCase() == match;
        }).toList();
      }

      return items;
    }
    return [];
  }

  Future<void> refresh() async {}

  Future<bool> applyToJob(String postingId) async {
    return false;
  }
}

final teacherApplicationStatusFilterProvider =
    NotifierProvider<TeacherApplicationStatusFilterNotifier, String?>(
      TeacherApplicationStatusFilterNotifier.new,
    );

class TeacherApplicationStatusFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setFilter(String? filter) => state = filter;
}

final teacherApplicationsProvider =
    AsyncNotifierProvider<
      TeacherApplicationsNotifier,
      List<TeacherJobApplicationDto>
    >(TeacherApplicationsNotifier.new);

class TeacherApplicationsNotifier
    extends AsyncNotifier<List<TeacherJobApplicationDto>> {
  @override
  Future<List<TeacherJobApplicationDto>> build() async {
    final auth = ref.watch(authStateProvider).asData?.value;
    if (auth is! Authenticated) return [];

    final statusFilter = ref.watch(teacherApplicationStatusFilterProvider);
    final response = await ref
        .read(teacherRepositoryProvider)
        .getApplications(status: statusFilter);

    if (response.success) {
      final list = response.data ?? [];
      return list.where((a) => a.status.toLowerCase() != 'withdrawn').toList();
    }
    return [];
  }

  Future<void> refresh() async {}

  Future<bool> withdraw(String applicationId) async {
    return false;
  }

  Future<bool> acceptOffer(String applicationId) async {
    return false;
  }

  Future<bool> declineOffer(String applicationId) async {
    return false;
  }
}

final teacherJobDetailProvider =
    FutureProvider.family<TeacherJobPostingDto?, String>((ref, id) async {
      final response = await ref
          .read(teacherRepositoryProvider)
          .getJobPostingDetail(id);
      if (response.success) {
        return response.data;
      }
      return null;
    });
