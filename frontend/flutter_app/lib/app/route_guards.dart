import 'package:flutter/foundation.dart';
import '../../core/enums/app_enums.dart';
import '../../models/platform_models.dart';
import '../../services/auth/auth_models.dart';
import '../../services/rbac/rbac_helper.dart';
import '../../features/auth/presentation/providers/auth_notifier.dart';
import '../../providers/panel_context_provider.dart';

class Routes {
  Routes._();

  static const splash = '/';
  static const login = '/login';
  static const workspaceChooser = '/choose-workspace';
  static const register = '/register';
  static const registerStudent = '/register/student';
  static const registerInstitution = '/register/institution';
  static const registerTeacher = '/register/teacher';
  static const registerDraft = '/register/institution/draft';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const verifyEmail = '/verify-email';
  static const accountStatus = '/account-status';
  static const pendingApproval = '/pending-approval';
  static const pendingVerification = '/pending-verification';
  static const changesRequested = '/registration/changes-requested';
  static const rejectedRegistration = '/registration/rejected';

  static const tenantDashboard = '/tenant/dashboard';
  static const tenantProfile = '/tenant/profile';
  static const tenantProfileEdit = '/tenant/profile/edit';
  static const tenantAnalytics = '/tenant/analytics';
  static const tenantStudents = '/tenant/students';
  static const tenantStudentCreate = '/tenant/students/new';
  static const tenantStudentDetailPath = '/tenant/students/:studentId';
  static String tenantStudentDetail(String studentId) =>
      '/tenant/students/$studentId';
  static const tenantStudentPortfolioPath =
      '/tenant/students/:studentId/portfolio';
  static String tenantStudentPortfolio(String studentId) =>
      '/tenant/students/$studentId/portfolio';
  static const tenantStaff = '/tenant/staff';
  static const tenantStaffCreate = '/tenant/staff/new';
  static const tenantStaffDetailPath = '/tenant/staff/:staffId';
  static String tenantStaffDetail(String staffId) => '/tenant/staff/$staffId';
  static const tenantStaffEditPath = '/tenant/staff/:staffId/edit';
  static String tenantStaffEdit(String staffId) =>
      '/tenant/staff/$staffId/edit';
  static const tenantJobs = '/tenant/jobs';
  static const tenantJobCreate = '/tenant/jobs/new';
  static const tenantJobDetailPath = '/tenant/jobs/:postingId';
  static String tenantJobDetail(String postingId) => '/tenant/jobs/$postingId';
  static const tenantJobEditPath = '/tenant/jobs/:postingId/edit';
  static String tenantJobEdit(String postingId) =>
      '/tenant/jobs/$postingId/edit';
  static const tenantJobApplicationsPath =
      '/tenant/jobs/:postingId/applications';
  static String tenantJobApplications(String postingId) =>
      '/tenant/jobs/$postingId/applications';
  static const tenantJobApplicationDetailPath =
      '/tenant/jobs/:postingId/applications/:applicationId';
  static String tenantJobApplicationDetail(
    String postingId,
    String applicationId,
  ) => '/tenant/jobs/$postingId/applications/$applicationId';
  static const tenantReceivedApplications = '/tenant/applications';
  static const tenantNotifications = '/tenant/notifications';
  static const tenantNotificationPreferences =
      '/tenant/notifications/preferences';
  static const tenantEvents = '/tenant/events';
  static const tenantEventCreate = '/tenant/events/new';
  static const tenantEventDetailPath = '/tenant/events/:eventId';
  static String tenantEventDetail(String eventId) => '/tenant/events/$eventId';
  static const tenantEventEditPath = '/tenant/events/:eventId/edit';
  static String tenantEventEdit(String eventId) =>
      '/tenant/events/$eventId/edit';
  static const tenantSettings = '/tenant/settings';
  static const tenantTeamAccess = '/tenant/team-access';
  static const tenantChangePassword = '/tenant/settings/change-password';
  static const tenantPrivacyPolicy = '/tenant/settings/privacy-policy';
  static const tenantTerms = '/tenant/settings/terms-conditions';
  static const tenantHelpFaq = '/tenant/support/help-faq';
  static const tenantSubscription = '/tenant/subscription';
  static const tenantPaymentReceiptPath =
      '/tenant/subscription/receipts/:invoiceId';
  static String tenantPaymentReceipt(String invoiceId) =>
      '/tenant/subscription/receipts/$invoiceId';

