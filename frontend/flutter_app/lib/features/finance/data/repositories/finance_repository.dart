import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/finance_dto.dart';

class FinanceRepository {
  const FinanceRepository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<FinanceDashboardDto> getDashboardMetrics({
    String? period,
    String? trackType,
  }) async {
    return FinanceDashboardDto.fromJson(const <String, dynamic>{});
  }

  Future<FinanceIncomeSummaryDto> getIncomeSummary({
    String? period,
    String? trackType,
    String source = 'all',
  }) async {
    return FinanceIncomeSummaryDto.fromJson(const <String, dynamic>{});
  }

  Future<void> closePeriod(String month, {String note = ''}) async {}

  Future<List<FinanceCategoryDto>> getCategories({
    String? kind,
    String? trackType,
  }) async {
    return [];
  }

  Future<List<FinanceIncomeRecordDto>> getIncomeRecords({
    String? categoryId,
    String? dateFrom,
    String? dateTo,
    String? search,
    String? status,
    String? trackType,
    String? source,
  }) async {
    return [];
  }

  Future<FinanceIncomeRecordDto> getIncomeDetail(String id) async {
    return FinanceIncomeRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<FinanceIncomeRecordDto> recordIncome(Map<String, dynamic> data) async {
    return FinanceIncomeRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<Map<String, dynamic>> voidIncome(
    String id, {
    required String reason,
    String mode = 'VOID_ONLY',
    Map<String, dynamic>? replacementData,
  }) async {
    return {};
  }

  Future<List<FinanceExpenseRecordDto>> getExpenseRecords({
    String? categoryId,
    String? dateFrom,
    String? dateTo,
    String? search,
    String? status,
    String? trackType,
  }) async {
    return [];
  }

  Future<FinanceExpenseRecordDto> getExpenseDetail(String id) async {
    return FinanceExpenseRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<FinanceExpenseRecordDto> recordExpense(
    Map<String, dynamic> data,
  ) async {
    return FinanceExpenseRecordDto.fromJson(const <String, dynamic>{});
  }

  Future<Map<String, dynamic>> voidExpense(
    String id, {
    required String reason,
    String mode = 'VOID_ONLY',
    Map<String, dynamic>? replacementData,
  }) async {
    return {};
  }

  Future<List<FinanceDonorDto>> getDonors({
    String? donationType,
    bool? isRecurring,
    String? search,
  }) async {
    return [];
  }

  Future<FinanceDonorDto> getDonorDetail(String id) async {
    return FinanceDonorDto.fromJson(const <String, dynamic>{});
  }

  Future<FinanceDonorDto> createDonor(Map<String, dynamic> data) async {
    return FinanceDonorDto.fromJson(const <String, dynamic>{});
  }

  Future<FinanceDonorDto> updateDonor(
    String id,
    Map<String, dynamic> data,
  ) async {
    return FinanceDonorDto.fromJson(const <String, dynamic>{});
  }

  Future<List<FinanceBudgetDto>> getBudgets({
    String? periodType,
    String? periodLabel,
  }) async {
    return [];
  }

  Future<FinanceBudgetDto> setBudget(Map<String, dynamic> data) async {
    return FinanceBudgetDto.fromJson(const <String, dynamic>{});
  }
}
