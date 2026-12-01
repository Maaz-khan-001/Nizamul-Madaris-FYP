library;

class AttendanceEntryDto {
  const AttendanceEntryDto({
    required this.id,
    required this.tenantStudentId,
    required this.studentName,
    this.studentNameUr = '',
    this.localStudentCode = '',
    required this.status,
    this.markedAt,
    this.markedByName,
  });

  final String id;
  final String tenantStudentId;
  final String studentName;
  final String studentNameUr;
  final String localStudentCode;
  final String status;
  final String? markedAt;
  final String? markedByName;

  factory AttendanceEntryDto.fromJson(Map<String, dynamic> json) {
    return AttendanceEntryDto(
      id: json['id'] as String? ?? '',
      tenantStudentId:
          json['tenant_student_id'] as String? ??
          json['tenant_student'] as String? ??
          '',
      studentName: json['student_name'] as String? ?? '',
      studentNameUr: json['student_name_ur'] as String? ?? '',
      localStudentCode: json['local_student_code'] as String? ?? '',
      status: json['status'] as String? ?? 'present',
      markedAt: json['marked_at'] as String?,
      markedByName: json['marked_by_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'tenant_student_id': tenantStudentId,
    'status': status,
  };
}

class AttendanceSessionDto {
  const AttendanceSessionDto({
    required this.id,
    required this.tenantId,
    required this.trackType,
    this.darjaId,
    this.darjaName,
    this.darjaNameUr,
    this.schoolClassId,
    this.schoolClassName,
    this.schoolSectionId,
    this.schoolSectionName,
    this.subjectId,
    this.subjectName,
    required this.sessionDate,
    required this.status,
    this.submittedAt,
    this.submittedByName,
    this.totalStudents = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.attendancePercentage = 0.0,
    this.entries = const [],
    this.corrections = const [],
  });

  final String id;
  final String tenantId;
  final String trackType;
  final String? darjaId;
  final String? darjaName;
  final String? darjaNameUr;
  final String? schoolClassId;
  final String? schoolClassName;
  final String? schoolSectionId;
  final String? schoolSectionName;
  final String? subjectId;
  final String? subjectName;
  final String sessionDate;
  final String status;
  final String? submittedAt;
  final String? submittedByName;
  final int totalStudents;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final double attendancePercentage;
  final List<AttendanceEntryDto> entries;
  final List<AttendanceCorrectionDto> corrections;

  factory AttendanceSessionDto.fromJson(Map<String, dynamic> json) {
    final entriesRaw = json['entries'] as List<dynamic>? ?? [];
    final correctionsRaw = json['corrections'] as List<dynamic>? ?? [];

    return AttendanceSessionDto(
      id: json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String? ?? json['tenant'] as String? ?? '',
      trackType: json['track_type'] as String? ?? 'madrasa',
      darjaId: json['darja_id'] as String? ?? json['darja'] as String?,
      darjaName: json['darja_name'] as String?,
      darjaNameUr: json['darja_name_ur'] as String?,
      schoolClassId:
          json['school_class_id'] as String? ?? json['school_class'] as String?,
      schoolClassName: json['school_class_name'] as String?,
      schoolSectionId: json['school_section_id'] as String?,
      schoolSectionName: json['school_section_name'] as String?,
      subjectId: json['subject_id'] as String?,
      subjectName: json['subject_name'] as String?,
      sessionDate: json['session_date'] as String? ?? '',
      status: json['status'] as String? ?? 'submitted',
      submittedAt: json['submitted_at'] as String?,
      submittedByName: json['submitted_by_name'] as String?,
      totalStudents: json['total_students'] as int? ?? 0,
      presentCount: json['present_count'] as int? ?? 0,
      absentCount: json['absent_count'] as int? ?? 0,
      leaveCount: json['leave_count'] as int? ?? 0,
      attendancePercentage: (json['attendance_percentage'] is num)
          ? (json['attendance_percentage'] as num).toDouble()
          : 0.0,
      entries: entriesRaw
          .map((e) => AttendanceEntryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      corrections: correctionsRaw
          .map(
            (c) => AttendanceCorrectionDto.fromJson(c as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class AttendanceRosterStudentDto {
  const AttendanceRosterStudentDto({
    required this.tenantStudentId,
    this.publicId = '',
    required this.fullName,
    this.fullNameUr = '',
    this.localStudentCode = '',
    this.existingStatus,
  });

  final String tenantStudentId;
  final String publicId;
  final String fullName;
  final String fullNameUr;
  final String localStudentCode;
  final String? existingStatus;

  factory AttendanceRosterStudentDto.fromJson(Map<String, dynamic> json) {
    return AttendanceRosterStudentDto(
      tenantStudentId: json['tenant_student_id'] as String? ?? '',
      publicId: json['public_id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      fullNameUr: json['full_name_ur'] as String? ?? '',
      localStudentCode: json['local_student_code'] as String? ?? '',
      existingStatus: json['existing_status'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'tenant_student_id': tenantStudentId,
    'public_id': publicId,
    'full_name': fullName,
    'full_name_ur': fullNameUr,
    'local_student_code': localStudentCode,
    'existing_status': existingStatus,
  };
}

class AttendanceRosterResponseDto {
  const AttendanceRosterResponseDto({
    required this.trackType,
    this.darjaId,
    this.darjaName,
    this.schoolClassId,
    this.schoolClassName,
    this.schoolSectionId,
    this.schoolSectionName,
    this.subjectId,
    this.subjectName,
    required this.sessionDate,
    required this.hasExistingSession,
    this.sessionId,
    this.sessionStatus,
    this.students = const [],
  });

  final String trackType;
  final String? darjaId;
  final String? darjaName;
  final String? schoolClassId;
  final String? schoolClassName;
  final String? schoolSectionId;
  final String? schoolSectionName;
  final String? subjectId;
  final String? subjectName;
  final String sessionDate;
  final bool hasExistingSession;
  final String? sessionId;
  final String? sessionStatus;
  final List<AttendanceRosterStudentDto> students;

  factory AttendanceRosterResponseDto.fromJson(Map<String, dynamic> json) {
    final studentsRaw = json['students'] as List<dynamic>? ?? [];
    return AttendanceRosterResponseDto(
      trackType: json['track_type'] as String? ?? 'madrasa',
      darjaId: json['darja_id'] as String?,
      darjaName: json['darja_name'] as String?,
      schoolClassId: json['school_class_id'] as String?,
      schoolClassName: json['school_class_name'] as String?,
      schoolSectionId: json['school_section_id'] as String?,
      schoolSectionName: json['school_section_name'] as String?,
      subjectId: json['subject_id'] as String?,
      subjectName: json['subject_name'] as String?,
      sessionDate: json['session_date'] as String? ?? '',
      hasExistingSession: json['has_existing_session'] as bool? ?? false,
      sessionId: json['session_id'] as String?,
      sessionStatus: json['session_status'] as String?,
      students: studentsRaw
          .map(
            (s) =>
                AttendanceRosterStudentDto.fromJson(s as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'track_type': trackType,
    'darja_id': darjaId,
    'darja_name': darjaName,
    'school_class_id': schoolClassId,
    'school_class_name': schoolClassName,
    'school_section_id': schoolSectionId,
    'school_section_name': schoolSectionName,
    'subject_id': subjectId,
    'subject_name': subjectName,
    'session_date': sessionDate,
    'has_existing_session': hasExistingSession,
    'session_id': sessionId,
    'session_status': sessionStatus,
    'students': students.map((student) => student.toJson()).toList(),
  };
}

class AttendanceCorrectionDto {
  const AttendanceCorrectionDto({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.studentNameUr = '',
    this.localStudentCode = '',
    required this.oldStatus,
    required this.newStatus,
    required this.reason,
    this.correctedByName,
    required this.correctedAt,
    this.subjectName,
    this.subjectNameUr,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String studentNameUr;
  final String localStudentCode;
  final String oldStatus;
  final String newStatus;
  final String reason;
  final String? correctedByName;
  final String correctedAt;
  final String? subjectName;
  final String? subjectNameUr;

  factory AttendanceCorrectionDto.fromJson(Map<String, dynamic> json) {
    return AttendanceCorrectionDto(
      id: json['id'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      studentName: json['student_name'] as String? ?? '',
      studentNameUr: json['student_name_ur'] as String? ?? '',
      localStudentCode: json['local_student_code'] as String? ?? '',
      oldStatus: json['old_status'] as String? ?? '',
      newStatus: json['new_status'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      correctedByName: json['corrected_by_name'] as String?,
      correctedAt: json['corrected_at'] as String? ?? '',
      subjectName: json['subject_name'] as String?,
      subjectNameUr: json['subject_name_ur'] as String?,
    );
  }
}

class AttendanceSummaryDto {
  const AttendanceSummaryDto({
    this.totalSessions = 0,
    this.totalMarkedRecords = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.overallAttendancePct = 0.0,
    this.atRiskStudentsCount = 0,
  });

  final int totalSessions;
  final int totalMarkedRecords;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final double overallAttendancePct;
  final int atRiskStudentsCount;

  factory AttendanceSummaryDto.fromJson(Map<String, dynamic> json) {
    return AttendanceSummaryDto(
      totalSessions: json['total_sessions'] as int? ?? 0,
      totalMarkedRecords: json['total_marked_records'] as int? ?? 0,
      presentCount: json['present_count'] as int? ?? 0,
      absentCount: json['absent_count'] as int? ?? 0,
      leaveCount: json['leave_count'] as int? ?? 0,
      overallAttendancePct: (json['overall_attendance_pct'] is num)
          ? (json['overall_attendance_pct'] as num).toDouble()
          : 0.0,
      atRiskStudentsCount: json['at_risk_students_count'] as int? ?? 0,
    );
  }
}

class AttendanceScopeBreakdownDto {
  const AttendanceScopeBreakdownDto({
    required this.scopeId,
    required this.scopeName,
    this.scopeNameUr = '',
    required this.trackType,
    this.sessionsCount = 0,
    this.attendancePct = 0.0,
    this.totalMarked = 0,
  });

  final String scopeId;
  final String scopeName;
  final String scopeNameUr;
  final String trackType;
  final int sessionsCount;
  final double attendancePct;
  final int totalMarked;

  factory AttendanceScopeBreakdownDto.fromJson(Map<String, dynamic> json) {
    return AttendanceScopeBreakdownDto(
      scopeId: json['scope_id'] as String? ?? '',
      scopeName: json['scope_name'] as String? ?? '',
      scopeNameUr: json['scope_name_ur'] as String? ?? '',
      trackType: json['track_type'] as String? ?? 'madrasa',
      sessionsCount: json['sessions_count'] as int? ?? 0,
      attendancePct: (json['attendance_pct'] is num)
          ? (json['attendance_pct'] as num).toDouble()
          : 0.0,
      totalMarked: json['total_marked'] as int? ?? 0,
    );
  }
}

class LowAttendanceStudentDto {
  const LowAttendanceStudentDto({
    required this.tenantStudentId,
    required this.fullName,
    this.fullNameUr = '',
    this.localStudentCode = '',
    required this.darjaOrClass,
    this.attendancePct = 0.0,
    this.totalDays = 0,
    this.presentDays = 0,
    this.absentDays = 0,
    this.leaveDays = 0,
  });

  final String tenantStudentId;
  final String fullName;
  final String fullNameUr;
  final String localStudentCode;
  final String darjaOrClass;
  final double attendancePct;
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int leaveDays;

  factory LowAttendanceStudentDto.fromJson(Map<String, dynamic> json) {
    return LowAttendanceStudentDto(
      tenantStudentId: json['tenant_student_id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      fullNameUr: json['full_name_ur'] as String? ?? '',
      localStudentCode: json['local_student_code'] as String? ?? '',
      darjaOrClass: json['darja_or_class'] as String? ?? 'N/A',
      attendancePct: (json['attendance_pct'] is num)
          ? (json['attendance_pct'] as num).toDouble()
          : 0.0,
      totalDays: json['total_days'] as int? ?? 0,
      presentDays: json['present_days'] as int? ?? 0,
      absentDays: json['absent_days'] as int? ?? 0,
      leaveDays: json['leave_days'] as int? ?? 0,
    );
  }
}

class TopPerformerDto {
  const TopPerformerDto({
    required this.tenantStudentId,
    required this.fullName,
    this.fullNameUr = '',
    this.darjaOrClass = 'N/A',
    this.attendancePct = 0.0,
    this.totalDays = 0,
    this.presentDays = 0,
  });

  final String tenantStudentId;
  final String fullName;
  final String fullNameUr;
  final String darjaOrClass;
  final double attendancePct;
  final int totalDays;
  final int presentDays;

  factory TopPerformerDto.fromJson(Map<String, dynamic> json) {
    return TopPerformerDto(
      tenantStudentId: json['tenant_student_id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      fullNameUr: json['full_name_ur'] as String? ?? '',
      darjaOrClass: json['darja_or_class'] as String? ?? 'N/A',
      attendancePct: (json['attendance_pct'] is num)
          ? (json['attendance_pct'] as num).toDouble()
          : 0.0,
      totalDays: json['total_days'] as int? ?? 0,
      presentDays: json['present_days'] as int? ?? 0,
    );
  }
}

class AbsenceFrequencyDto {
  const AbsenceFrequencyDto({
    this.mostFrequentAbsenceDay = 'No recorded absences',
    this.averageAbsentPerSession = 0.0,
    this.consecutiveAbsenceAlertsCount = 0,
  });

  final String mostFrequentAbsenceDay;
  final double averageAbsentPerSession;
  final int consecutiveAbsenceAlertsCount;

  factory AbsenceFrequencyDto.fromJson(Map<String, dynamic> json) {
    return AbsenceFrequencyDto(
      mostFrequentAbsenceDay:
          json['most_frequent_absence_day'] as String? ??
          'No recorded absences',
      averageAbsentPerSession: (json['average_absent_per_session'] is num)
          ? (json['average_absent_per_session'] as num).toDouble()
          : 0.0,
      consecutiveAbsenceAlertsCount:
          json['consecutive_absence_alerts_count'] as int? ?? 0,
    );
  }
}

class AttendanceAnalyticsDto {
  const AttendanceAnalyticsDto({
    required this.period,
    required this.lowAttendanceThresholdPct,
    required this.summary,
    this.breakdown = const [],
    this.atRiskStudents = const [],
    this.topPerformers = const [],
    this.absenceFrequency = const AbsenceFrequencyDto(),
  });

  final String period;
  final double lowAttendanceThresholdPct;
  final AttendanceSummaryDto summary;
  final List<AttendanceScopeBreakdownDto> breakdown;
  final List<LowAttendanceStudentDto> atRiskStudents;
  final List<TopPerformerDto> topPerformers;
  final AbsenceFrequencyDto absenceFrequency;

  factory AttendanceAnalyticsDto.fromJson(Map<String, dynamic> json) {
    final breakdownRaw = json['breakdown'] as List<dynamic>? ?? [];
    final atRiskRaw = json['at_risk_students'] as List<dynamic>? ?? [];
    final topPerformersRaw = json['top_performers'] as List<dynamic>? ?? [];
    final absenceFreqRaw =
        json['absence_frequency'] as Map<String, dynamic>? ?? {};

    return AttendanceAnalyticsDto(
      period: json['period'] as String? ?? 'monthly',
      lowAttendanceThresholdPct: (json['low_attendance_threshold_pct'] is num)
          ? (json['low_attendance_threshold_pct'] as num).toDouble()
          : 75.0,
      summary: AttendanceSummaryDto.fromJson(
        json['summary'] as Map<String, dynamic>? ?? {},
      ),
      breakdown: breakdownRaw
          .map(
            (b) =>
                AttendanceScopeBreakdownDto.fromJson(b as Map<String, dynamic>),
          )
          .toList(),
      atRiskStudents: atRiskRaw
          .map(
            (s) => LowAttendanceStudentDto.fromJson(s as Map<String, dynamic>),
          )
          .toList(),
      topPerformers: topPerformersRaw
          .map((t) => TopPerformerDto.fromJson(t as Map<String, dynamic>))
          .toList(),
      absenceFrequency: AbsenceFrequencyDto.fromJson(absenceFreqRaw),
    );
  }
}

class TenantAttendanceSettingDto {
  const TenantAttendanceSettingDto({
    required this.lowAttendanceThresholdPct,
    this.updatedAt,
  });

  final double lowAttendanceThresholdPct;
  final String? updatedAt;

  factory TenantAttendanceSettingDto.fromJson(Map<String, dynamic> json) {
    return TenantAttendanceSettingDto(
      lowAttendanceThresholdPct: (json['low_attendance_threshold_pct'] is num)
          ? (json['low_attendance_threshold_pct'] as num).toDouble()
          : 75.0,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'low_attendance_threshold_pct': lowAttendanceThresholdPct,
  };
}
