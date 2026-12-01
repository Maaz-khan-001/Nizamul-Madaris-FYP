import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../tenant/data/models/module2_dto.dart' show PagedList;
import '../models/exam_dto.dart';

class ExaminationRepository {
  const ExaminationRepository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<PagedList<ExamDto>> listExams({
    String? status,
    String? trackType,
    String? sessionLabel,
    bool forResults = false,
    int page = 1,
    int perPage = 20,
  }) async {
    return const PagedList<ExamDto>(items: [], meta: null);
  }

  Future<ExamDto> getExam(String examId) async {
    return ExamDto.fromJson(const <String, dynamic>{});
  }

  Future<ExamDto> createExam(Map<String, dynamic> payload) async {
    return ExamDto.fromJson(const <String, dynamic>{});
  }

  Future<ExamDto> updateExam(
    String examId,
    Map<String, dynamic> payload,
  ) async {
    return ExamDto.fromJson(const <String, dynamic>{});
  }

  Future<ExamDto> publishExam(String examId) async {
    await api.patch<Map<String, dynamic>>(
      ApiEndpoints.examinationPublish(examId),
      fromData: (data) => data as Map<String, dynamic>,
    );
    return getExam(examId);
  }

  Future<void> cancelExam(String examId, String reason) async {
    await api.post<Map<String, dynamic>>(
      ApiEndpoints.examinationCancel(examId),
      data: {'reason': reason},
      fromData: (data) => data as Map<String, dynamic>,
    );
  }

  Future<void> completeExam(String examId) async {
    await api.patch<Map<String, dynamic>>(
      ApiEndpoints.examinationComplete(examId),
      fromData: (data) => data as Map<String, dynamic>,
    );
  }

  Future<void> deleteExam(String examId) async {
    await api.delete<void>(ApiEndpoints.examinationDetail(examId));
  }

  Future<List<ExamTimetableEntryDto>> listTimetable(String examId) async {
    return [];
  }

  Future<void> createTimetableEntry(
    String examId,
    Map<String, dynamic> entry,
  ) async {}

  Future<void> updateTimetableEntry(
    String examId,
    String entryId,
    Map<String, dynamic> entry,
  ) async {}

  Future<void> deleteTimetableEntry(String examId, String entryId) async {
    await api.delete<void>(
      ApiEndpoints.examinationTimetableEntry(examId, entryId),
    );
  }

  Future<bool> notifyTimetableNow(String examId) async {
    final response = await api.post<Map<String, dynamic>>(
      ApiEndpoints.examinationTimetableNotify(examId),
      fromData: (data) => data as Map<String, dynamic>,
    );
    return response.data?['sent'] == true;
  }

  Future<void> publishTimetable(String examId) async {
    await api.patch<Map<String, dynamic>>(
      ApiEndpoints.examinationTimetablePublish(examId),
      fromData: (data) => data as Map<String, dynamic>,
    );
  }
}