  static const tenantAcademicsResults = '/tenant/academics/results';
  static const tenantAcademicsResultDetailPath =
      '/tenant/academics/results/:submissionId';
  static String tenantAcademicsResultDetail(String submissionId) =>
      '/tenant/academics/results/$submissionId';
  static const tenantAcademicsResultEntry = '/tenant/academics/results/entry';
  static const tenantAcademicsSyllabusFiles =
      '/tenant/academics/syllabus-files';
  static const tenantAcademicsGradeBands = '/tenant/academics/grade-bands';

  static const tenantAttendanceMarking = '/tenant/attendance/marking';
  static const tenantAttendanceCorrections = '/tenant/attendance/corrections';
  static const tenantAttendanceAnalytics = '/tenant/attendance/analytics';
  static const tenantAttendanceLowAttendance =
      '/tenant/attendance/low-attendance';

  static const tenantFinanceDashboard = '/tenant/finance';
  static const tenantFinanceIncome = '/tenant/finance/income';
  static const tenantFinanceExpense = '/tenant/finance/expense';
  static const tenantFinanceDonors = '/tenant/finance/donors';
  static const tenantFinanceDonorDetailPath = '/tenant/finance/donors/:donorId';
  static String tenantFinanceDonorDetail(String donorId) =>
      '/tenant/finance/donors/$donorId';
  static const tenantFinanceBudgets = '/tenant/finance/budgets';

  static const tenantFeeStructure = '/tenant/fees/structures';
  static const tenantFeeAssignment = '/tenant/fees/assignments';
  static const tenantFeeCollection = '/tenant/fees/collections';
  static const tenantFeeDiscounts = '/tenant/fees/discounts';
  static const tenantFeeAnalytics = '/tenant/fees/analytics';

  static const tenantExaminations = '/tenant/examinations';
  static const tenantExamCreate = '/tenant/examinations/create';
  static const tenantExamEditPath = '/tenant/examinations/:examId/edit';
  static String tenantExamEdit(String examId) =>
      '/tenant/examinations/$examId/edit';
  static const tenantExamTimetablePath =
      '/tenant/examinations/:examId/timetable';
  static String tenantExamTimetable(String examId) =>
      '/tenant/examinations/$examId/timetable';
  static const tenantExamDetailPath = '/tenant/examinations/:examId';
  static String tenantExamDetail(String examId) =>
      '/tenant/examinations/$examId';

  static const tenantSupportCases = '/tenant/support';
  static const tenantSupportNew = '/tenant/support/new';
  static const tenantSupportConfirmation = '/tenant/support/confirmation';
  static const tenantSupportCasePath = '/tenant/support/cases/:caseId';
  static String tenantSupportCase(String caseId) =>
      '/tenant/support/cases/$caseId';

  static const tenantGuardianContacts = '/tenant/parent-comm/contacts';
  static const tenantCommSettings = '/tenant/parent-comm/settings';
  static const tenantCommLog = '/tenant/parent-comm/log';

  static const adminDashboard = '/admin/dashboard';
  static const adminProfile = '/admin/profile';
  static const adminChangePassword = '/admin/profile/change-password';
  static const adminRegistrations = '/admin/registrations';
  static const adminRegistrationDetailPath = '/admin/registrations/:caseId';
  static String adminRegistrationDetail(String caseId) =>
      '/admin/registrations/$caseId';
  static const adminCredentials = '/admin/credentials';
  static const adminCredentialDetailPath = '/admin/credentials/:credentialId';
  static String adminCredentialDetail(String credentialId) =>
      '/admin/credentials/$credentialId';
  static const adminContentReports = '/admin/content-reports';
  static const adminSupportCases = '/admin/support-cases';
  static const adminNotifications = '/admin/notifications';
  static const adminNotificationPreferences =
      '/admin/notifications/preferences';
  static const adminAnnouncements = '/admin/announcements';
  static const adminSupportCasePath = '/admin/support-cases/:caseId';
  static String adminSupportCase(String caseId) =>
      '/admin/support-cases/$caseId';

  static const adminUsers = '/admin/users';
  static const adminUserDetailPath = '/admin/users/:userId';
  static String adminUserDetail(String userId) => '/admin/users/$userId';
  static const adminReferenceData = '/admin/reference-data';

  static const adminSubscriptions = '/admin/subscriptions';
  static const adminBillingSnapshotPath =
      '/admin/subscriptions/snapshots/:invoiceId';
  static String adminBillingSnapshot(String invoiceId) =>
      '/admin/subscriptions/snapshots/$invoiceId';
  static const adminAuditLogs = '/admin/audit-logs';

