import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../providers/app_providers.dart';
import '../../data/models/subscription_dto.dart';
import '../../data/repositories/subscription_repository.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  return SubscriptionRepository(api: ref.watch(apiClientProvider));
});

final tenantSubscriptionProvider = FutureProvider<TenantSubscriptionDto>((ref) {
  return ref.watch(subscriptionRepositoryProvider).getTenantSubscription();
});

final paymentMethodsProvider =
    FutureProvider.autoDispose<List<PaymentMethodOptionDto>>((ref) {
      return ref.watch(subscriptionRepositoryProvider).getPaymentMethods();
    });

final tenantInvoicesProvider = FutureProvider<List<BillingInvoiceDto>>((ref) {
  return ref.watch(subscriptionRepositoryProvider).getTenantInvoices();
});
