import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/admin/presentation/widgets/admin_shell.dart';
import '../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../features/admin/presentation/screens/admin_profile_screen.dart';
import '../features/admin/presentation/screens/registration_queue_screen.dart';
import '../features/admin/presentation/screens/registration_review_detail_screen.dart';
import '../features/admin/data/models/admin_moderation_dto.dart';
import '../features/admin/presentation/screens/content_moderation_screen.dart';
import '../features/admin/presentation/screens/credential_queue_screen.dart';
import '../features/admin/presentation/screens/credential_review_detail_screen.dart';
import '../features/admin/data/models/admin_user_dto.dart';
import '../features/admin/presentation/screens/user_account_list_screen.dart';
import '../features/admin/presentation/screens/user_account_detail_screen.dart';
import '../features/admin/presentation/screens/platform_reference_data_screen.dart';
import '../features/admin/presentation/screens/institution_subscription_list_screen.dart';
import '../features/admin/presentation/screens/billing_snapshot_detail_screen.dart';
import '../features/admin/presentation/screens/admin_audit_log_screen.dart';
import '../features/complaints/data/models/support_case_dto.dart';
import '../features/complaints/presentation/screens/admin_support_case_detail_screen.dart';
import '../features/complaints/presentation/screens/admin_support_case_queue_screen.dart';
import '../features/complaints/presentation/screens/support_case_confirmation_screen.dart';
import '../features/complaints/presentation/screens/support_case_detail_screen.dart';
import '../features/complaints/presentation/screens/support_case_submission_screen.dart';
import '../features/complaints/presentation/screens/support_cases_screen.dart';
import '../features/auth/presentation/screens/account_home_screens.dart';
import '../features/auth/presentation/screens/account_settings_screen.dart';
import '../features/auth/presentation/screens/change_password_screen.dart';
import '../features/settings/presentation/screens/privacy_policy_screen.dart';
import '../features/settings/presentation/screens/terms_conditions_screen.dart';
import '../features/settings/presentation/screens/help_faq_screen.dart';
import '../features/auth/presentation/providers/auth_notifier.dart';
import '../features/tenant/presentation/screens/institution_profile_editor_screen.dart';
import '../features/tenant/presentation/screens/institution_profile_screen.dart';
import '../features/tenant/presentation/screens/received_applications_screen.dart';
import '../features/tenant/presentation/screens/staff_jobs_screen.dart';
import '../features/tenant/presentation/screens/staff_profile_screen.dart';
import '../features/tenant/presentation/screens/student_editor_screen.dart';
import '../features/tenant/presentation/screens/student_portfolio_screen.dart';
import '../features/tenant/presentation/screens/student_records_screen.dart';
import '../features/academics/presentation/screens/academic_results_hub_screen.dart';
import '../features/academics/presentation/screens/academic_result_entry_screen.dart';
import '../features/academics/presentation/screens/academic_result_detail_screen.dart';
import '../features/academics/presentation/screens/academic_syllabus_files_screen.dart';
import '../features/academics/presentation/screens/academic_grade_bands_screen.dart';
import '../features/finance/presentation/screens/finance_dashboard_screen.dart';
import '../features/finance/presentation/screens/finance_income_screen.dart';
import '../features/finance/presentation/screens/finance_expense_screen.dart';
import '../features/finance/presentation/screens/finance_donors_screen.dart';
import '../features/finance/presentation/screens/finance_donor_detail_screen.dart';
import '../features/finance/presentation/screens/finance_budget_screen.dart';
import '../features/fees/presentation/screens/fee_analytics_screen.dart';
import '../features/fees/presentation/screens/fee_assignment_screen.dart';
import '../features/fees/presentation/screens/fee_collection_screen.dart';
import '../features/fees/presentation/screens/fee_discounts_screen.dart';
import '../features/fees/presentation/screens/fee_structures_screen.dart';
import '../features/attendance/presentation/screens/attendance_marking_screen.dart';
import '../features/attendance/presentation/screens/attendance_analytics_screen.dart';
import '../features/attendance/presentation/screens/attendance_low_attendance_screen.dart';
import '../features/attendance/presentation/screens/attendance_corrections_screen.dart';
import '../features/examinations/presentation/screens/exam_list_screen.dart';
import '../features/examinations/presentation/screens/exam_editor_screen.dart';
import '../features/examinations/presentation/screens/exam_timetable_screen.dart';
import '../features/examinations/presentation/screens/exam_detail_screen.dart';
import '../features/library/presentation/screens/library_browse_screen.dart';
import '../features/library/presentation/screens/library_document_detail_screen.dart';
import '../features/library/presentation/screens/my_library_uploads_screen.dart';
import '../features/library/presentation/screens/saved_library_screen.dart';
import '../features/library/data/models/library_dto.dart';
import '../features/search/presentation/screens/public_explore_screen.dart';
import '../features/search/presentation/screens/favourites_screen.dart';
import '../features/portfolio/presentation/screens/my_portfolio_screen.dart';
import '../features/portfolio/presentation/screens/student_record_link_screen.dart';
import '../features/guardian/presentation/screens/guardian_contacts_screen.dart';
import '../features/guardian/presentation/screens/communication_settings_screen.dart';
import '../features/guardian/presentation/screens/communication_log_screen.dart';
import '../features/tenant/presentation/screens/public_madrasa_profile_screen.dart';
import '../features/tenant/presentation/screens/tenant_dashboard_screen.dart';
import '../features/tenant/presentation/screens/team_access_screen.dart';
import '../features/tenant/data/models/module2_dto.dart';
import '../shared/widgets/navigation/app_role_chrome.dart';
import '../features/tenant/presentation/widgets/tenant_chrome.dart';
import '../features/tenant/presentation/widgets/tenant_drawer.dart';
import '../features/tenant/presentation/widgets/tenant_layout.dart';
import '../features/auth/presentation/providers/account_status_provider.dart';
import '../features/auth/presentation/screens/account_status_interstitial_screen.dart';
import '../features/auth/presentation/screens/auth_landing_screen.dart';
import '../features/auth/presentation/screens/email_verification_screen.dart';
import '../features/auth/presentation/screens/institution_register_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/notifications_events/presentation/screens/notification_center_screen.dart';
import '../features/notifications_events/presentation/screens/event_screens.dart';
import '../features/notifications_events/presentation/screens/admin_announcement_screen.dart';
import '../features/auth/presentation/screens/password_reset_screens.dart';
import '../features/auth/presentation/screens/student_register_screen.dart';
import '../features/auth/presentation/screens/teacher_register_screen.dart';
import '../providers/panel_context_provider.dart';
import '../providers/platform_providers.dart';
import '../theme/app_theme_tokens.dart';
import '../features/teacher/presentation/screens/teacher_applications_screen.dart';
import '../features/teacher/presentation/screens/teacher_credentials_screen.dart';
import '../features/teacher/presentation/screens/teacher_dashboard_screen.dart';
import '../features/teacher/presentation/screens/teacher_job_browse_screen.dart';
import '../features/teacher/presentation/screens/teacher_job_detail_screen.dart';
import '../features/teacher/presentation/screens/teacher_profile_editor_screen.dart';
import '../features/teacher/presentation/screens/teacher_view_profile_screen.dart';
import '../features/teacher/presentation/widgets/teacher_chrome.dart';
import '../features/teacher/presentation/widgets/teacher_drawer.dart';
import '../features/student/presentation/widgets/student_chrome.dart';
import '../features/student/presentation/widgets/student_drawer.dart';
import '../features/subscriptions/data/models/subscription_dto.dart';
import '../features/subscriptions/presentation/screens/payment_receipt_screen.dart';
import '../features/subscriptions/presentation/screens/tenant_subscription_screen.dart';
import 'route_guards.dart';
import '../services/rbac/rbac_helper.dart';
import '../shared/widgets/form_pickers.dart';

