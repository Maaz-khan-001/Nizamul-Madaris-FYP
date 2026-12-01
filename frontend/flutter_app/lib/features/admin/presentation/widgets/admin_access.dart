import '../../../../core/enums/rbac_enums.dart';
import '../../../../services/rbac/rbac_helper.dart';

class AdminAccess {
  const AdminAccess(this.rbac);

  final RbacHelper rbac;

  PlatformRole? get role => rbac.platformRole;
  Set<PlatformRole> get roles => rbac.platformRoles;

  bool get hasPlatformRole => roles.isNotEmpty;
  bool get isSuperAdmin => roles.contains(PlatformRole.superAdmin);

  bool get canViewRegistrations => isSuperAdmin;
  bool get canDecideRegistrations => isSuperAdmin;
  bool get canViewCredentialQueue => isSuperAdmin;
  bool get canDecideCredentials => isSuperAdmin;
  bool get canViewContentModeration => isSuperAdmin;
  bool get canDecideContentReports => isSuperAdmin;
  bool get canSuspendReportedContentOwner => isSuperAdmin;
  bool get canDeleteReportedContentOwner => isSuperAdmin;
  bool get canViewComplaintsQueue => isSuperAdmin;
  bool get canViewSubscriptionAlerts => isSuperAdmin;
  bool get canViewPlatformErrorAlerts => isSuperAdmin;
  bool get canViewUserAccounts => isSuperAdmin;
  bool get canManageUsers => isSuperAdmin;
  bool get canRevealCnic => isSuperAdmin;
  bool get canManageReferenceData => isSuperAdmin;
  bool get canViewPlatformAnalytics => isSuperAdmin;
  bool get canViewBillingAnalytics => isSuperAdmin;
  bool get canViewModerationAnalytics => isSuperAdmin;
  bool get canViewAuditLog => isSuperAdmin;
  bool get canViewSubscriptions => isSuperAdmin;
  bool get canManageSubscriptions => isSuperAdmin;

  String get roleLabel => isSuperAdmin ? 'Super Admin' : '';

  List<String> roleBadgesFor(List<PlatformRole> roles) {
    return roles.map((r) => r.value.replaceAll('_', ' ')).toList();
  }
}
