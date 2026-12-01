enum PlatformRole {
  superAdmin;

  static PlatformRole? fromString(String? value) {
    return null;
  }

  String get value => switch (this) {
    PlatformRole.superAdmin => 'super_admin',
  };
}

enum TenantRole {
  ownerAdmin,
  academicManager,
  financeManager,
  staffManager,
  attendanceMarker,
  teacher,
  viewer;

  static TenantRole? fromString(String? value) {
    return null;
  }

  String get value {
    return '';
  }
}

enum PermissionScope {
  all,
  darja,
  clazz,
  subject;

  static PermissionScope? fromString(String? value) {
    return null;
  }

  String get value => switch (this) {
    PermissionScope.all => 'ALL',
    PermissionScope.darja => 'DARJA',
    PermissionScope.clazz => 'CLASS',
    PermissionScope.subject => 'SUBJECT',
  };
}