export 'route_guards.dart' show Routes;

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(panelModeProvider, (_, _) => refresh.value++);
  ref.listen(accountStatusDismissedProvider, (_, _) => refresh.value++);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      if (authAsync.isLoading) return null;

      if (authAsync.asData?.value is Unauthenticated) {
        return resolveAuthRedirect(
          authState: const Unauthenticated(),
          location: state.matchedLocation,
          rbac: RbacHelper(),
          panelMode: AppPanelMode.tenant,
          tenantWriteLocked: false,
        );
      }

      return resolveAuthRedirect(
        authState: authAsync.asData?.value,
        location: state.matchedLocation,
        rbac: ref.read(rbacProvider),
        panelMode: ref.read(panelModeProvider),
        tenantWriteLocked: ref.read(isTenantWriteLockedProvider),
        accountStatusDismissed: ref.read(accountStatusDismissedProvider),
      );
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const AuthLandingScreen(),
      ),
      GoRoute(
        path: Routes.registerStudent,
        builder: (context, state) => const StudentRegisterScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.resetPassword,
        builder: (context, state) {
          final token = state.uri.queryParameters['token'];
          return ResetPasswordScreen(token: token);
        },
      ),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (context, state) {
          final token = state.uri.queryParameters['token'];
          return VerifyEmailScreen(token: token);
        },
      ),
      GoRoute(
        path: Routes.pendingVerification,
        builder: (context, state) => const EmailVerificationPendingScreen(),
      ),
      GoRoute(
        path: Routes.accountStatus,
        builder: (context, state) => const AccountStatusInterstitialScreen(),
      ),
      GoRoute(
        path: Routes.pendingApproval,
        builder: (context, state) => const AccountStatusInterstitialScreen(),
      ),
      GoRoute(
        path: Routes.registerDraft,
        builder: (context, state) => const AccountStatusInterstitialScreen(),
      ),
      GoRoute(
        path: Routes.changesRequested,
        builder: (context, state) => const AccountStatusInterstitialScreen(),
      ),
      GoRoute(
        path: Routes.rejectedRegistration,
        builder: (context, state) => const AccountStatusInterstitialScreen(),
      ),
      GoRoute(
        path: Routes.registerInstitution,
        builder: (context, state) => const InstitutionRegisterScreen(),
      ),
      GoRoute(
        path: Routes.registerTeacher,
        builder: (context, state) => const TeacherRegisterScreen(),
      ),
      GoRoute(
        path: Routes.publicExplore,
        builder: (context, state) => const PublicExploreScreen(),
      ),
      GoRoute(
        path: Routes.publicFavourites,
        builder: (context, state) => const FavouritesScreen(),
      ),
      GoRoute(
        path: Routes.publicInstitutionProfilePath,
        builder: (context, state) => PublicMadrasaProfileScreen(
          tenantId: state.pathParameters['tenantId']!,
        ),
      ),
      GoRoute(
        path: Routes.publicEventPath,
        builder: (context, state) =>
            PublicEventDetailScreen(eventId: state.pathParameters['eventId']!),
      ),
      GoRoute(
        path: Routes.privacyPolicy,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: Routes.termsConditions,
        builder: (context, state) => const TermsConditionsScreen(),
      ),
      GoRoute(
        path: Routes.helpFaq,
        builder: (context, state) => const HelpFaqScreen(),
      ),
      ShellRoute(
        builder: (context, router, child) => _TenantShell(child: child),
        routes: [
          GoRoute(
            path: Routes.tenantDashboard,
            builder: (context, state) => const TenantDashboardScreen(),
          ),

          GoRoute(
            path: Routes.tenantSupportCases,
            builder: (context, state) => SupportCasesScreen(
              newSubmissionRoute: Routes.tenantSupportNew,
              caseRoute: Routes.tenantSupportCase,
            ),
          ),
          GoRoute(
            path: Routes.tenantSupportNew,
            builder: (context, state) => const SupportCaseSubmissionScreen(
              casesRoute: Routes.tenantSupportCases,
              confirmationRoute: Routes.tenantSupportConfirmation,
            ),
          ),
          GoRoute(
            path: Routes.tenantSupportConfirmation,
            builder: (context, state) => SupportCaseConfirmationScreen(
              receipt: state.extra is SupportCaseReceipt
                  ? state.extra as SupportCaseReceipt
                  : null,
              casesRoute: Routes.tenantSupportCases,
              newSubmissionRoute: Routes.tenantSupportNew,
              dashboardRoute: Routes.tenantDashboard,
            ),
          ),
          GoRoute(
            path: Routes.tenantSupportCasePath,
            builder: (context, state) => SupportCaseDetailScreen(
              caseId: state.pathParameters['caseId']!,
              casesRoute: Routes.tenantSupportCases,
              newSubmissionRoute: Routes.tenantSupportNew,
            ),
          ),
          GoRoute(
            path: Routes.tenantAcademicsResults,
            builder: (context, state) => const AcademicResultsHubScreen(),
          ),
          GoRoute(
            path: Routes.tenantTeamAccess,
            builder: (context, state) => const TeamAccessScreen(),
          ),
          GoRoute(
            path: Routes.tenantAcademicsResultEntry,
            builder: (context, state) => AcademicResultEntryScreen(
              initialTrack:
                  state.uri.queryParameters['track'] ?? 'dars_e_nizami',
            ),
          ),
          GoRoute(
            path: Routes.tenantAcademicsResultDetailPath,
            builder: (context, state) => AcademicResultDetailScreen(
              submissionId: state.pathParameters['submissionId']!,
              track: state.uri.queryParameters['track'] ?? 'dars_e_nizami',
            ),
          ),

          GoRoute(
            path: Routes.tenantAcademicsSyllabusFiles,
            builder: (context, state) => const AcademicSyllabusFilesScreen(),
          ),

          GoRoute(
            path: Routes.tenantAcademicsGradeBands,
            builder: (context, state) => const AcademicGradeBandsScreen(),
          ),
          GoRoute(
            path: Routes.tenantAttendanceMarking,
            builder: (context, state) => AttendanceMarkingScreen(
              initialTrack: state.uri.queryParameters['track'] ?? 'madrasa',
              initialDarjaId: state.uri.queryParameters['darja_id'],
              initialSchoolClassId:
                  state.uri.queryParameters['school_class_id'],
              initialDate: state.uri.queryParameters['date'],
            ),
          ),
          GoRoute(
            path: Routes.tenantAttendanceAnalytics,
            builder: (context, state) => const AttendanceAnalyticsScreen(),
          ),
          GoRoute(
            path: Routes.tenantAttendanceLowAttendance,
            builder: (context, state) => const AttendanceLowAttendanceScreen(),
          ),

          GoRoute(
            path: Routes.tenantAttendanceCorrections,
            builder: (context, state) => const AttendanceCorrectionsScreen(),
          ),

          GoRoute(
            path: Routes.tenantExaminations,
            builder: (context, state) => const ExamListScreen(),
          ),

          GoRoute(
            path: Routes.tenantExamCreate,
            builder: (context, state) => const ExamEditorScreen(),
          ),
          GoRoute(
            path: Routes.tenantExamEditPath,
            builder: (context, state) =>
                ExamEditorScreen(examId: state.pathParameters['examId']!),
          ),
          GoRoute(
            path: Routes.tenantExamTimetablePath,
            builder: (context, state) =>
                ExamTimetableScreen(examId: state.pathParameters['examId']!),
          ),
          GoRoute(
            path: Routes.tenantExamDetailPath,
            builder: (context, state) =>
                ExamDetailScreen(examId: state.pathParameters['examId']!),
          ),
          GoRoute(
            path: Routes.tenantFinanceDashboard,
            builder: (context, state) => const FinanceDashboardScreen(),
          ),
          GoRoute(
            path: Routes.tenantFinanceIncome,
            builder: (context, state) => const FinanceIncomeScreen(),
          ),
          GoRoute(
            path: Routes.tenantFinanceExpense,
            builder: (context, state) => const FinanceExpenseScreen(),
          ),
          GoRoute(
            path: Routes.tenantFinanceDonors,
            builder: (context, state) => const FinanceDonorsScreen(),
          ),
          GoRoute(
            path: Routes.tenantFinanceDonorDetailPath,
            builder: (context, state) => FinanceDonorDetailScreen(
              donorId: state.pathParameters['donorId']!,
            ),
          ),
          GoRoute(
            path: Routes.tenantFinanceBudgets,
            builder: (context, state) => const FinanceBudgetScreen(),
          ),

          GoRoute(
            path: Routes.tenantFeeStructure,
            builder: (context, state) => const FeeStructuresScreen(),
          ),
          GoRoute(
            path: Routes.tenantFeeAssignment,
            builder: (context, state) => const FeeAssignmentScreen(),
          ),
          GoRoute(
            path: Routes.tenantFeeCollection,
            builder: (context, state) => FeeCollectionScreen(
              initialStudentId: state.uri.queryParameters['studentId'],
            ),
          ),
          GoRoute(
            path: Routes.tenantFeeDiscounts,
            builder: (context, state) => const FeeDiscountsScreen(),
          ),
          GoRoute(
            path: Routes.tenantFeeAnalytics,
            builder: (context, state) => const FeeAnalyticsScreen(),
          ),

          GoRoute(
            path: Routes.tenantLibrary,
            builder: (context, state) => const LibraryBrowseScreen(
              fallbackRoute: Routes.tenantDashboard,
              myUploadsRoute: Routes.tenantLibraryMyUploads,
              detailRoutePrefix: '/tenant/library',
            ),
          ),
          GoRoute(
            path: Routes.tenantStudents,
            builder: (context, state) => const StudentRecordsScreen(),
          ),
          GoRoute(
            path: Routes.tenantStudentCreate,
            builder: (context, state) => const StudentEditorScreen(),
          ),
          GoRoute(
            path: Routes.tenantStudentPortfolioPath,
            builder: (context, state) => StudentPortfolioScreen(
              studentId: state.pathParameters['studentId']!,
            ),
          ),
          GoRoute(
            path: Routes.tenantStudentDetailPath,
            builder: (context, state) => StudentEditorScreen(
              studentId: state.pathParameters['studentId']!,
            ),
          ),
          GoRoute(
            path: Routes.tenantStaff,
            builder: (context, state) => const StaffListScreen(),
          ),
          GoRoute(
            path: Routes.tenantStaffCreate,
            builder: (context, state) => const StaffEditorScreen(),
          ),
          GoRoute(
            path: Routes.tenantStaffEditPath,
            builder: (context, state) => StaffEditorScreen(
              staffId: state.pathParameters['staffId']!,
              initial: state.extra is StaffAppointmentDto
                  ? state.extra as StaffAppointmentDto
                  : null,
            ),
          ),
          GoRoute(
            path: Routes.tenantStaffDetailPath,
            builder: (context, state) => StaffProfileScreen(
              staffId: state.pathParameters['staffId']!,
              initial: state.extra is StaffAppointmentDto
                  ? state.extra as StaffAppointmentDto
                  : null,
            ),
          ),
          GoRoute(
            path: Routes.tenantJobs,
            builder: (context, state) => const JobPostingsScreen(),
          ),
          GoRoute(
            path: Routes.tenantJobCreate,
            builder: (context, state) => const JobPostingEditorScreen(),
          ),
          GoRoute(
            path: Routes.tenantJobDetailPath,
            builder: (context, state) => JobPostingViewScreen(
              postingId: state.pathParameters['postingId']!,
              initial: state.extra is JobPostingDto
                  ? state.extra as JobPostingDto
                  : null,
            ),
          ),
          GoRoute(
            path: Routes.tenantJobEditPath,
            builder: (context, state) => JobPostingEditorScreen(
              postingId: state.pathParameters['postingId']!,
              initial: state.extra is JobPostingDto
                  ? state.extra as JobPostingDto
                  : null,
            ),
          ),
          GoRoute(
            path: Routes.tenantJobApplicationsPath,
            builder: (context, state) => ApplicationReviewListScreen(
              postingId: state.pathParameters['postingId']!,
            ),
          ),
          GoRoute(
            path: Routes.tenantReceivedApplications,
            builder: (context, state) => const ReceivedApplicationsScreen(),
          ),
          GoRoute(
            path: Routes.tenantJobApplicationDetailPath,
            builder: (context, state) => ApplicationDecisionScreen(
              postingId: state.pathParameters['postingId']!,
              applicationId: state.pathParameters['applicationId']!,
              initial: state.extra is JobApplicationDto
                  ? state.extra as JobApplicationDto
                  : null,
            ),
          ),
          GoRoute(
            path: Routes.tenantProfile,
            builder: (context, state) => const InstitutionProfileScreen(),
          ),
          GoRoute(
            path: Routes.tenantProfileEdit,
            builder: (context, state) => const InstitutionProfileEditorScreen(),
          ),
          GoRoute(
            path: Routes.tenantNotifications,
            builder: (context, state) => const NotificationCenterScreen(
              fallbackRoute: Routes.tenantDashboard,
              preferencesRoute: Routes.tenantNotificationPreferences,
            ),
          ),
          GoRoute(
            path: Routes.tenantNotificationPreferences,
            builder: (context, state) => const NotificationPreferencesScreen(
              fallbackRoute: Routes.tenantNotifications,
            ),
          ),
          GoRoute(
            path: Routes.tenantEvents,
            builder: (context, state) => const TenantEventsScreen(),
          ),
          GoRoute(
            path: Routes.tenantEventCreate,
            builder: (context, state) => const TenantEventEditorScreen(),
          ),
          GoRoute(
            path: Routes.tenantEventEditPath,
            builder: (context, state) => TenantEventEditorScreen(
              eventId: state.pathParameters['eventId']!,
            ),
          ),
          GoRoute(
            path: Routes.tenantEventDetailPath,
            builder: (context, state) => PublicEventDetailScreen(
              eventId: state.pathParameters['eventId']!,
              shellFallbackRoute: Routes.tenantEvents,
            ),
          ),
          GoRoute(
            path: Routes.tenantSettings,
            builder: (context, state) => const AccountSettingsScreen(),
          ),
          GoRoute(
            path: Routes.tenantChangePassword,
            builder: (context, state) => const ChangePasswordScreen(),
          ),

          GoRoute(
            path: Routes.tenantPrivacyPolicy,
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
          GoRoute(
            path: Routes.tenantTerms,
            builder: (context, state) => const TermsConditionsScreen(),
          ),
          GoRoute(
            path: Routes.tenantHelpFaq,
            builder: (context, state) => const HelpFaqScreen(),
          ),
          GoRoute(
            path: Routes.tenantSubscription,
            builder: (context, state) => const TenantSubscriptionScreen(),
          ),
          GoRoute(
            path: Routes.tenantPaymentReceiptPath,
            builder: (context, state) => PaymentReceiptScreen(
              invoiceId: state.pathParameters['invoiceId']!,
              invoice: state.extra is BillingInvoiceDto
                  ? state.extra as BillingInvoiceDto
                  : null,
            ),
          ),
          GoRoute(
            path: Routes.tenantLibrary,
            builder: (context, state) => const LibraryBrowseScreen(
              fallbackRoute: Routes.tenantDashboard,
              detailRoutePrefix: '/tenant/library',
              myUploadsRoute: Routes.tenantLibraryMyUploads,
            ),
          ),
          GoRoute(
            path: Routes.tenantLibrarySaved,
            builder: (context, state) => const SavedLibraryScreen(
              fallbackRoute: Routes.tenantLibrary,
              detailRoutePrefix: '/tenant/library',
            ),
          ),
          GoRoute(
            path: Routes.tenantLibraryMyUploads,
            builder: (context, state) => const MyLibraryUploadsScreen(
              fallbackRoute: Routes.tenantLibrary,
            ),
          ),
          GoRoute(
            path: Routes.tenantLibraryDetailPath,
            builder: (context, state) {
              final documentId = state.pathParameters['documentId'] ?? '';
              final initial = state.extra is LibraryDocumentDto
                  ? state.extra as LibraryDocumentDto
                  : null;
              return LibraryDocumentDetailScreen(
                documentId: documentId,
                initialDocument: initial,
                fallbackRoute: Routes.tenantLibrary,
              );
            },
          ),
          GoRoute(
            path: Routes.tenantGuardianContacts,
            builder: (context, state) => GuardianContactsScreen(
              initialStudentId: state.uri.queryParameters['studentId'],
            ),
          ),
          GoRoute(
            path: Routes.tenantCommSettings,
            builder: (context, state) => const CommunicationSettingsScreen(),
          ),
          GoRoute(
            path: Routes.tenantCommLog,
            builder: (context, state) => CommunicationLogScreen(
              initialStudentId: state.uri.queryParameters['studentId'],
            ),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, router, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: Routes.adminDashboard,
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: Routes.adminProfile,
            builder: (context, state) => const AdminProfileScreen(),
          ),
          GoRoute(
            path: Routes.adminChangePassword,
            builder: (context, state) => const ChangePasswordScreen(),
          ),
          GoRoute(
            path: Routes.adminRegistrations,
            builder: (context, state) => const RegistrationQueueScreen(),
          ),
          GoRoute(
            path: Routes.adminRegistrationDetailPath,
            builder: (context, state) => RegistrationReviewDetailScreen(
              caseId: state.pathParameters['caseId']!,
            ),
          ),
          GoRoute(
            path: Routes.adminCredentials,
            builder: (context, state) => const CredentialQueueScreen(),
          ),
          GoRoute(
            path: Routes.adminCredentialDetailPath,
            builder: (context, state) => CredentialReviewDetailScreen(
              credentialId: state.pathParameters['credentialId']!,
              initialCredential: state.extra is AdminCredentialDto
                  ? state.extra as AdminCredentialDto
                  : null,
            ),
          ),
          GoRoute(
            path: Routes.adminContentReports,
            builder: (context, state) => const ContentModerationScreen(),
          ),
          GoRoute(
            path: Routes.adminSupportCases,
            builder: (context, state) => const AdminSupportCaseQueueScreen(),
          ),
          GoRoute(
            path: Routes.adminSupportCasePath,
            builder: (context, state) => AdminSupportCaseDetailScreen(
              caseId: state.pathParameters['caseId']!,
            ),
          ),
          GoRoute(
            path: Routes.adminNotifications,
            builder: (context, state) => const NotificationCenterScreen(
              fallbackRoute: Routes.adminDashboard,
              preferencesRoute: Routes.adminNotificationPreferences,
            ),
          ),
          GoRoute(
            path: Routes.adminNotificationPreferences,
            builder: (context, state) => const NotificationPreferencesScreen(
              fallbackRoute: Routes.adminNotifications,
            ),
          ),
          GoRoute(
            path: Routes.adminAnnouncements,
            builder: (context, state) => const AdminAnnouncementScreen(),
          ),
          GoRoute(
            path: Routes.adminUsers,
            builder: (context, state) {
              final accountType = state.uri.queryParameters['account_type'];
              return UserAccountListScreen(
                initialAccountType: accountType,
                initialQuery: state.uri.queryParameters['q'],
              );
            },
          ),
          GoRoute(
            path: Routes.adminUserDetailPath,
            builder: (context, state) {
              final userId = state.pathParameters['userId']!;
              final initial = state.extra is AdminUserDto
                  ? state.extra as AdminUserDto
                  : null;
              return UserAccountDetailScreen(
                userId: userId,
                initialUser: initial,
              );
            },
          ),
          GoRoute(
            path: Routes.adminReferenceData,
            builder: (context, state) => const PlatformReferenceDataScreen(),
          ),
          GoRoute(
            path: Routes.adminSubscriptions,
            builder: (context, state) =>
                const InstitutionSubscriptionListScreen(),
          ),

          GoRoute(
            path: Routes.adminBillingSnapshotPath,
            builder: (context, state) {
              final invoiceId = state.pathParameters['invoiceId']!;
              return BillingSnapshotDetailScreen(invoiceId: invoiceId);
            },
          ),

          GoRoute(
            path: Routes.adminAuditLogs,
            builder: (context, state) => const AdminAuditLogScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, router, child) => _TeacherShell(child: child),
        routes: [
          GoRoute(
            path: Routes.teacherDashboard,
            builder: (context, state) => const TeacherDashboardScreen(),
          ),
          GoRoute(
            path: Routes.teacherAttendanceWork,
            builder: (context, state) => const AttendanceMarkingScreen(),
          ),
          GoRoute(
            path: Routes.teacherResultsWork,
            builder: (context, state) => const AcademicResultEntryScreen(),
          ),
          GoRoute(
            path: Routes.teacherFeeCollectionWork,
            builder: (context, state) => const FeeCollectionScreen(),
          ),
          GoRoute(
            path: Routes.teacherSupportCases,
            builder: (context, state) => SupportCasesScreen(
              newSubmissionRoute: Routes.teacherSupportNew,
              caseRoute: Routes.teacherSupportCase,
            ),
          ),
          GoRoute(
            path: Routes.teacherSupportNew,
            builder: (context, state) => const SupportCaseSubmissionScreen(
              casesRoute: Routes.teacherSupportCases,
              confirmationRoute: Routes.teacherSupportConfirmation,
            ),
          ),
          GoRoute(
            path: Routes.teacherSupportConfirmation,
            builder: (context, state) => SupportCaseConfirmationScreen(
              receipt: state.extra is SupportCaseReceipt
                  ? state.extra as SupportCaseReceipt
                  : null,
              casesRoute: Routes.teacherSupportCases,
              newSubmissionRoute: Routes.teacherSupportNew,
              dashboardRoute: Routes.teacherDashboard,
            ),
          ),
          GoRoute(
            path: Routes.teacherSupportCasePath,
            builder: (context, state) => SupportCaseDetailScreen(
              caseId: state.pathParameters['caseId']!,
              casesRoute: Routes.teacherSupportCases,
              newSubmissionRoute: Routes.teacherSupportNew,
            ),
          ),
          GoRoute(
            path: Routes.teacherJobs,
            builder: (context, state) => const TeacherJobBrowseScreen(),
          ),
          GoRoute(
            path: Routes.teacherJobDetailPath,
            builder: (context, state) => TeacherJobDetailScreen(
              postingId: state.pathParameters['postingId']!,
            ),
          ),
          GoRoute(
            path: Routes.teacherApplications,
            builder: (context, state) => const TeacherApplicationsScreen(),
          ),
          GoRoute(
            path: Routes.teacherProfile,
            builder: (context, state) => const TeacherViewProfileScreen(),
          ),
          GoRoute(
            path: Routes.teacherProfileEdit,
            builder: (context, state) => const TeacherProfileEditorScreen(),
          ),
          GoRoute(
            path: Routes.teacherCredentials,
            builder: (context, state) => const TeacherCredentialsScreen(),
          ),
          GoRoute(
            path: Routes.teacherSettings,
            builder: (context, state) => const AccountSettingsScreen(),
          ),
          GoRoute(
            path: Routes.teacherChangePassword,
            builder: (context, state) => const ChangePasswordScreen(),
          ),

          GoRoute(
            path: Routes.teacherPrivacyPolicy,
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
          GoRoute(
            path: Routes.teacherTerms,
            builder: (context, state) => const TermsConditionsScreen(),
          ),
          GoRoute(
            path: Routes.teacherHelpFaq,
            builder: (context, state) => const HelpFaqScreen(),
          ),

          GoRoute(
            path: Routes.teacherNotifications,
            builder: (context, state) => const NotificationCenterScreen(
              fallbackRoute: Routes.teacherDashboard,
              preferencesRoute: Routes.teacherNotificationPreferences,
            ),
          ),
          GoRoute(
            path: Routes.teacherNotificationPreferences,
            builder: (context, state) => const NotificationPreferencesScreen(
              fallbackRoute: Routes.teacherNotifications,
            ),
          ),
          GoRoute(
            path: Routes.teacherLibrary,
            builder: (context, state) => const LibraryBrowseScreen(
              fallbackRoute: Routes.teacherDashboard,
              detailRoutePrefix: '/teacher/library',
              myUploadsRoute: Routes.teacherLibraryMyUploads,
            ),
          ),
          GoRoute(
            path: Routes.teacherLibrarySaved,
            builder: (context, state) => const SavedLibraryScreen(
              fallbackRoute: Routes.teacherLibrary,
              detailRoutePrefix: '/teacher/library',
            ),
          ),
          GoRoute(
            path: Routes.teacherLibraryMyUploads,
            builder: (context, state) => const MyLibraryUploadsScreen(
              fallbackRoute: Routes.teacherLibrary,
            ),
          ),
          GoRoute(
            path: Routes.teacherLibraryDetailPath,
            builder: (context, state) {
              final documentId = state.pathParameters['documentId'] ?? '';
              final initial = state.extra is LibraryDocumentDto
                  ? state.extra as LibraryDocumentDto
                  : null;
              return LibraryDocumentDetailScreen(
                documentId: documentId,
                initialDocument: initial,
                fallbackRoute: Routes.teacherLibrary,
              );
            },
          ),
        ],
      ),

      GoRoute(
        path: Routes.libraryBrowse,
        builder: (context, state) =>
            const Scaffold(body: SafeArea(child: LibraryBrowseScreen())),
      ),

      GoRoute(
        path: Routes.librarySaved,
        builder: (context, state) =>
            const Scaffold(body: SafeArea(child: SavedLibraryScreen())),
      ),

      GoRoute(
        path: Routes.libraryDetailPath,
        builder: (context, state) {
          final documentId = state.pathParameters['documentId'] ?? '';
          final initial = state.extra is LibraryDocumentDto
              ? state.extra as LibraryDocumentDto
              : null;
          return Scaffold(
            body: SafeArea(
              child: LibraryDocumentDetailScreen(
                documentId: documentId,
                initialDocument: initial,
              ),
            ),
          );
        },
      ),

      GoRoute(
        path: Routes.libraryMyUploads,
        builder: (context, state) =>
            const Scaffold(body: SafeArea(child: MyLibraryUploadsScreen())),
      ),

      GoRoute(
        path: Routes.libraryUpload,
        builder: (context, state) =>
            const Scaffold(body: SafeArea(child: UploadLibraryDocumentSheet())),
      ),

      ShellRoute(
        builder: (context, router, child) => _StudentShell(child: child),
        routes: [
          GoRoute(
            path: Routes.studentDashboard,
            builder: (context, state) => const StudentHomeScreen(),
          ),
          GoRoute(
            path: Routes.studentExplore,
            builder: (context, state) =>
                const PublicExploreScreen(inStudentShell: true),
          ),
          GoRoute(
            path: Routes.studentSavedMadaris,
            builder: (context, state) =>
                const FavouritesScreen(inStudentShell: true),
          ),
          GoRoute(
            path: Routes.studentInstitutionProfilePath,
            builder: (context, state) => PublicMadrasaProfileScreen(
              tenantId: state.pathParameters['tenantId']!,
              inStudentShell: true,
            ),
          ),
          GoRoute(
            path: Routes.studentSupportCases,
            builder: (context, state) => SupportCasesScreen(
              newSubmissionRoute: Routes.studentSupportNew,
              caseRoute: Routes.studentSupportCase,
            ),
          ),
          GoRoute(
            path: Routes.studentSupportNew,
            builder: (context, state) => const SupportCaseSubmissionScreen(
              casesRoute: Routes.studentSupportCases,
              confirmationRoute: Routes.studentSupportConfirmation,
            ),
          ),
          GoRoute(
            path: Routes.studentSupportConfirmation,
            builder: (context, state) => SupportCaseConfirmationScreen(
              receipt: state.extra is SupportCaseReceipt
                  ? state.extra as SupportCaseReceipt
                  : null,
              casesRoute: Routes.studentSupportCases,
              newSubmissionRoute: Routes.studentSupportNew,
              dashboardRoute: Routes.studentDashboard,
            ),
          ),
          GoRoute(
            path: Routes.studentSupportCasePath,
            builder: (context, state) => SupportCaseDetailScreen(
              caseId: state.pathParameters['caseId']!,
              casesRoute: Routes.studentSupportCases,
              newSubmissionRoute: Routes.studentSupportNew,
            ),
          ),
          GoRoute(
            path: Routes.studentPortfolio,
            builder: (context, state) => const MyPortfolioScreen(),
          ),
          GoRoute(
            path: Routes.studentRecordLink,
            builder: (context, state) => const StudentRecordLinkScreen(),
          ),
          GoRoute(
            path: Routes.studentLibrary,
            builder: (context, state) => const LibraryBrowseScreen(
              fallbackRoute: Routes.studentDashboard,
              detailRoutePrefix: '/student/library',
              myUploadsRoute: Routes.studentLibraryMyUploads,
            ),
          ),
          GoRoute(
            path: Routes.studentLibrarySaved,
            builder: (context, state) => const SavedLibraryScreen(
              fallbackRoute: Routes.studentLibrary,
              detailRoutePrefix: '/student/library',
            ),
          ),
          GoRoute(
            path: Routes.studentLibraryMyUploads,
            builder: (context, state) => const MyLibraryUploadsScreen(
              fallbackRoute: Routes.studentLibrary,
            ),
          ),
          GoRoute(
            path: Routes.studentLibraryDetailPath,
            builder: (context, state) {
              final documentId = state.pathParameters['documentId'] ?? '';
              final initial = state.extra is LibraryDocumentDto
                  ? state.extra as LibraryDocumentDto
                  : null;
              return LibraryDocumentDetailScreen(
                documentId: documentId,
                initialDocument: initial,
                fallbackRoute: Routes.studentLibrary,
              );
            },
          ),
          GoRoute(
            path: Routes.studentNotifications,
            builder: (context, state) => const NotificationCenterScreen(
              fallbackRoute: Routes.studentDashboard,
              preferencesRoute: Routes.studentNotificationPreferences,
            ),
          ),
          GoRoute(
            path: Routes.studentNotificationPreferences,
            builder: (context, state) => const NotificationPreferencesScreen(
              fallbackRoute: Routes.studentNotifications,
            ),
          ),
          GoRoute(
            path: Routes.studentEvents,
            builder: (context, state) =>
                const PublicEventFeedScreen(inStudentShell: true),
          ),
          GoRoute(
            path: Routes.studentEventDetailPath,
            builder: (context, state) => PublicEventDetailScreen(
              eventId: state.pathParameters['eventId']!,
              inStudentShell: true,
            ),
          ),
          GoRoute(
            path: Routes.studentSettings,
            builder: (context, state) => const AccountSettingsScreen(),
          ),
          GoRoute(
            path: Routes.studentChangePassword,
            builder: (context, state) => const ChangePasswordScreen(),
          ),

          GoRoute(
            path: Routes.studentPrivacyPolicy,
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
          GoRoute(
            path: Routes.studentTerms,
            builder: (context, state) => const TermsConditionsScreen(),
          ),
          GoRoute(
            path: Routes.studentHelpFaq,
            builder: (context, state) => const HelpFaqScreen(),
          ),
        ],
      ),
    ],
  );
});

