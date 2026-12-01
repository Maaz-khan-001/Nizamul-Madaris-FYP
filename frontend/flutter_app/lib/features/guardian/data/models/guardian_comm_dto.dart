import '../../../../core/utils/date_formatter.dart';

class GuardianPagedList<T> {
  const GuardianPagedList({required this.items, this.count = 0, this.next});

  final List<T> items;
  final int count;
  final String? next;
}

class GuardianSubscriptions {
  const GuardianSubscriptions({
    this.monthlySummary = true,
    this.absenceAlert = true,
    this.feeDueReminder = true,
    this.resultNotification = true,

    this.criticalAlert = true,
  });

  final bool monthlySummary;
  final bool absenceAlert;
  final bool feeDueReminder;
  final bool resultNotification;
  final bool criticalAlert;

  factory GuardianSubscriptions.fromJson(Map<String, dynamic> json) =>
      GuardianSubscriptions(
        monthlySummary:
            json['receives_summary'] as bool? ??
            json['monthly_summary'] as bool? ??
            true,
        absenceAlert:
            json['receives_attendance'] as bool? ??
            json['absence_alert'] as bool? ??
            true,
        feeDueReminder:
            json['receives_fee'] as bool? ??
            json['fee_due_reminder'] as bool? ??
            true,
        resultNotification:
            json['receives_results'] as bool? ??
            json['result_notification'] as bool? ??
            true,
        criticalAlert: true,
      );

  Map<String, dynamic> toJson() => {
    'receives_summary': monthlySummary,
    'receives_attendance': absenceAlert,
    'receives_fee': feeDueReminder,
    'receives_results': resultNotification,
  };

  GuardianSubscriptions copyWith({
    bool? monthlySummary,
    bool? absenceAlert,
    bool? feeDueReminder,
    bool? resultNotification,
  }) => GuardianSubscriptions(
    monthlySummary: monthlySummary ?? this.monthlySummary,
    absenceAlert: absenceAlert ?? this.absenceAlert,
    feeDueReminder: feeDueReminder ?? this.feeDueReminder,
    resultNotification: resultNotification ?? this.resultNotification,
    criticalAlert: true,
  );
}

class GuardianConsentRecordDto {
  const GuardianConsentRecordDto({
    required this.choice,
    this.phone = '',
    this.recordedAt,
    this.withdrawnAt,
  });

  final String choice;
  final String phone;
  final DateTime? recordedAt;
  final DateTime? withdrawnAt;

  bool get isOptIn => choice == 'opted_in';

  factory GuardianConsentRecordDto.fromJson(Map<String, dynamic> json) =>
      GuardianConsentRecordDto(
        choice: json['choice'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        recordedAt: AppDateFormatter.parseUtc(json['recorded_at'] as String?),
        withdrawnAt: AppDateFormatter.parseUtc(json['withdrawn_at'] as String?),
      );
}

class SamePhoneStudentDto {
  const SamePhoneStudentDto({required this.fullName, this.publicId = ''});

  final String fullName;
  final String publicId;

