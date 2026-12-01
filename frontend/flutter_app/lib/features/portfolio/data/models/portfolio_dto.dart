import 'package:flutter/foundation.dart';

@immutable
class PersonalInfoSummaryDto {
  const PersonalInfoSummaryDto({
    required this.id,
    required this.fullName,
    this.fullNameUrdu,
    required this.cnicMasked,
    this.dateOfBirth,
    this.contactPhone,
    this.localStudentCode,
    this.admissionDate,
    this.studentType = 'Day scholar',
    this.enrollmentStatus = 'active',
    this.currentDarja,
    this.currentClass,
    this.rollNumber,
    this.isIdentityVerified = false,
    this.platformAccountLinked = false,
    this.guardianName,
    this.guardianPhone,
    this.guardianRelationship,
    this.photoUrl,
  });

  final String id;
  final String fullName;
  final String? fullNameUrdu;
  final String cnicMasked;
  final String? dateOfBirth;
  final String? contactPhone;
  final String? localStudentCode;
  final String? admissionDate;
  final String studentType;
  final String enrollmentStatus;
  final String? currentDarja;
  final String? currentClass;
  final String? rollNumber;
  final bool isIdentityVerified;
  final bool platformAccountLinked;
  final String? guardianName;
  final String? guardianPhone;
  final String? guardianRelationship;
  final String? photoUrl;

  factory PersonalInfoSummaryDto.fromJson(Map<String, dynamic> json) {
    final statusStr = json['platform_account_status'] as String?;
    final isLinked =
        statusStr == 'linked' ||
        (json['platform_account_linked'] as bool? ?? false);

    return PersonalInfoSummaryDto(
      id: json['id'] as String? ?? json['tenant_student_id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      fullNameUrdu:
          json['full_name_urdu'] as String? ?? json['full_name_ur'] as String?,
      cnicMasked: json['cnic_masked'] as String? ?? '—',
      dateOfBirth: json['date_of_birth'] as String? ?? json['dob'] as String?,
      contactPhone: json['contact_phone'] as String?,
      localStudentCode: json['local_student_code'] as String?,
      admissionDate: json['admission_date'] as String?,
      studentType: json['student_type'] as String? ?? 'Day scholar',
      enrollmentStatus: json['enrollment_status'] as String? ?? 'active',
      currentDarja:
          json['current_darja'] as String? ?? json['darja_or_class'] as String?,
      currentClass: json['current_class'] as String?,
      rollNumber: json['roll_number'] as String?,
      isIdentityVerified: json['is_identity_verified'] as bool? ?? false,
      platformAccountLinked: isLinked,
      guardianName: json['guardian_name'] as String?,
      guardianPhone: json['guardian_phone'] as String?,
      guardianRelationship: json['guardian_relationship'] as String?,
      photoUrl: json['photo_url'] as String?,
    );
  }
}

@immutable
class PortfolioAcademicSummaryDto {
  const PortfolioAcademicSummaryDto({
    this.totalResultsCount = 0,
    this.latestDarja,
    this.latestDivision,
    this.latestPercentage,
  });

  final int totalResultsCount;
  final String? latestDarja;
  final String? latestDivision;
  final double? latestPercentage;

  factory PortfolioAcademicSummaryDto.fromJson(Map<String, dynamic> json) {
    return PortfolioAcademicSummaryDto(
      totalResultsCount:
          (json['total_results_count'] as num?)?.toInt() ??
          (json['total_exams_recorded'] as num?)?.toInt() ??
          0,
      latestDarja:
          json['latest_darja'] as String? ?? json['current_darja'] as String?,
      latestDivision: json['latest_division'] as String?,
      latestPercentage: (json['latest_percentage'] as num?)?.toDouble(),
    );
  }
}

@immutable
class PortfolioAttendanceSummaryDto {
  const PortfolioAttendanceSummaryDto({
    this.attendancePercentage = 0.0,
    this.thresholdPercentage = 75.0,
    this.isBelowThreshold = false,
    this.totalSessions = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.lateCount = 0,
  });

  final double attendancePercentage;
  final double thresholdPercentage;
  final bool isBelowThreshold;
  final int totalSessions;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final int lateCount;