class _TenantShell extends ConsumerWidget {
  const _TenantShell({required this.child});
  final Widget child;

  static const _tabs = [
    (
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'Dashboard',
      path: Routes.tenantDashboard,
    ),
    (
      icon: Icons.school_outlined,
      activeIcon: Icons.school,
      label: 'Students',
      path: Routes.tenantStudents,
    ),
    (
      icon: Icons.badge_outlined,
      activeIcon: Icons.badge,
      label: 'Staff',
      path: Routes.tenantStaff,
    ),
    (
      icon: Icons.work_outline,
      activeIcon: Icons.work,
      label: 'Jobs',
      path: Routes.tenantJobs,
    ),
    (
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Profile',
      path: Routes.tenantProfile,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _tabs.indexWhere((t) => location.startsWith(t.path));
    final hideSupportFlowNavigation =
        location.startsWith('${Routes.tenantSupportCases}/') &&
        location != Routes.tenantSupportCases;
    final writeLocked = ref.watch(isTenantWriteLockedProvider);
    final baseTheme = Theme.of(context);
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.borderStrong, width: 1.5),
    );

    return Theme(
      data: baseTheme.copyWith(
        inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
          border: fieldBorder,
          enabledBorder: fieldBorder,
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(
              color: AppColors.borderStrong.withValues(alpha: 0.7),
              width: 1.5,
            ),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.surfaceCanvas,
        drawer: const TenantDrawer(),
        body: Column(
          children: [
            const TenantChrome(),

            if (writeLocked)
              MaterialBanner(
                content: const Text(
                  'Subscription suspended — writes are locked.',
                ),
                actions: const [SizedBox.shrink()],
              ),
            Expanded(
              child: AppBelowChrome(child: TenantScreenScope(child: child)),
            ),
          ],
        ),
        bottomNavigationBar: hideSupportFlowNavigation
            ? null
            : Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x14161B1A),
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: currentIndex < 0 ? 0 : currentIndex,
                  elevation: 0,
                  backgroundColor: AppColors.background,
                  onTap: (i) => context.go(_tabs[i].path),
                  items: _tabs
                      .map(
                        (t) => BottomNavigationBarItem(
                          icon: Icon(t.icon),
                          activeIcon: Icon(t.activeIcon),
                          label: t.label,
                        ),
                      )
                      .toList(),
                ),
              ),
      ),
    );
  }
}