  factory SamePhoneStudentDto.fromJson(Map<String, dynamic> json) =>
      SamePhoneStudentDto(
        fullName: json['full_name'] as String? ?? '',
        publicId: json['public_id'] as String? ?? '',
      );
}

class GuardianContactDto {
  const GuardianContactDto({
    required this.id,
    required this.tenantStudentId,
    this.tenantStudentName,
    this.tenantStudentFatherName = '',
    required this.name,
    required this.relationship,
    this.phone,
    this.phoneNormalised = '',
    this.consentRecorded = true,
    this.consentHistory = const [],
    this.samePhoneStudents = const [],
    this.whatsappNumber,
    this.email,
    this.isPrimary = false,
    this.consentStatus = 'opted_in',
    this.consentUpdatedAt,
    required this.subscriptions,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantStudentId;
  final String? tenantStudentName;
  final String tenantStudentFatherName;
  final String name;
  final String relationship;
  final String? phone;
  final String phoneNormalised;

  final bool consentRecorded;
  final List<GuardianConsentRecordDto> consentHistory;
  final List<SamePhoneStudentDto> samePhoneStudents;
  final String? whatsappNumber;
  final String? email;
  final bool isPrimary;
  final String consentStatus;
  final DateTime? consentUpdatedAt;
  final GuardianSubscriptions subscriptions;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get studentId => tenantStudentId;
  String get guardianName => name;
  bool get isOptedOut => consentStatus == 'opted_out';

  factory GuardianContactDto.fromJson(Map<String, dynamic> json) {
    return GuardianContactDto(
      id: json['id'] as String? ?? '',
      tenantStudentId:
          json['tenant_student_id'] as String? ??
          json['student_id'] as String? ??
          '',
      tenantStudentName: json['tenant_student_name'] as String?,
      tenantStudentFatherName:
          json['tenant_student_father_name'] as String? ?? '',
      name: json['name'] as String? ?? json['guardian_name'] as String? ?? '',
      relationship: json['relationship'] as String? ?? 'guardian',
      phone: json['phone'] as String?,
      phoneNormalised: json['phone_normalised'] as String? ?? '',
      consentRecorded: json['consent_recorded'] as bool? ?? true,
      consentHistory: (json['consent_history'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(GuardianConsentRecordDto.fromJson)
          .toList(),
      samePhoneStudents: (json['same_phone_students'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SamePhoneStudentDto.fromJson)
          .toList(),
      whatsappNumber: json['whatsapp_number'] as String?,
      email: json['email'] as String?,
      isPrimary: json['is_primary'] as bool? ?? false,
      consentStatus:
          json['consent_status'] as String? ??
          ((json['is_opted_out'] as bool? ?? false) ? 'opted_out' : 'opted_in'),
      consentUpdatedAt: AppDateFormatter.parseUtc(
        json['consent_updated_at'] as String?,
      ),
      subscriptions: GuardianSubscriptions.fromJson(json),
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'relationship': relationship,
    if (phone != null && phone!.isNotEmpty) 'phone': phone,
    if (whatsappNumber != null && whatsappNumber!.isNotEmpty)
      'whatsapp_number': whatsappNumber,
    if (email != null && email!.isNotEmpty) 'email': email,
    'is_primary': isPrimary,
    'consent_status': consentStatus,
    'receives_summary': subscriptions.monthlySummary,
    'receives_attendance': subscriptions.absenceAlert,
    'receives_fee': subscriptions.feeDueReminder,
    'receives_results': subscriptions.resultNotification,
  };

  String get effectiveWhatsapp =>
      (whatsappNumber != null && whatsappNumber!.trim().isNotEmpty)
      ? whatsappNumber!.trim()
      : (phone ?? '');

  String get relationshipUr {
    return '';
  }

  String get relationshipLabel {
    return '';
  }
}

class CommSettingsDto {
  const CommSettingsDto({
    this.monthlySummaryEnabled = true,
    this.channels = const ['sms', 'email'],
    this.summaryLanguage = 'ur',
    this.absenceAlertThreshold = 3,
    this.smsProviderName = 'Platform Gateway',
    this.smsProviderConnected = true,
  });

  final bool monthlySummaryEnabled;
  final List<String> channels;
  final String summaryLanguage;
  final int absenceAlertThreshold;
  final String? smsProviderName;
  final bool smsProviderConnected;

  bool get channelSms => channels.contains('sms');
  bool get channelEmail => channels.contains('email');

  factory CommSettingsDto.fromJson(Map<String, dynamic> json) {
    List<String> parsedChannels;
    if (json['channels'] is List) {
      parsedChannels = (json['channels'] as List)
          .map((e) => e.toString())
          .toList();
    } else {
      parsedChannels = [];
      if (json['channel_sms'] as bool? ?? true) parsedChannels.add('sms');
      if (json['channel_email'] as bool? ?? true) parsedChannels.add('email');
    }

    return CommSettingsDto(
      monthlySummaryEnabled: json['monthly_summary_enabled'] as bool? ?? true,
      channels: parsedChannels,
      summaryLanguage: json['summary_language'] as String? ?? 'ur',
      absenceAlertThreshold: _asInt(json['absence_alert_threshold']) ?? 3,
      smsProviderName:
          json['sms_provider_name'] as String? ?? 'Pluggable SMS Gateway',
      smsProviderConnected: json['sms_provider_connected'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'monthly_summary_enabled': monthlySummaryEnabled,
    'channels': channels,
    'summary_language': summaryLanguage,
    'absence_alert_threshold': absenceAlertThreshold,
  };

  CommSettingsDto copyWith({
    bool? monthlySummaryEnabled,
    List<String>? channels,
    String? summaryLanguage,
    int? absenceAlertThreshold,
    String? smsProviderName,
    bool? smsProviderConnected,
  }) => CommSettingsDto(
    monthlySummaryEnabled: monthlySummaryEnabled ?? this.monthlySummaryEnabled,
    channels: channels ?? this.channels,
    summaryLanguage: summaryLanguage ?? this.summaryLanguage,
    absenceAlertThreshold: absenceAlertThreshold ?? this.absenceAlertThreshold,
    smsProviderName: smsProviderName ?? this.smsProviderName,
    smsProviderConnected: smsProviderConnected ?? this.smsProviderConnected,
  );

  static int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }
}

enum CommType {
  monthlySummary,
  absenceAlert,
  feeDueReminder,
  resultNotification,
  criticalAlert,
  other;

  static CommType fromString(String s) {
    throw UnimplementedError();
  }

  String get value {
    return '';
  }

  String get label {
    return '';
  }

  String get labelUr {
    return '';
  }
}

class GuardianMessagePreviewDto {
  const GuardianMessagePreviewDto({
    required this.type,
    required this.content,
    required this.language,
    this.facts = const {},
  });

  final CommType type;
  final String content;
  final String language;
  final Map<String, dynamic> facts;

  factory GuardianMessagePreviewDto.fromJson(Map<String, dynamic> json) =>
      GuardianMessagePreviewDto(
        type: CommType.fromString(json['message_type'] as String? ?? 'other'),
        content: json['content'] as String? ?? '',
        language: json['language'] as String? ?? 'ur',
        facts: Map<String, dynamic>.from(json['facts'] as Map? ?? const {}),
      );
}

enum CommChannel {
  sms,
  email,
  whatsappManual;

  static CommChannel fromString(String s) {
    throw UnimplementedError();
  }

  String get value {
    return '';
  }

  String get label {
    return '';
  }
}

enum CommStatus {
  sent,
  failed,
  pending;

  static CommStatus fromString(String s) {
    throw UnimplementedError();
  }

  String get value {
    return '';
  }

  String get label {
    return '';
  }
}

class CommLogEntryDto {
  const CommLogEntryDto({
    required this.id,
    required this.type,
    required this.channel,
    required this.status,
    required this.recipientDisplay,
    required this.guardianName,
    required this.studentName,
    this.studentId = '',
    this.studentFatherName = '',
    this.studentLocalCode,
    this.contentSummary,
    this.failureReason,
    this.providerMessageId,
    this.providerResponse,
    this.triggeredBy,
    this.sentAt,
    this.createdAt,
    this.isCritical = false,
  });

  final String id;
  final CommType type;
  final CommChannel channel;
  final CommStatus status;
  final String recipientDisplay;
  final String guardianName;
  final String studentName;
  final String studentId;
  final String studentFatherName;
  final String? studentLocalCode;
  final String? contentSummary;
  final String? failureReason;
  final String? providerMessageId;
  final dynamic providerResponse;
  final String? triggeredBy;
  final DateTime? sentAt;
  final DateTime? createdAt;
  final bool isCritical;

  factory CommLogEntryDto.fromJson(Map<String, dynamic> json) {
    return CommLogEntryDto(
      id: json['id'] as String? ?? '',
      type: CommType.fromString(
        json['message_type'] as String? ?? json['comm_type'] as String? ?? '',
      ),
      channel: CommChannel.fromString(json['channel'] as String? ?? ''),
      status: CommStatus.fromString(json['status'] as String? ?? ''),
      recipientDisplay:
          json['recipient_value'] as String? ??
          json['recipient'] as String? ??
          '',
      guardianName:
          json['guardian_contact_name'] as String? ??
          json['guardian_name'] as String? ??
          'Guardian',
      studentName:
          json['tenant_student_name'] as String? ??
          json['student_name'] as String? ??
          'Student',
      studentId:
          json['tenant_student_id'] as String? ??
          json['student_id'] as String? ??
          '',
      studentFatherName: json['tenant_student_father_name'] as String? ?? '',
      studentLocalCode: json['student_local_code'] as String?,
      contentSummary: json['content_summary'] as String?,
      failureReason:
          json['failure_reason'] as String? ??
          (json['provider_response'] is Map
              ? (json['provider_response'] as Map)['error']?.toString()
              : null),
      providerMessageId:
          json['provider_reference'] as String? ??
          json['provider_message_id'] as String?,
      providerResponse: json['provider_response'],
      triggeredBy: json['triggered_by'] as String?,
      sentAt: AppDateFormatter.parseUtc(json['sent_at'] as String?),
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      isCritical: json['is_critical'] as bool? ?? false,
    );
  }

  bool get canRetry =>
      status == CommStatus.failed && channel != CommChannel.whatsappManual;
}