  static const teacherDashboard = '/teacher/dashboard';
  static const teacherAttendanceWork = '/teacher/work/attendance';
  static const teacherResultsWork = '/teacher/work/results';
  static const teacherFeeCollectionWork = '/teacher/work/fees';
  static const teacherProfile = '/teacher/profile';
  static const teacherProfileEdit = '/teacher/profile/edit';
  static const teacherCredentials = '/teacher/credentials';
  static const teacherSettings = '/teacher/settings';
  static const teacherChangePassword = '/teacher/settings/change-password';
  static const teacherPrivacyPolicy = '/teacher/settings/privacy-policy';
  static const teacherTerms = '/teacher/settings/terms-conditions';
  static const teacherHelpFaq = '/teacher/support/help-faq';
  static const teacherNotifications = '/teacher/notifications';
  static const teacherNotificationPreferences =
      '/teacher/notifications/preferences';
  static const teacherJobs = '/teacher/jobs';
  static const teacherJobDetailPath = '/teacher/jobs/:postingId';
  static String teacherJobDetail(String postingId) =>
      '/teacher/jobs/$postingId';
  static const teacherApplications = '/teacher/applications';
  static const teacherSupportCases = '/teacher/support';
  static const teacherSupportNew = '/teacher/support/new';
  static const teacherSupportConfirmation = '/teacher/support/confirmation';
  static const teacherSupportCasePath = '/teacher/support/cases/:caseId';
  static String teacherSupportCase(String caseId) =>
      '/teacher/support/cases/$caseId';

  static const studentDashboard = '/student/dashboard';
  static const studentExplore = '/student/explore';
  static const studentSavedMadaris = '/student/saved-madaris';
  static const studentInstitutionProfilePath =
      '/student/explore/institutions/:tenantId';
  static String studentInstitutionProfile(String tenantId) =>
      '/student/explore/institutions/$tenantId';
  static const studentPortfolio = '/student/portfolio';
  static const studentRecordLink = '/student/portfolio/link';
  static const studentLibrary = '/student/library';
  static String studentLibraryDetail(String documentId) =>
      '/student/library/$documentId';
  static const studentLibraryDetailPath = '/student/library/:documentId';
  static const studentNotifications = '/student/notifications';
  static const studentNotificationPreferences =
      '/student/notifications/preferences';
  static const studentEvents = '/student/events';
  static const studentEventDetailPath = '/student/events/:eventId';
  static String studentEventDetail(String eventId) =>
      '/student/events/$eventId';
  static const studentSettings = '/student/settings';
  static const studentChangePassword = '/student/settings/change-password';
  static const studentPrivacyPolicy = '/student/settings/privacy-policy';
  static const studentTerms = '/student/settings/terms-conditions';
  static const studentHelpFaq = '/student/support/help-faq';
  static const studentSupportCases = '/student/support';
  static const studentSupportNew = '/student/support/new';
  static const studentSupportConfirmation = '/student/support/confirmation';
  static const studentSupportCasePath = '/student/support/cases/:caseId';
  static String studentSupportCase(String caseId) =>
      '/student/support/cases/$caseId';
  static const publicExplore = '/public/explore';
  static const publicFavourites = '/public/favourites';
  static const publicInstitutionProfilePath = '/public/institutions/:tenantId';
  static String publicInstitutionProfile(String tenantId) =>
      '/public/institutions/$tenantId';
  static const publicEventPath = '/public/events/:eventId';
  static String publicEvent(String eventId) => '/public/events/$eventId';
  static const privacyPolicy = '/privacy-policy';
  static const termsConditions = '/terms-conditions';
  static const helpFaq = '/help-faq';

  static const libraryBrowse = '/library';
  static const librarySaved = '/library/saved';
  static const libraryMyUploads = '/library/my-uploads';
  static const libraryUpload = '/library/upload';
  static const libraryDetailPath = '/library/:documentId';
  static String libraryDetail(String documentId) => '/library/$documentId';

  static const tenantLibrary = '/tenant/library';
  static const tenantLibrarySaved = '/tenant/library/saved';
  static const tenantLibraryMyUploads = '/tenant/library/my-uploads';
  static const tenantLibraryDetailPath = '/tenant/library/:documentId';
  static String tenantLibraryDetail(String documentId) =>
      '/tenant/library/$documentId';

  static const teacherLibrary = '/teacher/library';
  static const teacherLibrarySaved = '/teacher/library/saved';
  static const teacherLibraryMyUploads = '/teacher/library/my-uploads';
  static const teacherLibraryDetailPath = '/teacher/library/:documentId';
  static String teacherLibraryDetail(String documentId) =>
      '/teacher/library/$documentId';