class _TeacherShell extends ConsumerWidget {
  const _TeacherShell({required this.child});

  final Widget child;

  static const _tabs = [
    (
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'Home',
      path: Routes.teacherDashboard,
    ),
    (
      icon: Icons.search_outlined,
      activeIcon: Icons.search,
      label: 'Explore',
      path: Routes.publicExplore,
    ),
    (
      icon: Icons.work_outline,
      activeIcon: Icons.work,
      label: 'Jobs',
      path: Routes.teacherJobs,
    ),
    (
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment,
      label: 'Applications',
      path: Routes.teacherApplications,
    ),
    (
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Profile',
      path: Routes.teacherProfile,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _tabs.indexWhere((t) => location.startsWith(t.path));
    final hideSupportFlowNavigation =
        location.startsWith('${Routes.teacherSupportCases}/') &&
        location != Routes.teacherSupportCases;
    final baseTheme = Theme.of(context);
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.borderStrong, width: 1.5),
    );

    return Theme(
      data: baseTheme.copyWith(
        inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
          border: fieldBorder,
          enabledBorder: fieldBorder,
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(
              color: AppColors.borderStrong.withValues(alpha: 0.7),
              width: 1.5,
            ),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.surfaceCanvas,
        drawer: const TeacherDrawer(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TeacherChrome(),
            Expanded(child: AppBelowChrome(child: child)),
          ],
        ),
        bottomNavigationBar: hideSupportFlowNavigation
            ? null
            : Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x14161B1A),
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: currentIndex < 0 ? 0 : currentIndex,
                  elevation: 0,
                  backgroundColor: AppColors.background,
                  type: BottomNavigationBarType.fixed,
                  onTap: (i) => context.go(_tabs[i].path),
                  items: _tabs
                      .map(
                        (t) => BottomNavigationBarItem(
                          icon: Icon(t.icon),
                          activeIcon: Icon(t.activeIcon),
                          label: t.label,
                        ),
                      )
                      .toList(),
                ),
              ),
      ),
    );
  }
}

