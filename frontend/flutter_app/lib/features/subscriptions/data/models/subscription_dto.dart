import '../../../../../core/utils/date_formatter.dart';

double _money(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _date(Object? value) => AppDateFormatter.parseUtc(value?.toString());

class BillingSnapshotDto {
  const BillingSnapshotDto({
    required this.id,
    required this.snapshotDate,
    required this.activeStudentCount,
    required this.institutionType,
    required this.baseRatePkr,
    required this.daysInCycle,
    required this.computedMonthlyFee,
    required this.manualAdjustmentPkr,
    required this.manualAdjustmentReason,
    required this.finalFee,
    required this.createdAt,
    this.tenantId,
    this.tenantName,
    this.subscriptionId,
  });

  final String id;
  final DateTime? snapshotDate;
  final int activeStudentCount;
  final String institutionType;
  final double baseRatePkr;
  final int daysInCycle;
  final double computedMonthlyFee;
  final double manualAdjustmentPkr;
  final String manualAdjustmentReason;
  final double finalFee;
  final DateTime? createdAt;
  final String? tenantId;
  final String? tenantName;
  final String? subscriptionId;

  factory BillingSnapshotDto.fromJson(Map<String, dynamic> json) {
    return BillingSnapshotDto(
      id: json['id']?.toString() ?? '',
      snapshotDate: _date(json['snapshot_date']),
      activeStudentCount: (json['active_student_count'] as num?)?.toInt() ?? 0,
      institutionType: json['institution_type']?.toString() ?? '',
      baseRatePkr: _money(json['base_rate_pkr']),
      daysInCycle: (json['days_in_cycle'] as num?)?.toInt() ?? 0,
      computedMonthlyFee: _money(json['computed_monthly_fee']),
      manualAdjustmentPkr: _money(json['manual_adjustment_pkr']),
      manualAdjustmentReason:
          json['manual_adjustment_reason']?.toString() ?? '',
      finalFee: _money(json['final_fee']),
      createdAt: _date(json['created_at']),
      tenantId: json['tenant_id']?.toString(),
      tenantName: json['tenant_name']?.toString(),
      subscriptionId: json['subscription_id']?.toString(),
    );
  }
}

class TenantSubscriptionDto {
  const TenantSubscriptionDto({
    required this.id,
    required this.status,
    required this.planName,
    required this.trialEndsAt,
    required this.currentPeriodStart,
    required this.currentPeriodEnd,
    required this.nextBillingAt,
    required this.upcomingFee,
    required this.lastSnapshot,
    this.upcomingBillingPreview,
  });

  final String id;
  final String status;
  final String planName;
  final DateTime? trialEndsAt;
  final DateTime? currentPeriodStart;
  final DateTime? currentPeriodEnd;
  final DateTime? nextBillingAt;
  final double? upcomingFee;
  final BillingSnapshotDto? lastSnapshot;
  final BillingSnapshotDto? upcomingBillingPreview;

  factory TenantSubscriptionDto.fromJson(Map<String, dynamic> json) {
    final rawUpcoming = json['upcoming_fee'];
    final rawSnapshot = json['last_snapshot'];
    final rawPreview = json['upcoming_billing_preview'];
    return TenantSubscriptionDto(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'inactive',
      planName: json['plan_name']?.toString() ?? 'Institution subscription',
      trialEndsAt: _date(json['trial_ends_at']),
      currentPeriodStart: _date(json['current_period_start']),
      currentPeriodEnd: _date(json['current_period_end']),
      nextBillingAt: _date(json['next_billing_at']),
      upcomingFee: rawUpcoming == null ? null : _money(rawUpcoming),
      lastSnapshot: rawSnapshot is Map<String, dynamic>
          ? BillingSnapshotDto.fromJson(rawSnapshot)
          : null,
      upcomingBillingPreview: rawPreview is Map<String, dynamic>
          ? BillingSnapshotDto.fromJson(rawPreview)
          : null,
    );
  }
}

class InvoiceLineItemDto {
  const InvoiceLineItemDto({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
  });

  final String description;
  final double quantity;
  final double unitPrice;
  final double amount;

  factory InvoiceLineItemDto.fromJson(Map<String, dynamic> json) {
    return InvoiceLineItemDto(
      description: json['description']?.toString() ?? '',
      quantity: _money(json['quantity']),
      unitPrice: _money(json['unit_price']),
      amount: _money(json['amount']),
    );
  }
}

class BillingInvoiceDto {
  const BillingInvoiceDto({
    required this.id,
    required this.invoiceNumber,
    required this.invoiceType,
    required this.periodStart,
    required this.periodEnd,
    required this.amountDue,
    required this.amountPaid,
    required this.currency,
    required this.status,
    required this.issuedAt,
    required this.dueAt,
    required this.paidAt,
    required this.createdAt,
    required this.lineItems,
  });

  final String id;
  final String invoiceNumber;
  final String invoiceType;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final double amountDue;
  final double amountPaid;
  final String currency;
  final String status;
  final DateTime? issuedAt;
  final DateTime? dueAt;
  final DateTime? paidAt;
  final DateTime? createdAt;
  final List<InvoiceLineItemDto> lineItems;

  bool get canDownloadReceipt => status == 'paid';

  factory BillingInvoiceDto.fromJson(Map<String, dynamic> json) {
    final rawLines = json['line_items'] as List<dynamic>? ?? const [];
    return BillingInvoiceDto(
      id: json['id']?.toString() ?? '',
      invoiceNumber: json['invoice_number']?.toString() ?? '',
      invoiceType: json['invoice_type']?.toString() ?? '',
      periodStart: _date(json['period_start']),
      periodEnd: _date(json['period_end']),
      amountDue: _money(json['amount_due']),
      amountPaid: _money(json['amount_paid']),
      currency: json['currency']?.toString() ?? 'PKR',
      status: json['status']?.toString() ?? 'draft',
      issuedAt: _date(json['issued_at']),
      dueAt: _date(json['due_at']),
      paidAt: _date(json['paid_at']),
      createdAt: _date(json['created_at']),
      lineItems: rawLines
          .whereType<Map<String, dynamic>>()
          .map(InvoiceLineItemDto.fromJson)
          .toList(),
    );
  }
}

class PaymentStartDto {
  const PaymentStartDto({
    required this.paymentAttemptId,
    required this.redirectUrl,
    required this.checkoutMode,
    this.amount,
    this.currency,
    this.invoiceId,
  });

  final String paymentAttemptId;
  final String redirectUrl;
  final String checkoutMode;
  final double? amount;
  final String? currency;
  final String? invoiceId;

  bool get isSandbox => checkoutMode == 'sandbox';

  factory PaymentStartDto.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    return PaymentStartDto(
      paymentAttemptId: json['payment_attempt_id']?.toString() ?? '',
      redirectUrl: json['redirect_url']?.toString() ?? '',
      checkoutMode: json['checkout_mode']?.toString() ?? 'redirect',
      amount: rawAmount == null ? null : _money(rawAmount),
      currency: json['currency']?.toString(),
      invoiceId: json['invoice_id']?.toString(),
    );
  }
}

