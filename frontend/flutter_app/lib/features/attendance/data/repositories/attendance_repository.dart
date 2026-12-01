import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../tenant/data/models/module2_dto.dart' show PagedList;
import '../models/attendance_dto.dart';

class AttendanceRepository {
  const AttendanceRepository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<AttendanceRosterResponseDto> getRoster({
    required String trackType,
    String? darjaId,
    String? programmeId,
    String? schoolClassId,
    String? schoolSectionId,
    String? subjectId,
    required String date,
  }) async {
    return AttendanceRosterResponseDto.fromJson(const <String, dynamic>{});
  }

  Future<AttendanceSessionDto> createSession({
    required String trackType,
    String? darjaId,
    String? programmeId,
    String? schoolClassId,
    String? schoolSectionId,
    String? subjectId,
    required String sessionDate,
    required List<Map<String, dynamic>> entries,
  }) async {
    return AttendanceSessionDto.fromJson(const <String, dynamic>{});
  }

  Future<PagedList<AttendanceSessionDto>> listSessions({
    String? trackType,
    String? darjaId,
    String? schoolClassId,
    String? subjectId,
    String? status,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int perPage = 50,
  }) async {
    return const PagedList<AttendanceSessionDto>(items: [], meta: null);
  }

  Future<AttendanceSessionDto> getSessionDetail(String sessionId) async {
    return AttendanceSessionDto.fromJson(const <String, dynamic>{});
  }

  Future<AttendanceSessionDto> correctEntries({
    required String sessionId,
    required List<Map<String, dynamic>> entriesCorrections,
  }) async {
    return AttendanceSessionDto.fromJson(const <String, dynamic>{});
  }

  Future<AttendanceAnalyticsDto> getAnalytics({
    String period = 'monthly',
    String? trackType,
    String? dateFrom,
    String? dateTo,
  }) async {
    return AttendanceAnalyticsDto.fromJson(const <String, dynamic>{});
  }

  Future<List<LowAttendanceStudentDto>> getLowAttendanceStudents({
    String? trackType,
  }) async {
    return [];
  }

  Future<TenantAttendanceSettingDto> getThresholdSetting() async {
    return TenantAttendanceSettingDto.fromJson(const <String, dynamic>{});
  }

  Future<TenantAttendanceSettingDto> updateThresholdSetting(
    double thresholdPct,
  ) async {
    return TenantAttendanceSettingDto.fromJson(const <String, dynamic>{});
  }
}