  factory PortfolioAttendanceSummaryDto.fromJson(Map<String, dynamic> json) {
    return PortfolioAttendanceSummaryDto(
      attendancePercentage:
          (json['attendance_percentage'] as num?)?.toDouble() ??
          (json['current_period_pct'] as num?)?.toDouble() ??
          0.0,
      thresholdPercentage:
          (json['threshold_percentage'] as num?)?.toDouble() ??
          (json['threshold_pct'] as num?)?.toDouble() ??
          75.0,
      isBelowThreshold: json['is_below_threshold'] as bool? ?? false,
      totalSessions: (json['total_sessions'] as num?)?.toInt() ?? 0,
      presentCount:
          (json['present_count'] as num?)?.toInt() ??
          (json['present_days'] as num?)?.toInt() ??
          0,
      absentCount:
          (json['absent_count'] as num?)?.toInt() ??
          (json['absent_days'] as num?)?.toInt() ??
          0,
      leaveCount:
          (json['leave_count'] as num?)?.toInt() ??
          (json['leave_days'] as num?)?.toInt() ??
          0,
      lateCount: (json['late_count'] as num?)?.toInt() ?? 0,
    );
  }
}

@immutable
class PortfolioFeeSummaryDto {
  const PortfolioFeeSummaryDto({
    this.totalPaid = 0.0,
    this.totalPending = 0.0,
    this.totalOutstanding = 0.0,
    this.currency = 'PKR',
    this.feeStatus = 'Paid',
    this.paidThisTerm = 0.0,
  });

  final double totalPaid;
  final double totalPending;
  final double totalOutstanding;
  final String currency;
  final String feeStatus;
  final double paidThisTerm;