  static const studentLibrarySaved = '/student/library/saved';
  static const studentLibraryMyUploads = '/student/library/my-uploads';

  static const writeRoutePrefixes = [
    tenantProfileEdit,
    tenantStudentCreate,
    tenantStaffCreate,
    tenantJobCreate,
    '/tenant/academics',
    '/tenant/attendance',
    '/tenant/finance',
    '/tenant/fees',
  ];
}

String homeRouteForUser(
  AuthUser user, {
  AppPanelMode panel = AppPanelMode.tenant,
}) {
  if (panel == AppPanelMode.public && !user.isInstitutionRep) {
    return Routes.publicExplore;
  }

  if (!kIsWeb) {
    if (user.isTeacher) return Routes.teacherDashboard;
    if (user.isInstitutionRep ||
        (user.tenantId != null && user.hasTenantStaffAccess)) {
      return Routes.tenantDashboard;
    }
    if (user.isStudentPublic) return Routes.studentDashboard;
    if (user.isAdmin) return Routes.adminDashboard;
    return Routes.tenantDashboard;
  }

  if (user.isAdmin &&
      (panel == AppPanelMode.admin ||
          (panel != AppPanelMode.teacher && panel != AppPanelMode.tenant))) {
    return Routes.adminDashboard;
  }

  if (user.isTeacher || panel == AppPanelMode.teacher) {
    return Routes.teacherDashboard;
  }

  if (user.isInstitutionRep ||
      (user.tenantId != null && user.hasTenantStaffAccess)) {
    return Routes.tenantDashboard;
  }
  if (user.isStudentPublic) return Routes.studentDashboard;
  return Routes.tenantDashboard;
}

String? resolveAccountStatusRedirect({
  required AuthState? authState,
  required String location,
  required bool dismissed,
  required bool tenantWriteLocked,
}) {
  if (dismissed || authState is! Authenticated) return null;
  if (location == Routes.accountStatus) return null;

  final auth = authState;
  final reg = auth.registrationDetail;
  if (reg != null) {
    switch (reg.status) {
      case RegistrationWorkflowStatus.draft:
      case RegistrationWorkflowStatus.underReview:
      case RegistrationWorkflowStatus.submitted:
      case RegistrationWorkflowStatus.rejected:
      case RegistrationWorkflowStatus.changesRequested:
        return Routes.accountStatus;
      default:
        break;
    }
  }

  if (auth.user.status == UserStatus.pendingApproval.value) {
    return Routes.accountStatus;
  }

  if (!auth.user.isTeacher) {
    final tenantSub = auth.tenantSubscriptionStatus;
    if (tenantSub == 'grace_period' ||
        tenantSub == 'suspended' ||
        tenantSub == 'inactive') {
      return Routes.accountStatus;
    }

    if (tenantWriteLocked) {
      return Routes.accountStatus;
    }
  }

  return null;
}

String? resolveAuthRedirect({
  required AuthState? authState,
  required String location,
  required RbacHelper rbac,
  required AppPanelMode panelMode,
  bool workspaceChoiceRequired = false,
  required bool tenantWriteLocked,
  bool accountStatusDismissed = false,
}) {
  final isOnAuthRoute = _isAuthRoute(location);

  if (authState == null) {
    if (!isOnAuthRoute && location != Routes.splash) return Routes.register;
    return null;
  }

  return switch (authState) {
    Unauthenticated() => switch (location) {
      Routes.pendingVerification => '${Routes.login}?audience=student',
      Routes.splash => Routes.register,
      _ when isOnAuthRoute => null,
      _ => Routes.login,
    },
    PendingVerification() =>
      location == Routes.pendingVerification
          ? null
          : Routes.pendingVerification,
    PendingApproval() =>
      location == Routes.accountStatus ? null : Routes.accountStatus,
    DraftRegistration() =>
      location == Routes.accountStatus ? null : Routes.accountStatus,
    ChangesRequestedRegistration() =>
      location == Routes.accountStatus ? null : Routes.accountStatus,
    RejectedRegistration() =>
      location == Routes.accountStatus ? null : Routes.accountStatus,
    Authenticated(:final user) => _authenticatedRedirect(
      user: user,
      location: location,
      rbac: rbac,
      panelMode: panelMode,
      workspaceChoiceRequired: workspaceChoiceRequired,
      tenantWriteLocked: tenantWriteLocked,
      authState: authState,
      accountStatusDismissed: accountStatusDismissed,
    ),
  };
}

