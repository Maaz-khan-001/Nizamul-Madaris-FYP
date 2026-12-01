import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/fee_dto.dart';

class FeeRepository {
  const FeeRepository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<List<FeeStructureDto>> getFeeStructures({
    String? status,
    String? search,
    String? feeType,
    String? trackType,
  }) async {
    return [];
  }

  Future<FeeStructureDto> getFeeStructureDetail(String id) async {
    return FeeStructureDto.fromJson(const <String, dynamic>{});
  }

  Future<FeeStructureDto> createFeeStructure(Map<String, dynamic> data) async {
    return FeeStructureDto.fromJson(const <String, dynamic>{});
  }

  Future<FeeStructureDto> updateFeeStructure(
    String id,
    Map<String, dynamic> data,
  ) async {
    return FeeStructureDto.fromJson(const <String, dynamic>{});
  }

  Future<FeeAssignmentDto> assignFee(Map<String, dynamic> data) async {
    return FeeAssignmentDto.fromJson(const <String, dynamic>{});
  }

  Future<Map<String, dynamic>> bulkAssignFee(Map<String, dynamic> data) async {
    return {};
  }

  Future<List<FeeDueRecordDto>> getDueRecords({
    String? studentId,
    String? status,
    String? dateFrom,
    String? dateTo,
  }) async {
    return [];
  }

  Future<FeeDueRecordDto> getDueRecordDetail(String id) async {
    return FeeDueRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<List<FeeInstallmentDto>> createInstallments(
    String dueRecordId,
    List<Map<String, dynamic>> installments,
  ) async {
    return [];
  }

  Future<FeeCollectionDto> collectFee(Map<String, dynamic> data) async {
    return FeeCollectionDto.fromJson(const <String, dynamic>{});
  }

  Future<FeeCollectionDto> getReceipt(String collectionId) async {
    return FeeCollectionDto.fromJson(const <String, dynamic>{});
  }

  Future<FeeCollectionDto> voidFeeCollection(
    String collectionId,
    String reason,
  ) async {
    return FeeCollectionDto.fromJson(const <String, dynamic>{});
  }

  Future<FeeDiscountDto> applyDiscount(Map<String, dynamic> data) async {
    return FeeDiscountDto.fromJson(const <String, dynamic>{});
  }

  Future<List<FeeDiscountDto>> getDiscounts({
    String? studentId,
    String? discountType,
    String? status,
  }) async {
    return [];
  }

  Future<FeeAnalyticsDto> getFeeAnalytics({
    String? period,
    String? trackType,
  }) async {
    return FeeAnalyticsDto.fromJson(const <String, dynamic>{});
  }

  Future<Map<String, dynamic>> processOverdue() async {
    final res = await api.post<Map<String, dynamic>>(
      ApiEndpoints.feeProcessOverdue,
      fromData: (data) => data as Map<String, dynamic>,
    );
    return res.data ?? const <String, dynamic>{};
  }
}