  factory PortfolioFeeSummaryDto.fromJson(Map<String, dynamic> json) {
    return PortfolioFeeSummaryDto(
      totalPaid:
          (json['total_paid'] as num?)?.toDouble() ??
          (num.tryParse(json['dues_paid']?.toString() ?? ''))?.toDouble() ??
          0.0,
      totalPending:
          (json['total_pending'] as num?)?.toDouble() ??
          (num.tryParse(json['dues_pending']?.toString() ?? ''))?.toDouble() ??
          0.0,
      totalOutstanding:
          (json['total_outstanding'] as num?)?.toDouble() ??
          (num.tryParse(
            json['dues_outstanding']?.toString() ?? '',
          ))?.toDouble() ??
          0.0,
      currency: json['currency'] as String? ?? 'PKR',
      feeStatus: json['fee_status'] as String? ?? 'Paid',
      paidThisTerm: (json['paid_this_term'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

@immutable
class PortfolioDisciplineSummaryDto {
  const PortfolioDisciplineSummaryDto({
    this.disciplineRecordsCount = 0,
    this.achievementRecordsCount = 0,
  });

  final int disciplineRecordsCount;
  final int achievementRecordsCount;

  factory PortfolioDisciplineSummaryDto.fromJson(Map<String, dynamic> json) {
    return PortfolioDisciplineSummaryDto(
      disciplineRecordsCount:
          (json['discipline_records_count'] as num?)?.toInt() ?? 0,
      achievementRecordsCount:
          (json['achievement_records_count'] as num?)?.toInt() ?? 0,
    );
  }
}

@immutable
class PortfolioActivityItemDto {
  const PortfolioActivityItemDto({
    required this.id,
    required this.eventType,
    required this.title,
    required this.description,
    required this.timestamp,
  });

  final String id;
  final String eventType;
  final String title;
  final String description;
  final String timestamp;

  factory PortfolioActivityItemDto.fromJson(Map<String, dynamic> json) {
    return PortfolioActivityItemDto(
      id: json['id'] as String? ?? '',

      eventType:
          json['type'] as String? ?? json['event_type'] as String? ?? 'general',
      title: json['title'] as String? ?? '',

      description:
          json['subtitle'] as String? ?? json['description'] as String? ?? '',

      timestamp: json['date'] as String? ?? json['timestamp'] as String? ?? '',
    );
  }
}

@immutable
class StudentPortfolioHomeDto {
  const StudentPortfolioHomeDto({
    this.availableTracks = const ['madrasa'],
    this.selectedTrack = 'madrasa',
    required this.personalInfo,
    required this.academicSummary,
    required this.attendanceSummary,
    required this.feeSummary,
    required this.disciplineSummary,
    required this.recentActivities,
  });

  final List<String> availableTracks;
  final String selectedTrack;
  final PersonalInfoSummaryDto personalInfo;
  final PortfolioAcademicSummaryDto academicSummary;
  final PortfolioAttendanceSummaryDto attendanceSummary;
  final PortfolioFeeSummaryDto feeSummary;
  final PortfolioDisciplineSummaryDto disciplineSummary;
  final List<PortfolioActivityItemDto> recentActivities;

  factory StudentPortfolioHomeDto.fromJson(Map<String, dynamic> json) {
    final disciplineSummaryMap =
        json['discipline_achievement_summary'] as Map<String, dynamic>?;

    final disciplineSummary = disciplineSummaryMap != null
        ? PortfolioDisciplineSummaryDto.fromJson(disciplineSummaryMap)
        : PortfolioDisciplineSummaryDto(
            disciplineRecordsCount:
                (json['discipline_count'] as num?)?.toInt() ?? 0,
            achievementRecordsCount:
                (json['achievement_count'] as num?)?.toInt() ?? 0,
          );

    return StudentPortfolioHomeDto(
      availableTracks:
          (json['available_tracks'] as List<dynamic>? ?? const ['madrasa'])
              .map((value) => value.toString())
              .toList(),
      selectedTrack: json['selected_track'] as String? ?? 'madrasa',
      personalInfo: PersonalInfoSummaryDto.fromJson(
        json['personal_info'] as Map<String, dynamic>? ?? {},
      ),
      academicSummary: PortfolioAcademicSummaryDto.fromJson(
        json['academic_summary'] as Map<String, dynamic>? ?? {},
      ),
      attendanceSummary: PortfolioAttendanceSummaryDto.fromJson(
        json['attendance_summary'] as Map<String, dynamic>? ?? {},
      ),
      feeSummary: PortfolioFeeSummaryDto.fromJson(
        json['fee_summary'] as Map<String, dynamic>? ?? {},
      ),
      disciplineSummary: disciplineSummary,
      recentActivities: (json['recent_activities'] as List<dynamic>? ?? [])
          .map(
            (e) => PortfolioActivityItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

@immutable
class DarjaProgressionNodeDto {
  const DarjaProgressionNodeDto({
    required this.darjaNumber,
    required this.darjaName,
    this.session,
    this.status = 'pending',
    this.percentage,
    this.division,
    this.madrasaName,
    this.isOtherMadrasa = false,
  });

  final int darjaNumber;
  final String darjaName;
  final String? session;
  final String status;
  final double? percentage;
  final String? division;
  final String? madrasaName;
  final bool isOtherMadrasa;

  factory DarjaProgressionNodeDto.fromJson(Map<String, dynamic> json) {
    return DarjaProgressionNodeDto(
      darjaNumber:
          (json['darja_number'] as num?)?.toInt() ??
          (json['level_number'] as num?)?.toInt() ??
          1,
      darjaName: json['darja_name'] as String? ?? '',
      session: json['session'] as String? ?? json['session_label'] as String?,
      status: json['status'] as String? ?? 'pending',
      percentage: (json['percentage'] as num?)?.toDouble(),
      division: json['division'] as String?,
      madrasaName: json['madrasa_name'] as String?,
      isOtherMadrasa:
          json['is_other_madrasa'] as bool? ??
          json['is_external_madrasa'] as bool? ??
          false,
    );
  }
}

@immutable
class SubjectMarkItemDto {
  const SubjectMarkItemDto({
    required this.subjectName,
    required this.totalMarks,
    required this.obtainedMarks,
    this.percentage,
    this.isPass = true,
  });

  final String subjectName;
  final double totalMarks;
  final double obtainedMarks;
  final double? percentage;
  final bool isPass;

  factory SubjectMarkItemDto.fromJson(Map<String, dynamic> json) {
    return SubjectMarkItemDto(
      subjectName: json['subject_name'] as String? ?? '',
      totalMarks: (json['total_marks'] as num?)?.toDouble() ?? 100.0,
      obtainedMarks: (json['obtained_marks'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble(),
      isPass: json['is_pass'] as bool? ?? true,
    );
  }
}

@immutable
class StudentAcademicRecordItemDto {
  const StudentAcademicRecordItemDto({
    required this.id,
    required this.darjaName,
    this.darjaLevel,
    required this.examName,
    required this.session,
    required this.madrasaName,
    required this.totalMarks,
    required this.totalObtained,
    required this.overallPercentage,
    required this.division,
    this.divisionCode,
    this.isCorrected = false,
    this.correctionDate,
    this.correctingMadrasaName,
    this.subjectMarks = const [],
    this.createdAt,
  });

  final String id;
  final String darjaName;
  final int? darjaLevel;
  final String examName;
  final String session;
  final String madrasaName;
  final double totalMarks;
  final double totalObtained;
  final double overallPercentage;
  final String division;
  final String? divisionCode;
  final bool isCorrected;
  final String? correctionDate;
  final String? correctingMadrasaName;
  final List<SubjectMarkItemDto> subjectMarks;
  final String? createdAt;

  factory StudentAcademicRecordItemDto.fromJson(Map<String, dynamic> json) {
    final subjectsRaw =
        (json['subject_marks'] as List<dynamic>?) ??
        (json['subjects'] as List<dynamic>?);

    return StudentAcademicRecordItemDto(
      id: json['id'] as String? ?? json['result_id'] as String? ?? '',
      darjaName: json['darja_name'] as String? ?? '',
      darjaLevel: (json['darja_level'] as num?)?.toInt(),
      examName:
          json['exam_name'] as String? ?? json['exam_period'] as String? ?? '',
      session:
          json['session'] as String? ?? json['session_label'] as String? ?? '',
      madrasaName: json['madrasa_name'] as String? ?? '',
      totalMarks: (json['total_marks'] as num?)?.toDouble() ?? 0.0,
      totalObtained:
          (json['total_obtained'] as num?)?.toDouble() ??
          (json['obtained_marks'] as num?)?.toDouble() ??
          0.0,
      overallPercentage:
          (json['overall_percentage'] as num?)?.toDouble() ??
          (json['percentage'] as num?)?.toDouble() ??
          0.0,
      division: json['division'] as String? ?? '',
      divisionCode: json['division_code'] as String?,
      isCorrected: json['is_corrected'] as bool? ?? false,
      correctionDate: json['correction_date'] as String?,
      correctingMadrasaName:
          json['correcting_madrasa_name'] as String? ??
          json['correcting_madrasa'] as String?,
      subjectMarks: (subjectsRaw ?? [])
          .map((e) => SubjectMarkItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] as String?,
    );
  }
}

@immutable
class StudentAcademicHistoryDto {
  const StudentAcademicHistoryDto({
    this.selectedTrack = 'madrasa',
    this.progression = const [],
    this.results = const [],
  });

  final String selectedTrack;
  final List<DarjaProgressionNodeDto> progression;
  final List<StudentAcademicRecordItemDto> results;

  factory StudentAcademicHistoryDto.fromJson(Map<String, dynamic> json) {
    final progressionRaw =
        (json['progression'] as List<dynamic>?) ??
        (json['darja_progression'] as List<dynamic>?);
    final resultsRaw =
        (json['results'] as List<dynamic>?) ??
        (json['records'] as List<dynamic>?);

    return StudentAcademicHistoryDto(
      selectedTrack: json['selected_track'] as String? ?? 'madrasa',
      progression: (progressionRaw ?? [])
          .map(
            (e) => DarjaProgressionNodeDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      results: (resultsRaw ?? [])
          .map(
            (e) => StudentAcademicRecordItemDto.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

@immutable
class DisciplineRecordDto {
  const DisciplineRecordDto({
    required this.id,
    required this.tenantStudentId,
    this.studentName,
    required this.category,
    required this.date,
    required this.description,
    this.createdByName,
    this.createdAt,
  });

  final String id;
  final String tenantStudentId;
  final String? studentName;
  final String category;
  final String date;
  final String description;
  final String? createdByName;
  final String? createdAt;

  factory DisciplineRecordDto.fromJson(Map<String, dynamic> json) {
    return DisciplineRecordDto(
      id: json['id'] as String? ?? '',
      tenantStudentId: json['tenant_student'] as String? ?? '',
      studentName: json['student_name'] as String?,
      category: json['category'] as String? ?? 'other',
      date: json['date'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdByName: json['created_by_name'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

@immutable
class AchievementRecordDto {
  const AchievementRecordDto({
    required this.id,
    required this.tenantStudentId,
    this.studentName,
    required this.title,
    required this.date,
    required this.description,
    this.awardedBy,
    this.createdAt,
  });

  final String id;
  final String tenantStudentId;
  final String? studentName;
  final String title;
  final String date;
  final String description;
  final String? awardedBy;
  final String? createdAt;

  factory AchievementRecordDto.fromJson(Map<String, dynamic> json) {
    return AchievementRecordDto(
      id: json['id'] as String? ?? '',
      tenantStudentId: json['tenant_student'] as String? ?? '',
      studentName: json['student_name'] as String?,
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      description: json['description'] as String? ?? '',
      awardedBy: json['awarded_by'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

@immutable
class StudentDisciplineAchievementsDto {
  const StudentDisciplineAchievementsDto({
    this.disciplineRecords = const [],
    this.achievementRecords = const [],
  });

  final List<DisciplineRecordDto> disciplineRecords;
  final List<AchievementRecordDto> achievementRecords;

  factory StudentDisciplineAchievementsDto.fromJson(Map<String, dynamic> json) {
    return StudentDisciplineAchievementsDto(
      disciplineRecords: (json['discipline_records'] as List<dynamic>? ?? [])
          .map((e) => DisciplineRecordDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      achievementRecords: (json['achievement_records'] as List<dynamic>? ?? [])
          .map((e) => AchievementRecordDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
