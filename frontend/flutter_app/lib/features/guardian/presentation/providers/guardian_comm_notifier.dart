import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../providers/app_providers.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../../data/models/guardian_comm_dto.dart';
import '../../data/repositories/guardian_comm_repository.dart';

final guardianCommRepositoryProvider = Provider<GuardianCommRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  return GuardianCommRepository(api: ref.watch(apiClientProvider));
});

class SelectedStudentIdNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(activeTenantIdProvider.select((value) => value.asData?.value));
    return null;
  }

  void select(String? studentId) {
    state = studentId;
  }
}

final selectedStudentIdForContactsProvider =
    NotifierProvider<SelectedStudentIdNotifier, String?>(
      SelectedStudentIdNotifier.new,
    );

class GuardianStudentFilter {
  const GuardianStudentFilter({
    this.track = 'all',
    this.darjaId,
    this.schoolClassId,
    this.schoolSectionId,
  });

  final String track;
  final String? darjaId;
  final String? schoolClassId;
  final String? schoolSectionId;

  bool get isActive =>
      track != 'all' ||
      darjaId != null ||
      schoolClassId != null ||
      schoolSectionId != null;
}

class GuardianStudentFilterNotifier extends Notifier<GuardianStudentFilter> {
  @override
  GuardianStudentFilter build() {
    ref.watch(activeTenantIdProvider.select((value) => value.asData?.value));
    return const GuardianStudentFilter();
  }

  void setTrack(String track) => state = GuardianStudentFilter(track: track);

  void setDarja(String? darjaId) =>
      state = GuardianStudentFilter(track: state.track, darjaId: darjaId);

  void setSchoolScope(String? classId, String? sectionId) =>
      state = GuardianStudentFilter(
        track: state.track,
        schoolClassId: classId,
        schoolSectionId: sectionId,
      );

  void clear() => state = const GuardianStudentFilter();
}

final guardianStudentFilterProvider =
    NotifierProvider<GuardianStudentFilterNotifier, GuardianStudentFilter>(
      GuardianStudentFilterNotifier.new,
    );

final guardianStudentListProvider = FutureProvider<PagedList<StudentDto>>((
  ref,
) async {
  final tenantId = await ref.watch(activeTenantIdProvider.future);
  if (tenantId == null || tenantId.isEmpty) {
    throw const AuthException(
      code: 'tenant_context_required',
      message: 'An active tenant is required to load students.',
    );
  }
  final filter = ref.watch(guardianStudentFilterProvider);
  try {
    return await ref
        .watch(module2RepositoryProvider)
        .listStudents(
          perPage: 100,
          trackType: filter.track == 'all' ? null : filter.track,
          darjaId: filter.darjaId,
          schoolClassId: filter.schoolClassId,
          schoolSectionId: filter.schoolSectionId,
        );
  } on ApiException catch (e) {
    throw AppException.from(e);
  }
});

final guardianContactsProvider =
    AsyncNotifierProvider<GuardianContactsNotifier, List<GuardianContactDto>>(
      GuardianContactsNotifier.new,
    );

class GuardianContactsNotifier extends AsyncNotifier<List<GuardianContactDto>> {
  GuardianCommRepository get _repo => ref.read(guardianCommRepositoryProvider);

  @override
  Future<List<GuardianContactDto>> build() async {
    ref.watch(activeTenantIdProvider.select((value) => value.asData?.value));
    final studentId = ref.watch(selectedStudentIdForContactsProvider);
    if (studentId == null || studentId.isEmpty) return const [];
    return _loadContacts(studentId);
  }

  Future<List<GuardianContactDto>> _loadContacts(String studentId) async {
    try {
      return await _repo.listContacts(studentId);
    } on ApiException catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> refresh() async {
    final studentId = ref.read(selectedStudentIdForContactsProvider);
    if (studentId == null || studentId.isEmpty) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _loadContacts(studentId));
  }

  Future<void> addContact(String studentId, Map<String, dynamic> data) async {}

  Future<void> updateContact(
    String studentId,
    String contactId,
    Map<String, dynamic> data,
  ) async {}

  Future<void> deleteContact(String studentId, String contactId) async {}

  Future<void> setPrimary(String studentId, String contactId) async {}

  Future<void> updateOptOut(
    String studentId,
    String contactId, {
    required bool isOptedOut,
    String? reason,
  }) async {}
}

final commSettingsProvider =
    AsyncNotifierProvider<CommSettingsNotifier, CommSettingsDto>(
      CommSettingsNotifier.new,
    );

class CommSettingsNotifier extends AsyncNotifier<CommSettingsDto> {
  GuardianCommRepository get _repo => ref.read(guardianCommRepositoryProvider);

  @override
  Future<CommSettingsDto> build() async {
    ref.watch(activeTenantIdProvider.select((value) => value.asData?.value));
    try {
      return await _repo.getSettings();
    } on ApiException catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> save(Map<String, dynamic> data) async {}

  Future<void> refresh() async {}
}

final commLogProvider =
    AsyncNotifierProvider<CommLogNotifier, GuardianPagedList<CommLogEntryDto>>(
      CommLogNotifier.new,
    );

class CommLogNotifier
    extends AsyncNotifier<GuardianPagedList<CommLogEntryDto>> {
  String? dateRange = 'last_7_days';
  String? commType;
  String? channel;
  String? statusFilter;
  String? studentId;
  String? search;
  int page = 1;

  GuardianCommRepository get _repo => ref.read(guardianCommRepositoryProvider);

  @override
  Future<GuardianPagedList<CommLogEntryDto>> build() async {
    ref.watch(activeTenantIdProvider.select((value) => value.asData?.value));
    return _load(reset: true);
  }

  Future<GuardianPagedList<CommLogEntryDto>> _load({bool reset = false}) async {
    throw UnimplementedError();
  }

  Future<void> setFilters({
    String? dateRange,
    String? commType,
    String? channel,
    String? status,
    String? studentId,
    String? search,
  }) async {}

  Future<void> replaceFilters({
    required String? dateRange,
    required String? commType,
    required String? channel,
    required String? status,
    required String? studentId,
    required String? search,
  }) async {}

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(reset: true));
  }

  Future<void> retry(String logId) async {}

  void clearFilters() {}
}
