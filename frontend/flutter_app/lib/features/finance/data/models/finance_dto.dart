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
class FinanceCategoryDto {
  const FinanceCategoryDto({
    required this.id,
    required this.name,
    this.urduName = '',
    required this.kind,
    this.code = '',
    this.isCustom = false,
    this.isActive = true,
    this.trackType = 'COMBINED',
  });

  final String id;
  final String name;
  final String urduName;
  final String kind;
  final String code;
  final bool isCustom;
  final bool isActive;
  final String trackType;

  factory FinanceCategoryDto.fromJson(Map<String, dynamic> json) {
    return FinanceCategoryDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      urduName: json['urdu_name']?.toString() ?? '',
      kind: json['kind']?.toString() ?? 'INCOME',
      code: json['code']?.toString() ?? '',
      isCustom: json['is_custom'] == true,
      isActive: json['is_active'] != false,
      trackType: (json['track_type']?.toString() ?? 'COMBINED').toUpperCase(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'urdu_name': urduName,
    'kind': kind,
    'code': code,
    'is_custom': isCustom,
    'is_active': isActive,
    'track_type': trackType.toLowerCase(),
  };
}

@immutable
class FinanceDonorDto {
  const FinanceDonorDto({
    required this.id,
    this.name = '',
    this.phone = '',
    this.address = '',
    this.email = '',
    this.donationType = 'GENERAL',
    this.purpose = '',
    this.isRecurring = false,
    this.notes = '',
    this.totalDonated = 0.0,
    this.donationCount = 0,
    this.lastDonationDate,
    this.utilizationRecord = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final String email;
  final String donationType;
  final String purpose;
  final bool isRecurring;
  final String notes;
  final double totalDonated;
  final int donationCount;
  final String? lastDonationDate;
  final String utilizationRecord;
  final String? createdAt;
  final String? updatedAt;

  bool get isAnonymous =>
      name.trim().isEmpty ||
      name.trim().toLowerCase() == 'anonymous' ||
      name.trim() == 'گمنام';
  String get displayName => isAnonymous ? 'Anonymous · گمنام' : name;
  String get displayUrduName => isAnonymous ? 'گمنام' : name;

  factory FinanceDonorDto.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> raw =
        (json.containsKey('donor') && json['donor'] is Map<String, dynamic>)
        ? json['donor'] as Map<String, dynamic>
        : json;

    final rawName =
        raw['name']?.toString() ?? raw['display_name']?.toString() ?? '';
    final rawPhone =
        raw['contact_phone']?.toString() ?? raw['phone']?.toString() ?? '';
    final rawAddress = raw['address']?.toString() ?? '';
    final rawEmail = raw['email']?.toString() ?? '';
    final rawType =
        (raw['default_donation_type']?.toString() ??
                raw['donation_type']?.toString() ??
                'GENERAL')
            .toUpperCase();
    final rawNotes =
        raw['notes']?.toString() ?? raw['purpose']?.toString() ?? '';
    final rawPurpose =
        raw['purpose']?.toString() ?? raw['notes']?.toString() ?? '';

    return FinanceDonorDto(
      id: raw['id']?.toString() ?? '',
      name: rawName,
      phone: rawPhone,
      address: rawAddress,
      email: rawEmail,
      donationType: rawType,
      purpose: rawPurpose,
      isRecurring: raw['is_recurring'] == true,
      notes: rawNotes,
      totalDonated: _parseDouble(
        raw['total_donated'] ?? raw['total_donated_amount'],
      ),
      donationCount: _parseInt(raw['donation_count'] ?? raw['donations_count']),
      lastDonationDate: raw['last_donation_date']?.toString(),
      utilizationRecord: raw['utilization_record']?.toString() ?? '',
      createdAt: raw['created_at']?.toString(),
      updatedAt: raw['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'contact_phone': phone,
    'address': address,
    'email': email,
    'donation_type': donationType,
    'default_donation_type': donationType.toLowerCase(),
    'purpose': purpose,
    'is_recurring': isRecurring,
    'notes': notes,
    'utilization_record': utilizationRecord,
  };
}

@immutable
class FinanceIncomeRecordDto {
  const FinanceIncomeRecordDto({
    required this.id,
    required this.amount,
    required this.category,
    this.categoryName = '',
    this.categoryUrduName = '',
    this.categoryCode = '',
    this.trackType = 'MADRASA',
    this.dateReceived,
    this.recordedDate = '',
    this.isDateUnknown = false,
    this.receivedBy,
    this.receivedByName,
    this.paymentMethod = 'UNKNOWN',
    this.referenceNumber = '',
    this.description = '',
    this.attachment,
    this.donor,
    this.donorName,
    this.feeCollection,
    this.status = 'ACTIVE',
    this.voidedAt,
    this.voidReason = '',
    this.createdBy,
    this.createdByName,
    this.createdAt = '',
  });

  final String id;
  final double amount;
  final String category;
  final String categoryName;
  final String categoryUrduName;
  final String categoryCode;
  final String trackType;
  final String? dateReceived;
  final String recordedDate;
  final bool isDateUnknown;
  final String? receivedBy;
  final String? receivedByName;
  final String paymentMethod;
  final String referenceNumber;
  final String description;
  final String? attachment;
  final String? donor;
  final String? donorName;
  final String? feeCollection;
  final String status;
  final String? voidedAt;
  final String voidReason;
  final String? createdBy;
  final String? createdByName;
  final String createdAt;

  bool get isVoid => const {'void', 'voided'}.contains(status.toLowerCase());

  factory FinanceIncomeRecordDto.fromJson(Map<String, dynamic> json) {
    return FinanceIncomeRecordDto(
      id: json['id']?.toString() ?? '',
      amount: _parseDouble(json['amount'] ?? json['amount_pkr']),
      category: json['category'] is Map
          ? (json['category']['id']?.toString() ?? '')
          : (json['category']?.toString() ??
                json['category_id']?.toString() ??
                ''),
      categoryName:
          json['category_name']?.toString() ??
          (json['category'] is Map
              ? json['category']['name']?.toString() ?? ''
              : ''),
      categoryUrduName:
          json['category_urdu_name']?.toString() ??
          (json['category'] is Map
              ? json['category']['urdu_name']?.toString() ?? ''
              : ''),
      categoryCode:
          json['category_code']?.toString() ??
          (json['category'] is Map
              ? json['category']['code']?.toString() ?? ''
              : ''),
      trackType: (json['track_type']?.toString() ?? 'MADRASA').toUpperCase(),
      dateReceived:
          json['date_received']?.toString() ?? json['received_on']?.toString(),
      recordedDate:
          json['recorded_date']?.toString() ??
          json['recorded_on']?.toString() ??
          '',
      isDateUnknown: json['is_date_unknown'] == true,
      receivedBy: json['received_by'] is Map
          ? (json['received_by']['id']?.toString() ?? '')
          : (json['received_by']?.toString() ??
                json['received_by_id']?.toString()),
      receivedByName:
          json['received_by_name']?.toString() ??
          (json['received_by'] is Map
              ? json['received_by']['name']?.toString()
              : null),
      paymentMethod: json['payment_method']?.toString() ?? 'UNKNOWN',
      referenceNumber: json['reference_number']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      attachment:
          json['attachment']?.toString() ??
          json['receipt_file_url']?.toString(),
      donor: json['donor'] is Map
          ? (json['donor']['id']?.toString() ?? '')
          : (json['donor']?.toString() ?? json['donor_id']?.toString()),
      donorName:
          json['donor_name']?.toString() ??
          (json['donor'] is Map ? json['donor']['name']?.toString() : null),
      feeCollection: json['fee_collection']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
      voidedAt: json['voided_at']?.toString(),
      voidReason: json['void_reason']?.toString() ?? '',
      createdBy: json['created_by'] is Map
          ? (json['created_by']['id']?.toString() ?? '')
          : (json['created_by']?.toString() ??
                json['created_by_id']?.toString()),
      createdByName:
          json['created_by_name']?.toString() ??
          (json['created_by'] is Map
              ? json['created_by']['name']?.toString()
              : null),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount_pkr': amount,
    'track_type': trackType.toLowerCase(),
    'category_id': category,
    'category_name': categoryName,
    'category_urdu_name': categoryUrduName,
    'category_code': categoryCode,
    'received_on': dateReceived,
    'recorded_on': recordedDate,
    'received_date_known': !isDateUnknown,
    'received_by': receivedBy,
    'received_by_name': receivedByName,
    'payment_method': paymentMethod,
    'reference_number': referenceNumber,
    'description': description,
    'donor_id': donor,
    'donor_name': donorName,
    'fee_collection': feeCollection,
    'status': status,
    'void_reason': voidReason,
    'created_by': createdBy,
    'created_by_name': createdByName,
    'created_at': createdAt,
  };
}

@immutable
class FinanceExpenseRecordDto {
  const FinanceExpenseRecordDto({
    required this.id,
    required this.amount,
    required this.category,
    this.categoryName = '',
    this.categoryUrduName = '',
    this.categoryCode = '',
    this.trackType = 'MADRASA',
    this.spentOnDate,
    this.recordedDate = '',
    this.isDateUnknown = false,
    this.approvedBy,
    this.approvedByName,
    this.paymentMethod = 'UNKNOWN',
    this.referenceNumber = '',
    this.description = '',
    this.attachment,
    this.status = 'ACTIVE',
    this.voidedAt,
    this.voidReason = '',
    this.createdBy,
    this.createdByName,
    this.createdAt = '',
  });

  final String id;
  final double amount;
  final String category;
  final String categoryName;
  final String categoryUrduName;
  final String categoryCode;
  final String trackType;
  final String? spentOnDate;
  final String recordedDate;
  final bool isDateUnknown;
  final String? approvedBy;
  final String? approvedByName;
  final String paymentMethod;
  final String referenceNumber;
  final String description;
  final String? attachment;
  final String status;
  final String? voidedAt;
  final String voidReason;
  final String? createdBy;
  final String? createdByName;
  final String createdAt;

  bool get isVoid => const {'void', 'voided'}.contains(status.toLowerCase());

  factory FinanceExpenseRecordDto.fromJson(Map<String, dynamic> json) {
    return FinanceExpenseRecordDto(
      id: json['id']?.toString() ?? '',
      amount: _parseDouble(json['amount'] ?? json['amount_pkr']),
      category: json['category'] is Map
          ? (json['category']['id']?.toString() ?? '')
          : (json['category']?.toString() ??
                json['category_id']?.toString() ??
                ''),
      categoryName:
          json['category_name']?.toString() ??
          (json['category'] is Map
              ? json['category']['name']?.toString() ?? ''
              : ''),
      categoryUrduName:
          json['category_urdu_name']?.toString() ??
          (json['category'] is Map
              ? json['category']['urdu_name']?.toString() ?? ''
              : ''),
      categoryCode:
          json['category_code']?.toString() ??
          (json['category'] is Map
              ? json['category']['code']?.toString() ?? ''
              : ''),
      trackType: (json['track_type']?.toString() ?? 'MADRASA').toUpperCase(),
      spentOnDate:
          json['spent_on_date']?.toString() ?? json['spent_on']?.toString(),
      recordedDate:
          json['recorded_date']?.toString() ??
          json['recorded_on']?.toString() ??
          '',
      isDateUnknown: json['is_date_unknown'] == true,
      approvedBy: json['approved_by'] is Map
          ? (json['approved_by']['id']?.toString() ?? '')
          : (json['approved_by']?.toString() ??
                json['approved_by_id']?.toString()),
      approvedByName:
          json['approved_by_name']?.toString() ??
          (json['approved_by'] is Map
              ? json['approved_by']['name']?.toString()
              : null),
      paymentMethod: json['payment_method']?.toString() ?? 'UNKNOWN',
      referenceNumber: json['reference_number']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      attachment:
          json['attachment']?.toString() ??
          json['receipt_file_url']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
      voidedAt: json['voided_at']?.toString(),
      voidReason: json['void_reason']?.toString() ?? '',
      createdBy: json['created_by'] is Map
          ? (json['created_by']['id']?.toString() ?? '')
          : (json['created_by']?.toString() ??
                json['created_by_id']?.toString()),
      createdByName:
          json['created_by_name']?.toString() ??
          (json['created_by'] is Map
              ? json['created_by']['name']?.toString()
              : null),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount_pkr': amount,
    'track_type': trackType.toLowerCase(),
    'category_id': category,
    'category_name': categoryName,
    'category_urdu_name': categoryUrduName,
    'category_code': categoryCode,
    'spent_on': spentOnDate,
    'recorded_on': recordedDate,
    'spent_date_known': !isDateUnknown,
    'approved_by': approvedBy,
    'approved_by_name': approvedByName,
    'payment_method': paymentMethod,
    'reference_number': referenceNumber,
    'description': description,
    'status': status,
    'void_reason': voidReason,
    'created_by': createdBy,
    'created_by_name': createdByName,
    'created_at': createdAt,
  };
}

@immutable
class FinanceBudgetDto {
  const FinanceBudgetDto({
    required this.id,
    required this.category,
    this.categoryName = '',
    this.categoryUrduName = '',
    this.categoryCode = '',
    this.periodType = 'MONTHLY',
    this.periodLabel = '',
    required this.budgetAmount,
    this.actualSpent = 0.0,
    this.remainingAmount = 0.0,
    this.percentageUsed = 0.0,
    this.alertThresholdPercent = 80,
    this.status = 'OK',
    this.isAlertTriggered = false,
  });

  final String id;
  final String category;
  final String categoryName;
  final String categoryUrduName;
  final String categoryCode;
  final String periodType;
  final String periodLabel;
  final double budgetAmount;
  final double actualSpent;
  final double remainingAmount;
  final double percentageUsed;
  final int alertThresholdPercent;
  final String status;
  final bool isAlertTriggered;

  factory FinanceBudgetDto.fromJson(Map<String, dynamic> json) {
    final budgetAmt = _parseDouble(
      json['budget_amount'] ?? json['budget_amount_pkr'],
    );
    final spentAmt = _parseDouble(
      json['actual_spent'] ?? json['total_spent_pkr'] ?? json['total_spent'],
    );
    final remAmt =
        json['remaining_amount'] != null || json['remaining_amount_pkr'] != null
        ? _parseDouble(json['remaining_amount'] ?? json['remaining_amount_pkr'])
        : (budgetAmt - spentAmt);
    final pctUsed =
        json['percentage_used'] != null || json['spent_percentage'] != null
        ? _parseDouble(json['percentage_used'] ?? json['spent_percentage'])
        : (budgetAmt > 0 ? (spentAmt / budgetAmt * 100.0) : 0.0);

    return FinanceBudgetDto(
      id: json['id']?.toString() ?? '',
      category: json['category'] is Map
          ? (json['category']['id']?.toString() ?? '')
          : (json['category_id']?.toString() ??
                json['category']?.toString() ??
                ''),
      categoryName:
          json['category_name']?.toString() ??
          (json['category'] is Map
              ? json['category']['name']?.toString() ?? ''
              : ''),
      categoryUrduName:
          json['category_urdu_name']?.toString() ??
          (json['category'] is Map
              ? json['category']['urdu_name']?.toString() ?? ''
              : ''),
      categoryCode:
          json['category_code']?.toString() ??
          (json['category'] is Map
              ? json['category']['code']?.toString() ?? ''
              : ''),
      periodType: (json['period_type']?.toString() ?? 'monthly').toUpperCase(),
      periodLabel: json['period_label']?.toString() ?? '',
      budgetAmount: budgetAmt,
      actualSpent: spentAmt,
      remainingAmount: remAmt,
      percentageUsed: pctUsed,
      alertThresholdPercent: _parseInt(
        json['alert_threshold_percent'] ?? json['alert_threshold_pct'],
        80,
      ),
      status:
          json['status']?.toString() ??
          (spentAmt > budgetAmt
              ? 'OVER_BUDGET'
              : (pctUsed >= 80 ? 'WARNING' : 'OK')),
      isAlertTriggered:
          json['is_alert_triggered'] == true ||
          json['is_threshold_exceeded'] == true,
    );
  }
}

@immutable
class FinanceCashflowTrendDto {
  const FinanceCashflowTrendDto({
    required this.month,
    required this.income,
    required this.expenses,
    this.net = 0.0,
  });

  final String month;
  final double income;
  final double expenses;
  final double net;

  factory FinanceCashflowTrendDto.fromJson(Map<String, dynamic> json) {
    return FinanceCashflowTrendDto(
      month:
          json['month']?.toString() ??
          json['month_name']?.toString() ??
          json['period_label']?.toString() ??
          '',
      income: _parseDouble(json['income']),
      expenses: _parseDouble(json['expenses'] ?? json['expense']),
      net: _parseDouble(json['net'] ?? json['net_balance']),
    );
  }
}

@immutable
class FinanceCategoryDistributionDto {
  const FinanceCategoryDistributionDto({
    required this.categoryName,
    this.categoryUrduName = '',
    required this.amount,
    required this.percentage,
  });

  final String categoryName;
  final String categoryUrduName;
  final double amount;
  final double percentage;

  factory FinanceCategoryDistributionDto.fromJson(Map<String, dynamic> json) {
    return FinanceCategoryDistributionDto(
      categoryName:
          json['category_name']?.toString() ?? json['name']?.toString() ?? '',
      categoryUrduName:
          json['category_urdu_name']?.toString() ??
          json['urdu_name']?.toString() ??
          '',
      amount: _parseDouble(json['amount'] ?? json['total']),
      percentage: _parseDouble(json['percentage'] ?? json['pct']),
    );
  }
}

@immutable
class FinanceFeeSummaryDto {
  const FinanceFeeSummaryDto({
    this.totalCollected = 0.0,
    this.pendingAmount = 0.0,
    this.overdueAmount = 0.0,
  });

  final double totalCollected;
  final double pendingAmount;
  final double overdueAmount;

  factory FinanceFeeSummaryDto.fromJson(Map<String, dynamic> json) {
    return FinanceFeeSummaryDto(
      totalCollected: _parseDouble(
        json['total_collected'] ?? json['total_fees_collected'],
      ),
      pendingAmount: _parseDouble(json['pending_amount'] ?? json['pending']),
      overdueAmount: _parseDouble(json['overdue_amount'] ?? json['overdue']),
    );
  }
}

@immutable
class FinanceDonationsSummaryDto {
  const FinanceDonationsSummaryDto({
    this.totalDonations = 0.0,
    this.activeDonorsCount = 0,
    this.recurringDonorsCount = 0,
    this.zakatAmount = 0.0,
    this.sadaqahAmount = 0.0,
    this.buildingFundAmount = 0.0,
  });

  final double totalDonations;
  final int activeDonorsCount;
  final int recurringDonorsCount;
  final double zakatAmount;
  final double sadaqahAmount;
  final double buildingFundAmount;

  factory FinanceDonationsSummaryDto.fromJson(Map<String, dynamic> json) {
    return FinanceDonationsSummaryDto(
      totalDonations: _parseDouble(json['total_donations'] ?? json['total']),
      activeDonorsCount: _parseInt(
        json['active_donors_count'] ??
            json['donor_count'] ??
            json['donors_count'],
      ),
      recurringDonorsCount: _parseInt(
        json['recurring_donors_count'] ?? json['recurring_count'],
      ),
      zakatAmount: _parseDouble(
        json['zakat_amount'] ?? json['zakat_total'] ?? json['zakat'],
      ),
      sadaqahAmount: _parseDouble(
        json['sadaqah_amount'] ?? json['sadaqah_total'] ?? json['sadaqah'],
      ),
      buildingFundAmount: _parseDouble(
        json['building_fund_amount'] ??
            json['building_fund_total'] ??
            json['building_fund'],
      ),
    );
  }
}

@immutable
class FinanceDashboardDto {
  const FinanceDashboardDto({
    this.currentBalance = 0.0,
    this.totalIncome = 0.0,
    this.totalExpenses = 0.0,
    this.incomeTrendPct = 0.0,
    this.expenseTrendPct = 0.0,
    this.outstandingFeesAmount = 0.0,
    this.outstandingFeesStudentsCount = 0,
    this.offlineDonationsAmount = 0.0,
    this.offlineDonationsDonorsCount = 0,
    this.period = '',
    this.openingBalance = 0.0,
    this.byTrack = const {},
    this.cashflowTrend = const [],
    this.incomeMix = const [],
    this.expenseMix = const [],
    this.feeSummary = const FinanceFeeSummaryDto(),
    this.donationsSummary = const FinanceDonationsSummaryDto(),
  });

  final double currentBalance;
  final double totalIncome;
  final double totalExpenses;
  final double incomeTrendPct;
  final double expenseTrendPct;
  final double outstandingFeesAmount;
  final int outstandingFeesStudentsCount;
  final double offlineDonationsAmount;
  final int offlineDonationsDonorsCount;
  final String period;

  final double openingBalance;

  final Map<String, Map<String, double>> byTrack;
  final List<FinanceCashflowTrendDto> cashflowTrend;
  final List<FinanceCategoryDistributionDto> incomeMix;
  final List<FinanceCategoryDistributionDto> expenseMix;
  final FinanceFeeSummaryDto feeSummary;
  final FinanceDonationsSummaryDto donationsSummary;

  factory FinanceDashboardDto.fromJson(Map<String, dynamic> json) {
    final allTime = json['all_time'] is Map
        ? json['all_time'] as Map<String, dynamic>
        : null;
    final currentPeriod = json['current_period'] is Map
        ? json['current_period'] as Map<String, dynamic>
        : null;
    final donationSummary = json['donations_summary'] is Map
        ? json['donations_summary'] as Map<String, dynamic>
        : (json['donation_summary'] is Map
              ? json['donation_summary'] as Map<String, dynamic>
              : null);

    return FinanceDashboardDto(
      currentBalance: _parseDouble(
        json['current_balance'] ??
            allTime?['current_balance'] ??
            currentPeriod?['balance'],
      ),
      totalIncome: _parseDouble(
        json['total_income'] ??
            allTime?['total_income'] ??
            currentPeriod?['income'],
      ),
      totalExpenses: _parseDouble(
        json['total_expenses'] ??
            json['total_expense'] ??
            allTime?['total_expense'] ??
            currentPeriod?['expense'],
      ),
      openingBalance: _parseDouble(json['opening_balance']),
      byTrack: json['by_track'] is Map
          ? {
              for (final e in (json['by_track'] as Map).entries)
                e.key.toString(): {
                  for (final f in (e.value as Map).entries)
                    f.key.toString(): _parseDouble(f.value),
                },
            }
          : const {},
      incomeTrendPct: _parseDouble(json['income_trend_pct']),
      expenseTrendPct: _parseDouble(json['expense_trend_pct']),
      outstandingFeesAmount: _parseDouble(json['outstanding_fees_amount']),
      outstandingFeesStudentsCount: _parseInt(
        json['outstanding_fees_students_count'],
      ),
      offlineDonationsAmount: _parseDouble(
        json['offline_donations_amount'] ?? donationSummary?['total_donations'],
      ),
      offlineDonationsDonorsCount: _parseInt(
        json['offline_donations_donors_count'] ??
            donationSummary?['donor_count'] ??
            donationSummary?['active_donors_count'],
      ),
      period:
          json['period']?.toString() ?? json['period_label']?.toString() ?? '',
      cashflowTrend:
          ((json['cashflow_trend'] ?? json['monthly_trends']) as List<dynamic>?)
              ?.map(
                (e) =>
                    FinanceCashflowTrendDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      incomeMix:
          ((json['income_mix'] ?? json['income_by_category']) as List<dynamic>?)
              ?.map(
                (e) => FinanceCategoryDistributionDto.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const [],
      expenseMix:
          ((json['expense_mix'] ?? json['expense_by_category'])
                  as List<dynamic>?)
              ?.map(
                (e) => FinanceCategoryDistributionDto.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const [],
      feeSummary: json['fee_summary'] is Map
          ? FinanceFeeSummaryDto.fromJson(
              json['fee_summary'] as Map<String, dynamic>,
            )
          : const FinanceFeeSummaryDto(),
      donationsSummary: donationSummary != null
          ? FinanceDonationsSummaryDto.fromJson(donationSummary)
          : const FinanceDonationsSummaryDto(),
    );
  }
}

@immutable
class FinanceCategoryBreakdownDto {
  const FinanceCategoryBreakdownDto({
    required this.categoryName,
    this.categoryUrduName = '',
    this.kind = 'INCOME',
    this.count = 0,
    this.totalAmount = 0.0,
    this.percentage = 0.0,
  });

  final String categoryName;
  final String categoryUrduName;
  final String kind;
  final int count;
  final double totalAmount;
  final double percentage;

  factory FinanceCategoryBreakdownDto.fromJson(Map<String, dynamic> json) {
    return FinanceCategoryBreakdownDto(
      categoryName: json['category_name']?.toString() ?? '',
      categoryUrduName: json['category_urdu_name']?.toString() ?? '',
      kind: json['kind']?.toString() ?? 'INCOME',
      count: _parseInt(json['count']),
      totalAmount: _parseDouble(json['total_amount']),
      percentage: _parseDouble(json['percentage']),
    );
  }
}

@immutable
@immutable
class FinanceIncomeSummaryItemDto {
  const FinanceIncomeSummaryItemDto({
    required this.categoryId,
    required this.categoryName,
    required this.total,
    required this.count,
    required this.percentage,
  });

  final String categoryId;
  final String categoryName;
  final double total;
  final int count;
  final double percentage;

  factory FinanceIncomeSummaryItemDto.fromJson(Map<String, dynamic> json) =>
      FinanceIncomeSummaryItemDto(
        categoryId: json['category_id']?.toString() ?? '',
        categoryName: json['category_name']?.toString() ?? '',
        total: _parseDouble(json['total']),
        count: _parseInt(json['count']),
        percentage: _parseDouble(json['percentage']),
      );
}

@immutable
class FinanceIncomeSummaryDto {
  const FinanceIncomeSummaryDto({
    this.period = '',
    this.total = 0.0,
    this.items = const [],
  });

  final String period;
  final double total;
  final List<FinanceIncomeSummaryItemDto> items;

  factory FinanceIncomeSummaryDto.fromJson(Map<String, dynamic> json) =>
      FinanceIncomeSummaryDto(
        period: json['period']?.toString() ?? '',
        total: _parseDouble(json['total']),
        items: ((json['items'] as List<dynamic>?) ?? const [])
            .map(
              (e) => FinanceIncomeSummaryItemDto.fromJson(
                e as Map<String, dynamic>,
              ),
            )
            .toList(),
      );
}
