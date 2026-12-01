import 'package:flutter/foundation.dart';

double _parseDouble(dynamic v, [double defaultValue = 0.0]) {
  if (v == null) return defaultValue;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? defaultValue;
  return defaultValue;
}

int _parseInt(dynamic v, [int defaultValue = 0]) {
  if (v == null) return defaultValue;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? defaultValue;
  return defaultValue;
}

@immutable
class FeeStructureItemDto {
  const FeeStructureItemDto({
    this.id = '',
    this.feeType = 'monthly_tuition',
    this.customLabel = '',
    this.displayName = '',
    this.amountPkr = 0.0,
    this.frequency = 'monthly',
    this.lateFeeType = 'none',
    this.lateFeeValue = 0.0,
    this.lateFeeGraceDays = 0,
  });

  final String id;
  final String feeType;
  final String customLabel;
  final String displayName;
  final double amountPkr;
  final String frequency;
  final String lateFeeType;
  final double lateFeeValue;
  final int lateFeeGraceDays;

  String get name {
    if (displayName.isNotEmpty) return displayName;
    if (customLabel.isNotEmpty) return customLabel;
    return feeType.replaceAll('_', ' ').toUpperCase();
  }

  factory FeeStructureItemDto.fromJson(Map<String, dynamic> json) {
    return FeeStructureItemDto(
      id: json['id']?.toString() ?? '',
      feeType: json['fee_type']?.toString() ?? 'monthly_tuition',
      customLabel: json['custom_label']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      amountPkr: _parseDouble(json['amount_pkr']),
      frequency: json['frequency']?.toString() ?? 'monthly',
      lateFeeType: json['late_fee_type']?.toString() ?? 'none',
      lateFeeValue: _parseDouble(json['late_fee_value']),
      lateFeeGraceDays: _parseInt(json['late_fee_grace_days']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fee_type': feeType,
    'custom_label': customLabel,
    'display_name': displayName,
    'amount_pkr': amountPkr,
    'frequency': frequency,
    'late_fee_type': lateFeeType,
    'late_fee_value': lateFeeValue,
    'late_fee_grace_days': lateFeeGraceDays,
  };
}

@immutable
class FeeStructureDto {
  const FeeStructureDto({
    this.id = '',
    this.name = '',
    this.nameUr = '',
    this.description = '',
    this.status = 'active',
    this.trackType = 'madrasa',
    this.programmeId,
    this.darjaId,
    this.darjaName,
    this.schoolClassId,
    this.schoolClassName,
    this.schoolSectionId,
    this.schoolSectionName,
    this.items = const [],
    this.createdByName = '',
    this.createdAt = '',
  });

  final String id;
  final String name;
  final String nameUr;
  final String description;
  final String status;
  final String trackType;
  final String? programmeId;
  final String? darjaId;
  final String? darjaName;
  final String? schoolClassId;
  final String? schoolClassName;
  final String? schoolSectionId;
  final String? schoolSectionName;
  final List<FeeStructureItemDto> items;
  final String createdByName;
  final String createdAt;

  bool get isActive => status == 'active';

  double get totalAmountPkr =>
      items.fold(0.0, (sum, item) => sum + item.amountPkr);

  String get frequencyLabel {
    if (items.isEmpty) return 'One-time';
    return items.first.frequency.replaceAll('_', ' ').toUpperCase();
  }

  String get primaryFeeType {
    if (items.isEmpty) return 'General';
    return items.first.feeType.replaceAll('_', ' ').toUpperCase();
  }

  factory FeeStructureDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return FeeStructureDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      nameUr: json['name_ur']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      trackType: json['track_type']?.toString() ?? 'madrasa',
      programmeId: (json['programme'] ?? json['programme_id'])?.toString(),
      darjaId: (json['darja'] ?? json['darja_id'])?.toString(),
      darjaName: json['darja_name']?.toString(),
      schoolClassId: (json['school_class'] ?? json['school_class_id'])
          ?.toString(),
      schoolClassName: json['school_class_name']?.toString(),
      schoolSectionId: (json['school_section'] ?? json['school_section_id'])
          ?.toString(),
      schoolSectionName: json['school_section_name']?.toString(),
      items: rawItems
          .map((e) => FeeStructureItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdByName: json['created_by_name']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'name_ur': nameUr,
    'description': description,
    'status': status,
    'track_type': trackType,
    'programme': programmeId,
    'darja': darjaId,
    'darja_name': darjaName,
    'school_class': schoolClassId,
    'school_class_name': schoolClassName,
    'school_section': schoolSectionId,
    'school_section_name': schoolSectionName,
    'items': items.map((item) => item.toJson()).toList(),
    'created_by_name': createdByName,
    'created_at': createdAt,
  };
}

@immutable
class FeeAssignmentDto {
  const FeeAssignmentDto({
    this.id = '',
    this.studentId = '',
    this.studentName = '',
    this.studentCode = '',
    this.feeStructureItemId = '',
    this.feeStructureName = '',
    this.feeTypeName = '',
    this.overrideAmountPkr,
    this.effectiveFrom = '',
    this.status = 'active',
    this.assignedByName = '',
    this.assignedAt = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String feeStructureItemId;
  final String feeStructureName;
  final String feeTypeName;
  final double? overrideAmountPkr;
  final String effectiveFrom;
  final String status;
  final String assignedByName;
  final String assignedAt;

  factory FeeAssignmentDto.fromJson(Map<String, dynamic> json) {
    return FeeAssignmentDto(
      id: json['id']?.toString() ?? '',
      studentId: json['tenant_student']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? '',
      studentCode: json['student_code']?.toString() ?? '',
      feeStructureItemId: json['fee_structure_item']?.toString() ?? '',
      feeStructureName: json['fee_structure_name']?.toString() ?? '',
      feeTypeName: json['fee_type_name']?.toString() ?? '',
      overrideAmountPkr: json['override_amount_pkr'] != null
          ? _parseDouble(json['override_amount_pkr'])
          : null,
      effectiveFrom: json['effective_from']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      assignedByName: json['assigned_by_name']?.toString() ?? '',
      assignedAt: json['assigned_at']?.toString() ?? '',
    );
  }
}

@immutable
class FeeInstallmentDto {
  const FeeInstallmentDto({
    this.id = '',
    this.sequence = 1,
    this.amountPkr = 0.0,
    this.amountPaidPkr = 0.0,
    this.dueDate = '',
    this.status = 'pending',
    this.notes = '',
  });

  final String id;
  final int sequence;
  final double amountPkr;
  final double amountPaidPkr;
  final String dueDate;
  final String status;
  final String notes;

  double get balanceDue => (amountPkr - amountPaidPkr).clamp(0.0, amountPkr);
  bool get isPaid => status == 'paid';

  factory FeeInstallmentDto.fromJson(Map<String, dynamic> json) {
    return FeeInstallmentDto(
      id: json['id']?.toString() ?? '',
      sequence: _parseInt(json['sequence'], 1),
      amountPkr: _parseDouble(json['amount_pkr']),
      amountPaidPkr: _parseDouble(json['amount_paid_pkr']),
      dueDate: json['due_date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sequence': sequence,
    'amount_pkr': amountPkr.toStringAsFixed(2),
    'due_date': dueDate,
    'notes': notes,
  };
}

@immutable
class FeeDueRecordDto {
  const FeeDueRecordDto({
    this.id = '',
    this.studentId = '',
    this.studentName = '',
    this.studentCode = '',
    this.feeAssignmentId = '',
    this.feeItemName = '',
    this.feeType = '',
    this.dueDate = '',
    this.periodLabel = '',
    this.amountDuePkr = 0.0,
    this.lateFeePkr = 0.0,
    this.discountPkr = 0.0,
    this.amountPaidPkr = 0.0,
    this.status = 'due',
    this.installments = const [],
  });

  final String id;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String feeAssignmentId;
  final String feeItemName;
  final String feeType;
  final String dueDate;
  final String periodLabel;
  final double amountDuePkr;
  final double lateFeePkr;
  final double discountPkr;
  final double amountPaidPkr;
  final String status;
  final List<FeeInstallmentDto> installments;

  String get feeStructureName => feeItemName;

  double get totalDuePkr => amountDuePkr + lateFeePkr;
  double get netPayablePkr =>
      (totalDuePkr - discountPkr).clamp(0.0, double.infinity);
  double get balanceDuePkr =>
      (netPayablePkr - amountPaidPkr).clamp(0.0, double.infinity);

  bool get isOverdue => status == 'overdue';
  bool get isPaid => status == 'paid';
  bool get isPartiallyPaid => status == 'partially_paid';
  bool get isWaived => status == 'waived';

  factory FeeDueRecordDto.fromJson(Map<String, dynamic> json) {
    final rawInst = json['installments'] as List<dynamic>? ?? [];
    return FeeDueRecordDto(
      id: json['id']?.toString() ?? '',
      studentId: json['tenant_student']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? '',
      studentCode: json['student_code']?.toString() ?? '',
      feeAssignmentId: json['fee_assignment']?.toString() ?? '',
      feeItemName: json['fee_item_name']?.toString() ?? '',
      feeType: json['fee_type']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      periodLabel: json['period_label']?.toString() ?? '',
      amountDuePkr: _parseDouble(
        json['amount_due_pkr'] ?? json['base_amount_pkr'],
      ),
      lateFeePkr: _parseDouble(json['late_fee_pkr']),
      discountPkr: _parseDouble(json['discount_pkr']),
      amountPaidPkr: _parseDouble(json['amount_paid_pkr']),
      status: json['status']?.toString() ?? 'due',
      installments: rawInst
          .map((e) => FeeInstallmentDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

@immutable
class FeeCollectionDto {
  const FeeCollectionDto({
    this.id = '',
    this.receiptNumber = '',
    this.receiptSerial,
    this.fatherName = '',
    this.madrasaName = '',
    this.studentId = '',
    this.studentName = '',
    this.studentCode = '',
    this.feeDueRecordId = '',
    this.installmentId,
    this.amountReceivedPkr = 0.0,
    this.paymentMethod = 'cash',
    this.paidOn = '',
    this.referenceNumber = '',
    this.notes = '',
    this.status = 'posted',
    this.receivedByName = '',
    this.voidReason = '',
    this.createdAt = '',
  });

  final String id;
  final String receiptNumber;

  final int? receiptSerial;
  final String fatherName;
  final String madrasaName;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String feeDueRecordId;
  final String? installmentId;
  final double amountReceivedPkr;
  final String paymentMethod;
  final String paidOn;
  final String referenceNumber;
  final String notes;
  final String status;
  final String receivedByName;
  final String voidReason;
  final String createdAt;

  bool get isVoided => status == 'voided';
  double get amountPaidPkr => amountReceivedPkr;

  factory FeeCollectionDto.fromJson(Map<String, dynamic> json) {
    return FeeCollectionDto(
      id: json['id']?.toString() ?? '',
      receiptNumber: json['receipt_number']?.toString() ?? '',
      receiptSerial: json['receipt_serial'] is num
          ? (json['receipt_serial'] as num).toInt()
          : int.tryParse(json['receipt_serial']?.toString() ?? ''),
      fatherName: json['father_name']?.toString() ?? '',
      madrasaName: json['madrasa_name']?.toString() ?? '',
      studentId: json['tenant_student']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? '',
      studentCode: json['student_code']?.toString() ?? '',
      feeDueRecordId: json['fee_due_record']?.toString() ?? '',
      installmentId: json['fee_installment']?.toString(),
      amountReceivedPkr: _parseDouble(
        json['amount_received_pkr'] ?? json['amount_paid_pkr'],
      ),
      paymentMethod: json['payment_method']?.toString() ?? 'cash',
      paidOn: json['paid_on']?.toString() ?? '',
      referenceNumber: json['reference_number']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      status: json['status']?.toString() ?? 'posted',
      receivedByName: json['received_by_name']?.toString() ?? '',
      voidReason: json['void_reason']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

@immutable
class FeeDiscountDto {
  const FeeDiscountDto({
    this.id = '',
    this.studentId = '',
    this.studentName = '',
    this.studentCode = '',
    this.feeDueRecordId = '',
    this.feeTypeName = '',
    this.discountType = 'flat_amount',
    this.discountValue = 0.0,
    this.reason = '',
    this.status = 'applied',
    this.appliedByName = '',
    this.appliedAt = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String feeDueRecordId;
  final String feeTypeName;
  final String discountType;
  final double discountValue;
  final String reason;
  final String status;
  final String appliedByName;
  final String appliedAt;

  bool get isFullWaiver => discountType == 'full_waiver';
  bool get isPercentage => discountType == 'percentage';
  bool get isVoided => status == 'voided';

  String get typeLabel {
    return '';
  }

  factory FeeDiscountDto.fromJson(Map<String, dynamic> json) {
    return FeeDiscountDto(
      id: json['id']?.toString() ?? '',
      studentId: json['tenant_student']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? '',
      studentCode: json['student_code']?.toString() ?? '',
      feeDueRecordId: json['fee_due_record']?.toString() ?? '',
      feeTypeName: json['fee_type_name']?.toString() ?? '',
      discountType: json['discount_type']?.toString() ?? 'flat_amount',
      discountValue: _parseDouble(
        json['discount_value'] ?? json['percentage'] ?? json['amount_pkr'],
      ),
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'applied',
      appliedByName: json['applied_by_name']?.toString() ?? '',
      appliedAt: json['created_at']?.toString() ?? '',
    );
  }
}

@immutable
class FeeDefaulterDto {
  const FeeDefaulterDto({
    this.studentId = '',
    this.studentName = '',
    this.studentCode = '',
    this.scopeName = '',
    this.guardianPhone = '',
    this.totalOverduePkr = 0.0,
    this.lateFeeAppliedPkr = 0.0,
    this.daysOverdue = 0,
    this.dueRecordsCount = 1,
  });

  final String studentId;
  final String studentName;
  final String studentCode;
  final String scopeName;
  final String guardianPhone;
  final double totalOverduePkr;
  final double lateFeeAppliedPkr;
  final int daysOverdue;
  final int dueRecordsCount;

  factory FeeDefaulterDto.fromJson(Map<String, dynamic> json) {
    return FeeDefaulterDto(
      studentId: json['student_id']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? '',
      studentCode: json['student_code']?.toString() ?? '',
      scopeName: json['scope_name']?.toString() ?? 'General',
      guardianPhone: json['guardian_phone']?.toString() ?? '',
      totalOverduePkr: _parseDouble(json['total_overdue_pkr']),
      lateFeeAppliedPkr: _parseDouble(json['late_fee_applied_pkr']),
      daysOverdue: _parseInt(json['days_overdue']),
      dueRecordsCount: _parseInt(json['due_records_count'], 1),
    );
  }
}

@immutable
class FeeDarjaSummaryDto {
  const FeeDarjaSummaryDto({
    this.scopeName = '',
    this.totalBilledPkr = 0.0,
    this.totalCollectedPkr = 0.0,
    this.totalPendingPkr = 0.0,
    this.totalOverduePkr = 0.0,
    this.collectionRate = 0.0,
    this.defaultersCount = 0,
  });

  final String scopeName;
  final double totalBilledPkr;
  final double totalCollectedPkr;
  final double totalPendingPkr;
  final double totalOverduePkr;
  final double collectionRate;
  final int defaultersCount;

  factory FeeDarjaSummaryDto.fromJson(Map<String, dynamic> json) {
    return FeeDarjaSummaryDto(
      scopeName: json['scope_name']?.toString() ?? '',
      totalBilledPkr: _parseDouble(
        json['total_billed_pkr'] ?? json['total_billed'],
      ),
      totalCollectedPkr: _parseDouble(
        json['total_collected_pkr'] ?? json['total_collected'],
      ),
      totalPendingPkr: _parseDouble(
        json['total_pending_pkr'] ?? json['total_pending'],
      ),
      totalOverduePkr: _parseDouble(
        json['total_overdue_pkr'] ?? json['total_overdue'],
      ),
      collectionRate: _parseDouble(json['collection_rate']),
      defaultersCount: _parseInt(json['defaulters_count']),
    );
  }
}

@immutable
class FeeCollectionTrendDto {
  const FeeCollectionTrendDto({
    this.periodLabel = '',
    this.collectedPkr = 0.0,
    this.pendingPkr = 0.0,
    this.overduePkr = 0.0,
  });

  final String periodLabel;
  final double collectedPkr;
  final double pendingPkr;
  final double overduePkr;

  factory FeeCollectionTrendDto.fromJson(Map<String, dynamic> json) {
    return FeeCollectionTrendDto(
      periodLabel: json['period_label']?.toString() ?? '',
      collectedPkr: _parseDouble(json['collected_pkr']),
      pendingPkr: _parseDouble(json['pending_pkr']),
      overduePkr: _parseDouble(json['overdue_pkr']),
    );
  }
}

@immutable
class FeeAnalyticsDto {
  const FeeAnalyticsDto({
    this.totalCollectedPkr = 0.0,
    this.totalPendingPkr = 0.0,
    this.totalOverduePkr = 0.0,
    this.collectionPercentage = 0.0,
    this.defaultersCount = 0,
    this.defaulters = const [],
    this.darjaSummaries = const [],
    this.trends = const [],
  });

  final double totalCollectedPkr;
  final double totalPendingPkr;
  final double totalOverduePkr;
  final double collectionPercentage;
  final int defaultersCount;
  final List<FeeDefaulterDto> defaulters;
  final List<FeeDarjaSummaryDto> darjaSummaries;
  final List<FeeCollectionTrendDto> trends;

  factory FeeAnalyticsDto.fromJson(Map<String, dynamic> json) {
    final rawDefaulters = json['defaulters'] as List<dynamic>? ?? [];
    final rawDarja = json['darja_summaries'] as List<dynamic>? ?? [];
    final rawTrends = json['trends'] as List<dynamic>? ?? [];

    return FeeAnalyticsDto(
      totalCollectedPkr: _parseDouble(json['total_collected_pkr']),
      totalPendingPkr: _parseDouble(json['total_pending_pkr']),
      totalOverduePkr: _parseDouble(json['total_overdue_pkr']),
      collectionPercentage: _parseDouble(json['collection_percentage']),
      defaultersCount: _parseInt(json['defaulters_count']),
      defaulters: rawDefaulters
          .map((e) => FeeDefaulterDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      darjaSummaries: rawDarja
          .map((e) => FeeDarjaSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      trends: rawTrends
          .map((e) => FeeCollectionTrendDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
