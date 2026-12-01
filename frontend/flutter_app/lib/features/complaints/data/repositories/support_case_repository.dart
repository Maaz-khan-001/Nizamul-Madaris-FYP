import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../tenant/data/models/module2_dto.dart' show PagedList;
import '../models/support_case_dto.dart';

class SupportCaseRepository {
  const SupportCaseRepository({required this.api});

  final ApiClient api;

  Future<PagedList<SupportCaseDto>> listOwnCases({
    int page = 1,
    int perPage = 20,
  }) async {
    return const PagedList<SupportCaseDto>(items: [], meta: null);
  }

  Future<SupportCaseDto> getOwnCase(String caseId) async {
    return SupportCaseDto.fromJson(const <String, dynamic>{});
  }

  Future<({String caseId, String referenceNumber, String status})> createCase({
    required SupportCaseType type,
    required String subject,
    required String description,
    List<String> attachmentIds = const [],
  }) async {
    throw UnimplementedError();
  }

  Future<void> addFollowUp(String caseId, String body) async {
    await api.post<Map<String, dynamic>>(
      ApiEndpoints.supportCaseMessages(caseId),
      data: {'body': body.trim()},
      fromData: (data) => Map<String, dynamic>.from(data as Map),
    );
  }

  Future<PagedList<SupportCaseDto>> listAdminCases({
    String? caseType,
    String? status,
    String? submitterType,
    String? submittedAfter,
    int page = 1,
    int perPage = 20,
  }) async {
    return const PagedList<SupportCaseDto>(items: [], meta: null);
  }

  Future<SupportCaseDto> getAdminCase(String caseId) async {
    return SupportCaseDto.fromJson(const <String, dynamic>{});
  }

  Future<void> assignToSelf(String caseId) async {
    await api.post<Map<String, dynamic>>(
      ApiEndpoints.adminSupportCaseAssign(caseId),
      data: const <String, dynamic>{},
      fromData: (data) => Map<String, dynamic>.from(data as Map),
    );
  }

  Future<void> addAdminMessage(
    String caseId,
    String body, {
    String visibility = 'user_visible',
    String? status,
    String? notes,
  }) async {}

  Future<void> updateStatus(
    String caseId,
    String status, {
    String? notes,
  }) async {}
}
