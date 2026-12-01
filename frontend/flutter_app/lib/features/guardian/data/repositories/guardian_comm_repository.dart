import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/guardian_comm_dto.dart';

class GuardianCommRepository {
  const GuardianCommRepository({required this.api});

  final ApiClient api;

  Future<List<GuardianContactDto>> listContacts(String studentId) async {
    return [];
  }

  Future<GuardianContactDto> createContact(
    String studentId,
    Map<String, dynamic> data,
  ) async {
    return GuardianContactDto.fromJson(const <String, dynamic>{});
  }

  Future<GuardianContactDto> updateContact(
    String studentId,
    String contactId,
    Map<String, dynamic> data,
  ) async {
    return GuardianContactDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteContact(String studentId, String contactId) async {
    await api.delete<void>(
      ApiEndpoints.guardianContactDetail(studentId, contactId),
      fromData: (_) {},
    );
  }

  Future<GuardianContactDto> setPrimaryContact(
    String studentId,
    String contactId,
  ) async {
    return updateContact(studentId, contactId, {'is_primary': true});
  }

  Future<GuardianContactDto> updateOptOut(
    String studentId,
    String contactId, {
    required bool isOptedOut,
    String? reason,
  }) async {
    return updateContact(studentId, contactId, {
      'consent_status': isOptedOut ? 'opted_out' : 'opted_in',
      if (reason != null && reason.trim().isNotEmpty)
        'opt_out_reason': reason.trim(),
    });
  }

  Future<GuardianMessagePreviewDto> getMessagePreview({
    required String studentId,
    required String contactId,
    required CommType type,
  }) async {
    return GuardianMessagePreviewDto.fromJson(const <String, dynamic>{});
  }

  Future<void> sendSms({
    required String studentId,
    required String contactId,
    required CommType type,
    required String content,
  }) async {
    await api.post<Object?>(
      ApiEndpoints.guardianSendSms(studentId, contactId),
      data: {'message_type': type.value, 'content': content},
      fromData: (raw) => raw,
    );
  }

  Future<CommSettingsDto> getSettings() async {
    return CommSettingsDto.fromJson(const <String, dynamic>{});
  }

  Future<CommSettingsDto> updateSettings(Map<String, dynamic> data) async {
    return CommSettingsDto.fromJson(const <String, dynamic>{});
  }

  Future<GuardianPagedList<CommLogEntryDto>> listLog({
    String? dateRange,
    String? commType,
    String? channel,
    String? status,
    String? studentId,
    String? search,
    int page = 1,
    int perPage = 50,
  }) async {
    throw UnimplementedError();
  }

  Future<void> retryLog(String logId) async {
    await api.post<void>(
      ApiEndpoints.commLogRetry(logId),
      data: {},
      fromData: (_) {},
    );
  }
}
