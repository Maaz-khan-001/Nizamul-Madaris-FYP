import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/portfolio_dto.dart';

class PortfolioRepository {
  const PortfolioRepository({required this.api});

  final ApiClient api;

  Future<StudentPortfolioHomeDto> getStudentPortfolioHome(
    String studentId, {
    String? trackType,
  }) async {
    return StudentPortfolioHomeDto.fromJson(const <String, dynamic>{});
  }

  Future<StudentPortfolioHomeDto> getMyPortfolioHome({
    String? trackType,
  }) async {
    return StudentPortfolioHomeDto.fromJson(const <String, dynamic>{});
  }

  Future<void> linkStudentIdentity({
    required String cnicOrBform,
    required DateTime dob,
  }) async {
    await api.post<Object?>(
      ApiEndpoints.linkStudentIdentity,
      data: {'cnic_or_bform_full': cnicOrBform.trim(), 'dob': _apiDate(dob)},
    );
  }

  Future<StudentAcademicHistoryDto> getAcademicHistory(
    String studentId, {
    String? trackType,
  }) async {
    return StudentAcademicHistoryDto.fromJson(const <String, dynamic>{});
  }

  Future<StudentDisciplineAchievementsDto> getDisciplineAndAchievements(
    String studentId,
  ) async {
    return StudentDisciplineAchievementsDto.fromJson(const <String, dynamic>{});
  }

  Future<DisciplineRecordDto> createDisciplineRecord({
    required String studentId,
    required String category,
    required String date,
    required String description,
  }) async {
    return DisciplineRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<DisciplineRecordDto> updateDisciplineRecord(
    String entryId, {
    String? category,
    String? date,
    String? description,
  }) async {
    return DisciplineRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteDisciplineRecord(String entryId) async {
    await api.delete<void>(ApiEndpoints.disciplineDetail(entryId));
  }

  Future<AchievementRecordDto> createAchievementRecord({
    required String studentId,
    required String title,
    required String date,
    required String description,
    String? awardedBy,
  }) async {
    return AchievementRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<AchievementRecordDto> updateAchievementRecord(
    String entryId, {
    String? title,
    String? date,
    String? description,
    String? awardedBy,
  }) async {
    return AchievementRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteAchievementRecord(String entryId) async {
    await api.delete<void>(ApiEndpoints.achievementDetail(entryId));
  }
}

String _apiDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';
