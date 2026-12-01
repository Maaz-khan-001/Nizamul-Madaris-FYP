import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../../tenant/data/models/module2_dto.dart' show PagedList;
import '../../data/models/attendance_dto.dart';
import '../../data/repositories/attendance_repository.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  final api = ref.watch(apiClientProvider);
  return AttendanceRepository(
    api: api,
    storage: ref.watch(secureStorageProvider),
  );
});

final attendanceAnalyticsProvider = FutureProvider.autoDispose
    .family<AttendanceAnalyticsDto, String?>((ref, trackType) async {
      final repo = ref.watch(attendanceRepositoryProvider);
      return repo.getAnalytics(trackType: trackType);
    });

final lowAttendanceStudentsProvider = FutureProvider.autoDispose
    .family<List<LowAttendanceStudentDto>, String?>((ref, trackType) async {
      final repo = ref.watch(attendanceRepositoryProvider);
      return repo.getLowAttendanceStudents(trackType: trackType);
    });

final attendanceThresholdProvider =
    FutureProvider.autoDispose<TenantAttendanceSettingDto>((ref) async {
      final repo = ref.watch(attendanceRepositoryProvider);
      return repo.getThresholdSetting();
    });

class AttendanceSessionsFilter {
  const AttendanceSessionsFilter({
    this.trackType,
    this.darjaId,
    this.schoolClassId,
    this.status,
    this.dateFrom,
    this.dateTo,
  });

  final String? trackType;
  final String? darjaId;
  final String? schoolClassId;
  final String? status;
  final String? dateFrom;
  final String? dateTo;

  @override
  bool operator ==(Object other) {
    return false;
  }

  @override
  int get hashCode =>
      Object.hash(trackType, darjaId, schoolClassId, status, dateFrom, dateTo);
}

final attendanceSessionsListProvider = FutureProvider.autoDispose
    .family<PagedList<AttendanceSessionDto>, AttendanceSessionsFilter>((
      ref,
      filter,
    ) async {
      final repo = ref.watch(attendanceRepositoryProvider);
      return repo.listSessions(
        trackType: filter.trackType,
        darjaId: filter.darjaId,
        schoolClassId: filter.schoolClassId,
        status: filter.status,
        dateFrom: filter.dateFrom,
        dateTo: filter.dateTo,
      );
    });

final attendanceSessionDetailProvider = FutureProvider.autoDispose
    .family<AttendanceSessionDto, String>((ref, sessionId) async {
      final repo = ref.watch(attendanceRepositoryProvider);
      return repo.getSessionDetail(sessionId);
    });

class AttendanceMarkingState {
  const AttendanceMarkingState({
    this.trackType = 'madrasa',
    this.selectedDarjaId,
    this.selectedDarjaName,
    this.selectedProgrammeId,
    this.selectedProgrammeName,
    this.selectedSchoolClassId,
    this.selectedSchoolClassName,
    this.selectedSchoolSectionId,
    this.selectedSchoolSectionName,
    this.selectedSubjectId,
    this.selectedSubjectName,
    required this.sessionDate,
    this.loadingRoster = false,
    this.roster = const [],
    this.statusMap = const {},
    this.hasExistingSession = false,
    this.existingSessionId,
    this.existingSessionStatus,
    this.submitting = false,
    this.errorMessage,
    this.successMessage,
  });

  final String trackType;
  final String? selectedDarjaId;
  final String? selectedDarjaName;
  final String? selectedProgrammeId;
  final String? selectedProgrammeName;
  final String? selectedSchoolClassId;
  final String? selectedSchoolClassName;
  final String? selectedSchoolSectionId;
  final String? selectedSchoolSectionName;
  final String? selectedSubjectId;
  final String? selectedSubjectName;
  final String sessionDate;
  final bool loadingRoster;
  final List<AttendanceRosterStudentDto> roster;
  final Map<String, String> statusMap;
  final bool hasExistingSession;
  final String? existingSessionId;
  final String? existingSessionStatus;
  final bool submitting;
  final String? errorMessage;
  final String? successMessage;

  int get totalStudents => roster.length;
  int get presentCount => statusMap.values.where((s) => s == 'present').length;
  int get absentCount => statusMap.values.where((s) => s == 'absent').length;
  int get leaveCount => statusMap.values.where((s) => s == 'leave').length;

  double get attendancePercentage {
    if (totalStudents == 0) return 0.0;
    return (presentCount / totalStudents) * 100.0;
  }

