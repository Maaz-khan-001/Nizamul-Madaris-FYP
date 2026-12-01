enum AccountType {
  admin,
  studentPublic,
  institutionRep,
  teacher;

  static AccountType fromString(String value) => switch (value) {
    'admin' => AccountType.admin,
    'student_public' => AccountType.studentPublic,
    'institution_rep' => AccountType.institutionRep,
    'teacher' => AccountType.teacher,
    _ => AccountType.studentPublic,
  };

  String get value => switch (this) {
    AccountType.admin => 'admin',
    AccountType.studentPublic => 'student_public',
    AccountType.institutionRep => 'institution_rep',
    AccountType.teacher => 'teacher',
  };

  bool get isAdmin => this == AccountType.admin;
  bool get isStudent => this == AccountType.studentPublic;
  bool get isInstitution => this == AccountType.institutionRep;
  bool get isTeacher => this == AccountType.teacher;
}

enum AuthRegistrationKind { studentPublic, institution, teacher }

enum UserStatus {
  active,
  pendingVerification,
  pendingApproval,
  suspended,
  frozen,
  inactive;

  static UserStatus fromString(String value) {
    throw UnimplementedError();
  }

  String get value {
    return '';
  }

  bool get isActive => this == UserStatus.active;
  bool get needsVerification => this == UserStatus.pendingVerification;
  bool get needsApproval => this == UserStatus.pendingApproval;
  bool get isLocked =>
      this == UserStatus.suspended || this == UserStatus.frozen;
}

enum TenantStatus {
  active,
  suspended,
  inactive,
  closed;

  static TenantStatus fromString(String value) => switch (value) {
    'active' => TenantStatus.active,
    'suspended' => TenantStatus.suspended,
    'inactive' => TenantStatus.inactive,
    'closed' => TenantStatus.closed,
    _ => TenantStatus.inactive,
  };

  String get value => name;

  bool get isWriteLocked =>
      this == TenantStatus.suspended ||
      this == TenantStatus.inactive ||
      this == TenantStatus.closed;
}

enum InstitutionType {
  madrasaOnly,
  hybrid;

  static InstitutionType fromString(String value) => switch (value) {
    'madrasa_only' => InstitutionType.madrasaOnly,
    'hybrid' => InstitutionType.hybrid,
    _ => InstitutionType.madrasaOnly,
  };

  String get value => switch (this) {
    InstitutionType.madrasaOnly => 'madrasa_only',
    InstitutionType.hybrid => 'hybrid',
  };
}

enum ProfileVisibility {
  listed,
  unlisted,
  underReview,
  suspended;

  static ProfileVisibility fromString(String value) => switch (value) {
    'listed' => ProfileVisibility.listed,
    'unlisted' => ProfileVisibility.unlisted,
    'under_review' => ProfileVisibility.underReview,
    'suspended' => ProfileVisibility.suspended,
    _ => ProfileVisibility.unlisted,
  };

  String get value => switch (this) {
    ProfileVisibility.listed => 'listed',
    ProfileVisibility.unlisted => 'unlisted',
    ProfileVisibility.underReview => 'under_review',
    ProfileVisibility.suspended => 'suspended',
  };
}

enum RegistrationWorkflowStatus {
  draft,
  submitted,
  underReview,
  changesRequested,
  approved,
  rejected,
  suspended;

  static RegistrationWorkflowStatus fromString(String value) {
    throw UnimplementedError();
  }

  String get value {
    return '';
  }

  bool get canResubmit =>
      this == RegistrationWorkflowStatus.changesRequested ||
      this == RegistrationWorkflowStatus.rejected;

  bool get isTerminal =>
      this == RegistrationWorkflowStatus.approved ||
      this == RegistrationWorkflowStatus.rejected ||
      this == RegistrationWorkflowStatus.suspended;
}

enum ReviewCaseStatus {
  draft,
  submitted,
  open,
  assigned,
  underReview,
  changesRequested,
  approved,
  rejected,
  needsInfo,
  suspended,
  superseded,
  closed;

  static ReviewCaseStatus fromString(String value) {
    throw UnimplementedError();
  }

  String get value {
    return '';
  }

  bool get isTerminal =>
      this == ReviewCaseStatus.approved ||
      this == ReviewCaseStatus.rejected ||
      this == ReviewCaseStatus.closed ||
      this == ReviewCaseStatus.superseded;
}

enum ReviewDecisionType {
  approve,
  reject,
  requestChanges;

  String get value => switch (this) {
    ReviewDecisionType.approve => 'approve',
    ReviewDecisionType.reject => 'reject',
    ReviewDecisionType.requestChanges => 'request_changes',
  };
}
