import '../../../../../core/constants/api_endpoints.dart';
import '../../../../../core/network/api_client.dart';
import '../models/subscription_dto.dart';

class SubscriptionRepository {
  const SubscriptionRepository({required this.api});

  final ApiClient api;

  Future<TenantSubscriptionDto> getTenantSubscription() async {
    return TenantSubscriptionDto.fromJson(const <String, dynamic>{});
  }

  Future<List<BillingInvoiceDto>> getTenantInvoices() async {
    return [];
  }

  Future<PaymentStartDto> startTenantPayment(String paymentMethod) async {
    return PaymentStartDto.fromJson(const <String, dynamic>{});
  }

  Future<List<PaymentMethodOptionDto>> getPaymentMethods() async {
    return [];
  }

  Future<ReceiptLinkDto> getTenantReceipt(String invoiceId) async {
    final response = await api.get<ReceiptLinkDto>(
      ApiEndpoints.tenantBillingReceipt(invoiceId),
      fromData: (data) => ReceiptLinkDto.fromJson(data as Map<String, dynamic>),
    );
    return response.data!;
  }

  Future<PaymentConfirmResultDto> confirmPaymentAttempt(
    String paymentAttemptId,
  ) async {
    return PaymentConfirmResultDto.fromJson(const <String, dynamic>{});
  }

  Future<PaymentAttemptStatusDto> getPaymentAttemptStatus(
    String paymentAttemptId,
  ) async {
    return PaymentAttemptStatusDto.fromJson(const <String, dynamic>{});
  }
}