String? _authenticatedRedirect({
  required AuthUser user,
  required String location,
  required RbacHelper rbac,
  required AppPanelMode panelMode,
  required bool workspaceChoiceRequired,
  required bool tenantWriteLocked,
  required AuthState authState,
  required bool accountStatusDismissed,
}) {
  if (workspaceChoiceRequired) {
    return location == Routes.workspaceChooser ? null : Routes.workspaceChooser;
  }
  if (location == Routes.workspaceChooser) {
    return homeRouteForUser(user, panel: panelMode);
  }
  final statusRedirect = _isSubmitterSupportRoute(location)
      ? null
      : resolveAccountStatusRedirect(
          authState: authState,
          location: location,
          dismissed: accountStatusDismissed,
          tenantWriteLocked: tenantWriteLocked,
        );
  if (statusRedirect != null) return statusRedirect;

  if (location == Routes.accountStatus ||
      location == Routes.pendingApproval ||
      location == Routes.changesRequested ||
      location == Routes.rejectedRegistration ||
      location == Routes.registerDraft) {
    final needsStatus = resolveAccountStatusRedirect(
      authState: authState,
      location: Routes.tenantDashboard,
      dismissed: accountStatusDismissed,
      tenantWriteLocked: tenantWriteLocked,
    );
    if (needsStatus != null) {
      return null;
    }
    return homeRouteForUser(user, panel: panelMode);
  }

  if (user.isAdmin && location.startsWith('/admin') && !kIsWeb) {
    return homeRouteForUser(user);
  }

  final isOnAuthEntry = _isAuthEntryRoute(location);

  if (user.isTeacher) {
    if (location == Routes.splash || isOnAuthEntry) {
      return Routes.teacherDashboard;
    }

    final isTeacherExamReadRoute = location.startsWith(
      Routes.tenantExaminations,
    );

    if ((location.startsWith('/tenant/') && !isTeacherExamReadRoute) ||
        location.startsWith('/student/')) {
      return Routes.teacherDashboard;
    }
  }

  if (user.isStudentPublic && !user.isInstitutionRep && !user.isTeacher) {
    if (location.startsWith('/tenant/') ||
        location.startsWith('/teacher/') ||
        location.startsWith('/admin/')) {
      return Routes.studentDashboard;
    }
  }

  if (user.isInstitutionRep ||
      (user.tenantId != null && user.hasTenantStaffAccess)) {
    if (location.startsWith('/student/')) {
      return Routes.tenantDashboard;
    }
    if (location == Routes.splash || isOnAuthEntry) {
      return Routes.tenantDashboard;
    }
  }

  if (location == Routes.splash || isOnAuthEntry) {
    return homeRouteForUser(user, panel: panelMode);
  }

  if (!user.isTeacher &&
      tenantWriteLocked &&
      (Routes.writeRoutePrefixes.any((p) => location.startsWith(p)) ||
          _isTenantStaffEditRoute(location))) {
    return homeRouteForUser(user, panel: panelMode);
  }

  if (panelMode == AppPanelMode.public &&
      (location.startsWith('/tenant/') || location.startsWith('/admin/'))) {
    return Routes.publicExplore;
  }

  if (location.startsWith('/admin') && user.platformRoles.isEmpty) {
    return homeRouteForUser(user, panel: panelMode);
  }

  return null;
}

bool _isSubmitterSupportRoute(String location) {
  return location.startsWith(Routes.tenantSupportCases) ||
      location.startsWith(Routes.teacherSupportCases) ||
      location.startsWith(Routes.studentSupportCases);
}

bool _isTenantStaffEditRoute(String location) {
  final parts = location.split('/').where((p) => p.isNotEmpty).toList();
  return parts.length == 4 &&
      parts[0] == 'tenant' &&
      parts[1] == 'staff' &&
      parts[3] == 'edit';
}

bool _isAuthEntryRoute(String location) {
  return location.startsWith('/login') ||
      location.startsWith('/register') ||
      location == Routes.forgotPassword ||
      location == Routes.resetPassword ||
      location == Routes.verifyEmail;
}

bool _isAuthRoute(String location) {
  return _isAuthEntryRoute(location) ||
      location == Routes.accountStatus ||
      location == Routes.pendingApproval ||
      location == Routes.pendingVerification ||
      location == Routes.changesRequested ||
      location == Routes.rejectedRegistration ||
      location == Routes.registerDraft;
}

bool canShowGoogleSignIn({
  required FeatureFlags flags,
  required AccountType? registeringAs,
}) {
  if (!flags.googleOAuthEnabled) return false;
  return registeringAs == AccountType.studentPublic;
}
