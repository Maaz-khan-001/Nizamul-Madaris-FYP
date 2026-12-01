import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/admin_moderation_dto.dart';
import '../models/admin_reference_dto.dart';
import '../models/admin_subscription_dto.dart';
import '../models/admin_user_dto.dart';
import '../models/registration_case_dto.dart';

class AdminRepository {
  const AdminRepository({required this.api});

  final ApiClient api;

  Future<List<RegistrationCaseDto>> listRegistrations({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    return [];
  }

  Future<RegistrationCaseDto> getRegistration(String caseId) async {
    final res = await api.get<RegistrationCaseDto>(
      ApiEndpoints.adminRegistrationDetail(caseId),
      fromData: (d) => RegistrationCaseDto.fromJson(d as Map<String, dynamic>),
    );
    return res.data!;
  }

  Future<void> submitDecision(
    String caseId,
    RegistrationDecisionRequest req,
  ) async {
    await api.post(
      ApiEndpoints.adminRegistrationDecision(caseId),
      data: req.toJson(),
    );
  }

  Future<void> bulkReject(BulkRejectRequest req) async {
    await api.post(ApiEndpoints.adminBulkReject, data: req.toJson());
  }

  Future<List<AdminCredentialDto>> listCredentials({
    String? status,
    String? credentialType,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    return [];
  }

  Future<void> decideCredential(
    String credentialId,
    CredentialDecisionRequest request,
  ) async {
    await api.post(
      ApiEndpoints.adminTeacherCredentialDecision(credentialId),
      data: request.toJson(),
    );
  }

  Future<List<ContentReportDto>> listContentReports({
    String? status,
    String? contentType,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    return [];
  }

  Future<void> decideContentReport(
    String caseId,
    ContentModerationDecisionRequest request,
  ) async {
    await api.post(
      ApiEndpoints.adminContentReportDecision(caseId),
      data: request.toJson(),
    );
  }

  Future<AdminPlatformAnalyticsDto> getPlatformAnalytics() async {
    return AdminPlatformAnalyticsDto.fromJson(const <String, dynamic>{});
  }

  Future<List<AdminUserDto>> listUsers({
    String? accountType,
    String? status,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    return [];
  }

  Future<AdminUserDto> updateUserStatus(
    String userId,
    UserStatusUpdateRequest request,
  ) async {
    return AdminUserDto.fromJson(const <String, dynamic>{});
  }

  Future<AdminInstitutionSubscriptionDto?> findInstitutionSubscription(
    String tenantId,
  ) async {
    return null;
  }

  Future<void> overrideInstitutionSubscription(
    String subscriptionId,
    InstitutionSubscriptionOverrideRequest request,
  ) async {
    await api.post(
      ApiEndpoints.adminSubscriptionOverride(subscriptionId),
      data: request.toJson(),
    );
  }

  Future<List<AdminReferenceItemDto>> listReferenceData(String refType) async {
    return [];
  }

  Future<AdminReferenceItemDto> createReferenceItem(
    String refType,
    Map<String, dynamic> data,
  ) async {
    throw UnimplementedError();
  }

  Future<AdminReferenceItemDto> updateReferenceItem(
    String refType,
    String rowId,
    Map<String, dynamic> data,
  ) async {
    throw UnimplementedError();
  }

  Future<List<AdminSubscriptionDto>> listSubscriptions({
    String subjectType = 'tenant',
    String? status,
    String? query,
    int page = 1,
    int perPage = 50,
  }) async {
    return [];
  }

  Future<void> applySubscriptionAction(
    String subscriptionId, {
    required String action,
    required String reason,
    DateTime? newPeriodEnd,
  }) async {}

  Future<AdminBillingSnapshotDto> getBillingSnapshot(String snapshotId) async {
    return AdminBillingSnapshotDto.fromJson(const <String, dynamic>{});
  }

  Future<AdminBillingSnapshotDto> applyBillingAdjustment(
    String tenantId, {
    required double originalFee,
    required double adjustedFee,
    required String reason,
  }) async {
    return AdminBillingSnapshotDto.fromJson(const <String, dynamic>{});
  }

  Future<List<AdminAuditLogDto>> listAuditLogs({
    String? category,
    String? query,
    int page = 1,
    int perPage = 50,
  }) async {
    return [];
  }
}
