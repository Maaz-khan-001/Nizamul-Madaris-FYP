import '../../core/enums/rbac_enums.dart';

class RbacHelper {
  RbacHelper({
    PlatformRole? platformRole,
    Set<PlatformRole> platformRoles = const {},
    this.tenantRole,
    this.scopedPermissions = const {},
    this.deniedPermissions = const {},
    this.entitlements = const {},
    this.tenantSubscriptionStatus,
    this.institutionType,
  }) : platformRoles = {...platformRoles, ?platformRole},
       platformRole =
           platformRole ?? (platformRoles.isEmpty ? null : platformRoles.first);

  final PlatformRole? platformRole;
  final Set<PlatformRole> platformRoles;
  final TenantRole? tenantRole;
  final Map<String, Set<String>> scopedPermissions;
  final Set<String> deniedPermissions;
  final Map<String, bool> entitlements;
  final String? tenantSubscriptionStatus;
  final String? institutionType;

  bool get isHybridTenant => institutionType == 'hybrid';

  bool hasPlatformRole(PlatformRole role) => platformRoles.contains(role);

  bool get hasAnyPlatformRole => platformRoles.isNotEmpty;

  bool get isPlatformAdmin => hasPlatformRole(PlatformRole.superAdmin);

  bool hasTenantRole(TenantRole role) => tenantRole == role;

  bool get isOwnerAdmin => tenantRole == TenantRole.ownerAdmin;
  bool get isAcademicManager => tenantRole == TenantRole.academicManager;
  bool get isFinanceManager => tenantRole == TenantRole.financeManager;
  bool get isStaffManager => tenantRole == TenantRole.staffManager;
  bool get isViewer => tenantRole == TenantRole.viewer;

  bool get canManageStudents =>
      (isOwnerAdmin || isAcademicManager) && !isTenantWriteLocked;

  bool get canViewStudents => isOwnerAdmin || isAcademicManager || isViewer;

  bool get canManageStaffAndJobs =>
      (isOwnerAdmin || isStaffManager) && !isTenantWriteLocked;

  bool get canViewStaffAndJobs => isOwnerAdmin || isStaffManager || isViewer;

  bool get canReviewApplications => canManageStaffAndJobs;

  bool isExplicitlyDenied(String permissionName) =>
      deniedPermissions.contains(permissionName);

  bool hasScope(String permissionName, String? requiredScope) {
    return false;
  }

  bool hasPermission(String permissionName) =>
      !isExplicitlyDenied(permissionName) &&
      (isOwnerAdmin || scopedPermissions.containsKey(permissionName));

  bool hasEntitlement(String code) => entitlements[code] == true;

  bool get isTenantWriteLocked {
    const locked = {'suspended', 'inactive', 'cancelled', 'closed'};
    return tenantSubscriptionStatus != null &&
        locked.contains(tenantSubscriptionStatus!.toLowerCase());
  }

  bool get canEnterResults =>
      (isOwnerAdmin ||
          isAcademicManager ||
          hasPermission('academic.results.submit') ||
          hasPermission('school.result.submit')) &&
      !isTenantWriteLocked &&
      (entitlements.isEmpty || hasEntitlement('academic_results_enabled'));

  bool get canMarkAttendance =>
      (isOwnerAdmin ||
          isAcademicManager ||
          tenantRole == TenantRole.attendanceMarker ||
          hasPermission('attendance.mark')) &&
      !isTenantWriteLocked &&
      (entitlements.isEmpty || hasEntitlement('attendance_enabled'));

  bool get canAccessFinance =>
      (isOwnerAdmin || isFinanceManager) &&
      (entitlements.isEmpty || hasEntitlement('finance_module_enabled'));

  bool get canCollectFees =>
      (isOwnerAdmin ||
          isFinanceManager ||
          hasPermission('fee.collection.manage')) &&
      !isTenantWriteLocked &&
      (entitlements.isEmpty || hasEntitlement('finance_module_enabled'));

  bool get canRevealCnic => hasPermission('identity.cnic.reveal');

  bool get canManageGuardianContacts =>
      (isOwnerAdmin ||
          isAcademicManager ||
          hasPermission('guardian.communication.send')) &&
      !isTenantWriteLocked;

  bool get canViewGuardianContacts =>
      isOwnerAdmin ||
      isAcademicManager ||
      isViewer ||
      hasPermission('guardian.communication.send');

  bool get canViewCommLog => isOwnerAdmin;

  bool get canViewCommSettings => isOwnerAdmin;

  bool get canEditTenantProfile => isOwnerAdmin && !isTenantWriteLocked;

  bool get canViewTenantProfile =>
      isOwnerAdmin ||
      tenantRole == TenantRole.viewer ||
      hasPermission('tenant.profile.view');

  factory RbacHelper.fromEffectivePermissions(Map<String, dynamic> json) {
    final dto = _parseEffective(json);
    return RbacHelper(
      platformRole: PlatformRole.fromString(dto.platformRole),
      platformRoles: dto.platformRoles
          .map(PlatformRole.fromString)
          .whereType<PlatformRole>()
          .toSet(),
      tenantRole: TenantRole.fromString(dto.tenantRole),
      scopedPermissions: dto.scopedPermissions,
      deniedPermissions: dto.deniedPermissions,
      entitlements: dto.entitlements,
      tenantSubscriptionStatus: dto.tenantSubscriptionStatus,
      institutionType: dto.institutionType,
    );
  }

  factory RbacHelper.fromJson(Map<String, dynamic> json) =>
      RbacHelper.fromEffectivePermissions(json);

  static _EffectiveParse _parseEffective(Map<String, dynamic> json) {
    throw UnimplementedError();
  }
}

class _EffectiveParse {
  const _EffectiveParse({
    this.platformRole,
    this.platformRoles = const [],
    this.tenantRole,
    required this.scopedPermissions,
    required this.deniedPermissions,
    required this.entitlements,
    this.tenantSubscriptionStatus,
    this.institutionType,
  });

  final String? platformRole;
  final List<String> platformRoles;
  final String? tenantRole;
  final Map<String, Set<String>> scopedPermissions;
  final Set<String> deniedPermissions;
  final Map<String, bool> entitlements;
  final String? tenantSubscriptionStatus;
  final String? institutionType;
}