  bool get isNazraOrHifz {
    return false;
  }

  AttendanceMarkingState copyWith({
    String? trackType,
    String? selectedDarjaId,
    String? selectedDarjaName,
    String? selectedProgrammeId,
    String? selectedProgrammeName,
    String? selectedSchoolClassId,
    String? selectedSchoolClassName,
    String? selectedSchoolSectionId,
    String? selectedSchoolSectionName,
    String? selectedSubjectId,
    String? selectedSubjectName,
    String? sessionDate,
    bool? loadingRoster,
    List<AttendanceRosterStudentDto>? roster,
    Map<String, String>? statusMap,
    bool? hasExistingSession,
    String? existingSessionId,
    String? existingSessionStatus,
    bool? submitting,
    String? errorMessage,
    String? successMessage,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
    bool clearDarja = false,
    bool clearProgramme = false,
    bool clearSchoolClass = false,
    bool clearSchoolSection = false,
    bool clearSubject = false,
    bool clearExistingSession = false,
  }) {
    return AttendanceMarkingState(
      trackType: trackType ?? this.trackType,
      selectedDarjaId: clearDarja
          ? null
          : (selectedDarjaId ?? this.selectedDarjaId),
      selectedDarjaName: clearDarja
          ? null
          : (selectedDarjaName ?? this.selectedDarjaName),
      selectedProgrammeId: clearProgramme
          ? null
          : (selectedProgrammeId ?? this.selectedProgrammeId),
      selectedProgrammeName: clearProgramme
          ? null
          : (selectedProgrammeName ?? this.selectedProgrammeName),
      selectedSchoolClassId: clearSchoolClass
          ? null
          : (selectedSchoolClassId ?? this.selectedSchoolClassId),
      selectedSchoolClassName: clearSchoolClass
          ? null
          : (selectedSchoolClassName ?? this.selectedSchoolClassName),
      selectedSchoolSectionId: clearSchoolClass || clearSchoolSection
          ? null
          : (selectedSchoolSectionId ?? this.selectedSchoolSectionId),
      selectedSchoolSectionName: clearSchoolClass || clearSchoolSection
          ? null
          : (selectedSchoolSectionName ?? this.selectedSchoolSectionName),
      selectedSubjectId:
          (clearSubject || clearDarja || clearProgramme || clearSchoolClass)
          ? null
          : (selectedSubjectId ?? this.selectedSubjectId),
      selectedSubjectName:
          (clearSubject || clearDarja || clearProgramme || clearSchoolClass)
          ? null
          : (selectedSubjectName ?? this.selectedSubjectName),
      sessionDate: sessionDate ?? this.sessionDate,
      loadingRoster: loadingRoster ?? this.loadingRoster,
      roster: roster ?? this.roster,
      statusMap: statusMap ?? this.statusMap,
      hasExistingSession: hasExistingSession ?? this.hasExistingSession,
      existingSessionId: clearExistingSession
          ? null
          : (existingSessionId ?? this.existingSessionId),
      existingSessionStatus: clearExistingSession
          ? null
          : (existingSessionStatus ?? this.existingSessionStatus),
      submitting: submitting ?? this.submitting,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
    );
  }
}

class AttendanceMarkingNotifier extends Notifier<AttendanceMarkingState> {
  @override
  AttendanceMarkingState build() {
    return AttendanceMarkingState(
      sessionDate: DateTime.now().toIso8601String().substring(0, 10),
    );
  }

  void setTrackType(String track) {}

  void setDarja(String darjaId, String darjaName) {}

  void setProgramme(String programmeId, String programmeName) {}

  void setSchoolClass(String classId, String className) {}

  void setSchoolSection(String? sectionId, String? sectionName) {}

  void setSchoolClassAndSection(
    String classId,
    String className,
    String? sectionId,
    String? sectionName,
  ) {}

  void setSubject(String subjectId, String subjectName) {}

  void setDate(String date) {}

  Future<void> loadRoster() async {}

  void setStudentStatus(String studentId, String status) {}

  void markAll(String status) {}

  Future<AttendanceSessionDto?> submitAttendance() async {
    return null;
  }
}

final attendanceMarkingProvider =
    NotifierProvider.autoDispose<
      AttendanceMarkingNotifier,
      AttendanceMarkingState
    >(AttendanceMarkingNotifier.new);
