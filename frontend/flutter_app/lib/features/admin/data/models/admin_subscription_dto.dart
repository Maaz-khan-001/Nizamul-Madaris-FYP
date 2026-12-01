import '../../../../core/utils/date_formatter.dart';

class AdminSubscriptionDto {
  const AdminSubscriptionDto({
    required this.id,
    required this.tenantId,
    required this.institutionName,
    required this.accountType,
    required this.city,
    required this.status,
    required this.activeStudents,
    required this.dailyRate,
    required this.monthlyEstimate,
    required this.nextBillingDate,
    this.latestInvoiceId,
    this.gracePeriodEndsAt,
    this.subjectType = '',
    this.subjectId = '',
    this.trialEndsAt,
    this.currentPeriodEnd,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String institutionName;
  final String accountType;
  final String city;
  final String status;
  final int activeStudents;
  final double dailyRate;
  final double monthlyEstimate;
  final DateTime? nextBillingDate;
  final String? latestInvoiceId;
  final DateTime? gracePeriodEndsAt;
  final String subjectType;
  final String subjectId;
  final DateTime? trialEndsAt;
  final DateTime? currentPeriodEnd;
  final DateTime? updatedAt;

  DateTime? get effectiveInstitutionEnd =>
      _latestDate([trialEndsAt, currentPeriodEnd, nextBillingDate]);

  bool get isTrial => status == 'trial';
  bool get isActive => status == 'active';
  bool get isGracePeriod => status == 'grace_period';
  bool get isSuspended => status == 'suspended';
  bool get isHybrid => accountType.toLowerCase() == 'hybrid';

  String get statusLabel {
    return '';
  }

  factory AdminSubscriptionDto.fromJson(Map<String, dynamic> json) {
    final rawSnapshot = json['latest_billing_snapshot'];
    final snapshot = rawSnapshot is Map<String, dynamic> ? rawSnapshot : null;
    return AdminSubscriptionDto(
      id: json['id'] as String? ?? '',
      subjectType: json['subject_type'] as String? ?? '',
      subjectId: json['subject_id'] as String? ?? '',
      tenantId:
          json['tenant_id'] as String? ?? json['subject_id'] as String? ?? '',
      institutionName:
          json['institution_name'] as String? ??
          json['institution__name'] as String? ??
          json['subject_name'] as String? ??
          'Unknown Institution',
      accountType:
          json['account_type'] as String? ??
          json['subject_account_type'] as String? ??
          '',
      city: json['city'] as String? ?? json['district'] as String? ?? '—',
      status: json['status'] as String? ?? 'active',
      activeStudents:
          (json['active_students'] as num?)?.toInt() ??
          (snapshot?['active_student_count'] as num?)?.toInt() ??
          0,
      dailyRate:
          _asDouble(json['daily_rate']) ??
          _asDouble(snapshot?['base_rate_pkr']) ??
          0,
      monthlyEstimate:
          _asDouble(json['monthly_estimate']) ??
          _asDouble(snapshot?['final_fee']) ??
          0,
      nextBillingDate: AppDateFormatter.parseUtc(
        json['next_billing_date'] as String? ??
            json['billing_date'] as String? ??
            json['next_billing_at'] as String? ??
            json['trial_ends_at'] as String? ??
            json['current_period_end'] as String?,
      ),
      latestInvoiceId:
          json['latest_invoice_id'] as String? ??
          json['invoice_id'] as String? ??
          json['latest_billing_snapshot_id'] as String?,
      gracePeriodEndsAt: AppDateFormatter.parseUtc(
        json['grace_period_ends_at'] as String?,
      ),
      trialEndsAt: AppDateFormatter.parseUtc(json['trial_ends_at'] as String?),
      currentPeriodEnd: AppDateFormatter.parseUtc(
        json['current_period_end'] as String?,
      ),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'subject_type': subjectType,
    'subject_id': subjectId,
    'tenant_id': tenantId,
    'institution_name': institutionName,
    'account_type': accountType,
    'city': city,
    'status': status,
    'active_students': activeStudents,
    'daily_rate': dailyRate,
    'monthly_estimate': monthlyEstimate,
    'next_billing_date': nextBillingDate?.toIso8601String(),
    if (latestInvoiceId != null) 'latest_invoice_id': latestInvoiceId,
    if (gracePeriodEndsAt != null)
      'grace_period_ends_at': gracePeriodEndsAt?.toIso8601String(),
    if (trialEndsAt != null) 'trial_ends_at': trialEndsAt?.toIso8601String(),
    if (currentPeriodEnd != null)
      'current_period_end': currentPeriodEnd?.toIso8601String(),
  };
}

DateTime? _latestDate(Iterable<DateTime?> values) {
  return null;
}

class AdminBillingSnapshotDto {
  const AdminBillingSnapshotDto({
    required this.id,
    required this.invoiceId,
    required this.tenantId,
    required this.institutionName,
    required this.billingPeriod,
    required this.activeBillableStudents,
    required this.dailyRate,
    required this.snapshotFee,
    required this.dueDate,
    required this.paymentStatus,
    this.paidAt,
    this.adjustments = const [],
  });

  final String id;
  final String invoiceId;
  final String tenantId;
  final String institutionName;
  final String billingPeriod;
  final int activeBillableStudents;
  final double dailyRate;
  final double snapshotFee;
  final DateTime? dueDate;
  final String paymentStatus;
  final DateTime? paidAt;
  final List<AdminBillingAdjustmentDto> adjustments;

  double get currentEffectiveFee {
    if (adjustments.isNotEmpty) {
      return adjustments.first.adjustedFee;
    }
    return snapshotFee;
  }

  bool get isPaid => paymentStatus == 'paid';
  bool get isOverdue => paymentStatus == 'overdue';

  factory AdminBillingSnapshotDto.fromJson(Map<String, dynamic> json) {
    final rawAdj = json['adjustments'] as List<dynamic>? ?? const [];
    final computedFee =
        _asDouble(json['computed_monthly_fee']) ??
        _asDouble(json['snapshot_fee']) ??
        0;
    final adjustment = _asDouble(json['manual_adjustment_pkr']) ?? 0;
    final adjustmentReason = json['manual_adjustment_reason']?.toString() ?? '';
    final parsedAdjustments = rawAdj
        .whereType<Map<String, dynamic>>()
        .map(AdminBillingAdjustmentDto.fromJson)
        .toList();
    if (parsedAdjustments.isEmpty &&
        (adjustment != 0 || adjustmentReason.isNotEmpty)) {
      parsedAdjustments.add(
        AdminBillingAdjustmentDto(
          id: json['id']?.toString() ?? '',
          date: AppDateFormatter.parseUtc(json['created_at']?.toString()),
          adjustedBy: 'Billing Admin',
          originalFee: computedFee,
          adjustedFee: _asDouble(json['final_fee']) ?? computedFee + adjustment,
          reason: adjustmentReason,
        ),
      );
    }
    return AdminBillingSnapshotDto(
      id: json['id'] as String? ?? '',
      invoiceId: json['invoice_id'] as String? ?? json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String? ?? '',
      institutionName:
          json['institution_name'] as String? ??
          json['tenant_name'] as String? ??
          json['tenant__name'] as String? ??
          'Unknown Institution',
      billingPeriod:
          json['billing_period'] as String? ??
          json['snapshot_date'] as String? ??
          'Current Billing Cycle',
      activeBillableStudents:
          (json['active_billable_students'] as num?)?.toInt() ??
          (json['active_student_count'] as num?)?.toInt() ??
          0,
      dailyRate:
          _asDouble(json['daily_rate']) ??
          _asDouble(json['base_rate_pkr']) ??
          0,
      snapshotFee:
          _asDouble(json['snapshot_fee']) ??
          _asDouble(json['computed_monthly_fee']) ??
          0,
      dueDate: AppDateFormatter.parseUtc(json['due_date'] as String?),
      paymentStatus: json['payment_status'] as String? ?? 'not_linked',
      paidAt: AppDateFormatter.parseUtc(json['paid_at'] as String?),
      adjustments: parsedAdjustments,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'invoice_id': invoiceId,
    'tenant_id': tenantId,
    'institution_name': institutionName,
    'billing_period': billingPeriod,
    'active_billable_students': activeBillableStudents,
    'daily_rate': dailyRate,
    'snapshot_fee': snapshotFee,
    'due_date': dueDate?.toIso8601String(),
    'payment_status': paymentStatus,
    if (paidAt != null) 'paid_at': paidAt?.toIso8601String(),
    'adjustments': adjustments.map((a) => a.toJson()).toList(),
  };
}

double? _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

class AdminBillingAdjustmentDto {
  const AdminBillingAdjustmentDto({
    required this.id,
    required this.date,
    required this.adjustedBy,
    required this.originalFee,
    required this.adjustedFee,
    required this.reason,
  });

  final String id;
  final DateTime? date;
  final String adjustedBy;
  final double originalFee;
  final double adjustedFee;
  final String reason;

  factory AdminBillingAdjustmentDto.fromJson(Map<String, dynamic> json) {
    return AdminBillingAdjustmentDto(
      id: json['id'] as String? ?? '',
      date: AppDateFormatter.parseUtc(
        json['date'] as String? ?? json['created_at'] as String?,
      ),
      adjustedBy:
          json['adjusted_by'] as String? ??
          json['admin_name'] as String? ??
          'System Admin',
      originalFee: (json['original_fee'] as num?)?.toDouble() ?? 0.0,
      adjustedFee: (json['adjusted_fee'] as num?)?.toDouble() ?? 0.0,
      reason: json['reason'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date?.toIso8601String(),
    'adjusted_by': adjustedBy,
    'original_fee': originalFee,
    'adjusted_fee': adjustedFee,
    'reason': reason,
  };
}

class AdminAuditLogDto {
  const AdminAuditLogDto({
    required this.id,
    required this.timestamp,
    required this.eventType,
    required this.eventCategory,
    required this.actorId,
    required this.actorName,
    required this.actorRole,
    required this.recordId,
    required this.changeSummary,
    this.payloadJson,
  });

  final String id;
  final DateTime? timestamp;
  final String eventType;
  final String eventCategory;
  final String actorId;
  final String actorName;
  final String actorRole;
  final String recordId;
  final String changeSummary;
  final Map<String, dynamic>? payloadJson;

  factory AdminAuditLogDto.fromJson(Map<String, dynamic> json) {
    final eventType =
        json['action_code'] as String? ??
        json['event_type'] as String? ??
        'system.event';
    final oldValue = json['old_value'];
    final newValue = json['new_value'];
    final reason = json['reason'] as String?;
    final entityType = json['entity_type'] as String? ?? '';
    final summaryParts = <String>[
      if (entityType.isNotEmpty) entityType,
      if (reason != null && reason.trim().isNotEmpty) reason.trim(),
    ];
    final auditPayload = <String, dynamic>{};
    if (entityType.isNotEmpty) auditPayload['entity_type'] = entityType;
    if (oldValue != null) auditPayload['old_value'] = oldValue;
    if (newValue != null) auditPayload['new_value'] = newValue;
    if (reason != null && reason.isNotEmpty) auditPayload['reason'] = reason;
    final tenantId = json['tenant_id'];
    final ipAddress = json['ip_address'];
    if (tenantId != null) auditPayload['tenant_id'] = tenantId;
    if (ipAddress != null) auditPayload['ip_address'] = ipAddress;
    return AdminAuditLogDto(
      id: json['id'] as String? ?? '',
      timestamp: AppDateFormatter.parseUtc(
        json['timestamp'] as String? ?? json['created_at'] as String?,
      ),
      eventType: eventType,
      eventCategory:
          json['event_category'] as String? ?? _inferCategory(eventType),
      actorId:
          json['actor_user_id'] as String? ?? json['actor_id'] as String? ?? '',
      actorName:
          json['actor_name'] as String? ??
          json['actor__full_name'] as String? ??
          json['actor_user_id'] as String? ??
          'System / Automated',
      actorRole:
          json['actor_role'] as String? ??
          json['actor__role'] as String? ??
          'system',
      recordId:
          json['entity_id'] as String? ?? json['record_id'] as String? ?? '',
      changeSummary:
          json['change_summary'] as String? ??
          json['summary'] as String? ??
          (summaryParts.isEmpty ? 'Action executed' : summaryParts.join(' · ')),
      payloadJson:
          json['payload'] as Map<String, dynamic>? ??
          json['metadata'] as Map<String, dynamic>? ??
          auditPayload,
    );
  }

  static String _inferCategory(String eventType) {
    return '';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp?.toIso8601String(),
    'event_type': eventType,
    'event_category': eventCategory,
    'actor_id': actorId,
    'actor_name': actorName,
    'actor_role': actorRole,
    'record_id': recordId,
    'change_summary': changeSummary,
    if (payloadJson != null) 'payload': payloadJson,
  };
}