class PaymentConfirmResultDto {
  const PaymentConfirmResultDto({
    required this.status,
    required this.invoiceId,
    required this.transactionId,
    required this.amount,
    this.currency = 'PKR',
  });

  final String status;
  final String invoiceId;
  final String transactionId;
  final double amount;
  final String currency;

  factory PaymentConfirmResultDto.fromJson(Map<String, dynamic> json) {
    return PaymentConfirmResultDto(
      status: json['status']?.toString() ?? 'paid',
      invoiceId: json['invoice_id']?.toString() ?? '',
      transactionId: json['transaction_id']?.toString() ?? '',
      amount: _money(json['amount']),
      currency: json['currency']?.toString() ?? 'PKR',
    );
  }
}

class PaymentAttemptStatusDto {
  const PaymentAttemptStatusDto({
    required this.status,
    required this.invoiceId,
  });

  final String status;
  final String invoiceId;
  bool get isPaid => status == 'succeeded';

  factory PaymentAttemptStatusDto.fromJson(Map<String, dynamic> json) =>
      PaymentAttemptStatusDto(
        status: json['status']?.toString() ?? 'pending',
        invoiceId: json['invoice_id']?.toString() ?? '',
      );
}

class PaymentMethodOptionDto {
  const PaymentMethodOptionDto({required this.code, required this.enabled});

  final String code;
  final bool enabled;

  factory PaymentMethodOptionDto.fromJson(Map<String, dynamic> json) =>
      PaymentMethodOptionDto(
        code: json['code']?.toString() ?? '',
        enabled: json['enabled'] == true,
      );
}

class ReceiptLinkDto {
  const ReceiptLinkDto({required this.signedUrl});

  final String signedUrl;

  factory ReceiptLinkDto.fromJson(Map<String, dynamic> json) =>
      ReceiptLinkDto(signedUrl: json['signed_url']?.toString() ?? '');
}