class _StudentShell extends ConsumerWidget {
  const _StudentShell({required this.child});

  final Widget child;

  static const _tabs = [
    (
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Home',
      path: Routes.studentDashboard,
    ),
    (
      icon: Icons.search_outlined,
      activeIcon: Icons.search,
      label: 'Explore',
      path: Routes.studentExplore,
    ),
    (
      icon: Icons.person_pin_outlined,
      activeIcon: Icons.person_pin,
      label: 'Portfolio',
      path: Routes.studentPortfolio,
    ),
    (
      icon: Icons.library_books_outlined,
      activeIcon: Icons.library_books,
      label: 'Library',
      path: Routes.studentLibrary,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _tabs.indexWhere((t) => location.startsWith(t.path));
    final hideSupportFlowNavigation =
        location.startsWith('${Routes.studentSupportCases}/') &&
        location != Routes.studentSupportCases;
    final baseTheme = Theme.of(context);
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.borderStrong, width: 1.5),
    );

    return Theme(
      data: baseTheme.copyWith(
        inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
          border: fieldBorder,
          enabledBorder: fieldBorder,
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(
              color: AppColors.borderStrong.withValues(alpha: 0.7),
              width: 1.5,
            ),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.surfaceCanvas,
        drawer: const StudentDrawer(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StudentChrome(),
            Expanded(child: AppBelowChrome(child: child)),
          ],
        ),
        bottomNavigationBar: hideSupportFlowNavigation
            ? null
            : Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x14161B1A),
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: currentIndex < 0 ? 0 : currentIndex,
                  elevation: 0,
                  backgroundColor: AppColors.background,
                  type: BottomNavigationBarType.fixed,
                  onTap: (i) => context.go(_tabs[i].path),
                  items: _tabs
                      .map(
                        (t) => BottomNavigationBarItem(
                          icon: Icon(t.icon),
                          activeIcon: Icon(t.activeIcon),
                          label: t.label,
                        ),
                      )
                      .toList(),
                ),
              ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}
