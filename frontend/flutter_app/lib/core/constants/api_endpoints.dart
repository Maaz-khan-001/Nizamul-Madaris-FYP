class ApiEndpoints {
  ApiEndpoints._();

  static const mobileBase = '/api/v1';

  static const adminBase = '/api/v1/admin';
  static const accountBase = '/api/v1/account';
  static const tenantBase = '/api/v1/tenant';
  static const platformBase = '/api/v1/platform';

  static const registerStudent = '$mobileBase/auth/register/student/';
  static const registerInstitution = '$mobileBase/auth/register/institution/';
  static const registerTeacher = '$mobileBase/auth/register/teacher/';
  static const registerInstitutionDraft =
      '$mobileBase/auth/register/institution/draft/';
  static const registerInstitutionResubmit =
      '$mobileBase/auth/register/institution/resubmit/';
  static const registerTeacherResubmit =
      '$mobileBase/auth/register/teacher/resubmit/';
  static const resendVerification =
      '$mobileBase/auth/register/resend-verification/';
  static const verificationStatus =
      '$mobileBase/auth/register/verification-status/';

  static const verifyEmail = '$mobileBase/auth/verify-email/';

  static const login = '$mobileBase/auth/login/';
  static const logout = '$mobileBase/auth/logout/';
  static const tokenRefresh = '$mobileBase/auth/token/refresh/';
  static const reauth = '$mobileBase/auth/reauth/';
  static const authMe = '$mobileBase/auth/me/';

  static const sessions = '$mobileBase/auth/sessions/';
  static const sessionsRevokeOthers =
      '$mobileBase/auth/sessions/revoke-others/';
  static String sessionDetail(String id) => '$mobileBase/auth/sessions/$id/';

  static const changePassword = '$mobileBase/auth/change-password/';
  static const passwordResetRequest =
      '$mobileBase/auth/password-reset/request/';
  static const passwordResetConfirm =
      '$mobileBase/auth/password-reset/confirm/';

  static const platformAbout = '$platformBase/about/';
  static const platformPrivacyPolicy = '$platformBase/privacy-policy/';
  static const platformTermsAndConditions =
      '$platformBase/terms-and-conditions/';
  static const platformFaqs = '$platformBase/faqs/';

  static const googleAuth = '$mobileBase/auth/google/';

  static const linkStudentIdentity = '$accountBase/link-student-identity/';

  static const tenantSubscription = '$tenantBase/subscription/';
  static const tenantSubscriptionPay = '$tenantBase/subscription/pay/';
  static const tenantBillingInvoices = '$tenantBase/billing/invoices/';
  static String tenantBillingReceipt(String invoiceId) =>
      '$tenantBase/billing/invoices/$invoiceId/receipt/';
  static const paymentMethods = '$mobileBase/subscriptions/payment-methods/';
  static const paymentConfirmAttempt =
      '$mobileBase/subscriptions/confirm-attempt/';
  static String paymentAttemptStatus(String attemptId) =>
      '$mobileBase/subscriptions/payment-attempts/$attemptId/status/';

  static const notifications = '$mobileBase/notifications/';
  static const notificationsReadAll = '$mobileBase/notifications/read-all/';
  static String notificationRead(String id) =>
      '$mobileBase/notifications/$id/read/';
  static const notificationPreferences = '/api/v1/notifications/preferences/';

  static const tenantEvents = '$tenantBase/events/';
  static String tenantEventDetail(String id) => '$tenantBase/events/$id/';
  static String tenantEventInteractions(String id) =>
      '$tenantBase/events/$id/interactions/';
  static const adminAnnouncements = '$adminBase/announcements/';
  static String adminAnnouncementDetail(String id) =>
      '$adminBase/announcements/$id/';

  static const supportCases = '$mobileBase/support-cases/';
  static String supportCaseDetail(String id) =>
      '$mobileBase/support-cases/$id/';
  static String supportCaseMessages(String id) =>
      '$mobileBase/support-cases/$id/messages/';
  static const adminSupportCases = '$adminBase/support-cases/';
  static String adminSupportCaseDetail(String id) =>
      '$adminBase/support-cases/$id/';
  static String adminSupportCaseAssign(String id) =>
      '$adminBase/support-cases/$id/assign/';
  static String adminSupportCaseMessages(String id) =>
      '$adminBase/support-cases/$id/messages/';
  static String adminSupportCaseStatus(String id) =>
      '$adminBase/support-cases/$id/status/';

  static const platformFeatureFlags = '$platformBase/feature-flags/';

  static const tenantProfile = '$tenantBase/profile/';
  static const tenantAnalytics = '$tenantBase/analytics/';
  static const tenantSyllabus = '$tenantBase/syllabus/';
  static const tenantMembers = '$tenantBase/members/';
  static String tenantMemberRole(String membershipId) =>
      '$tenantBase/members/$membershipId/role/';
  static const tenantRoleMatrix = '$tenantBase/members/role-matrix/';
  static String tenantTransferOwnership(String membershipId) =>
      '$tenantBase/members/$membershipId/transfer-ownership/';
  static const myEffectivePermissions =
      '$tenantBase/members/me/effective-permissions/';

  static String tenantMemberEffectivePermissions(String membershipId) =>
      '$tenantBase/members/$membershipId/effective-permissions/';
  static const tenantPermissionOverrides = '$tenantBase/permissions/';
  static String tenantPermissionOverride(String id) =>
      '$tenantBase/permissions/$id/';

  static const adminRegistrations = '$adminBase/registrations/';
  static const adminBulkReject = '$adminBase/registrations/bulk-reject/';
  static String adminRegistrationDetail(String id) =>
      '$adminBase/registrations/$id/';
  static String adminRegistrationDecision(String id) =>
      '$adminBase/registrations/$id/decision/';
  static String adminRegistrationResubmission(String id) =>
      '$adminBase/registrations/$id/resubmission/';

  static const adminTeacherCredentials = '$adminBase/teacher-credentials/';
  static String adminTeacherCredentialDecision(String id) =>
      '$adminBase/teacher-credentials/$id/decision/';
  static const adminContentReports = '$adminBase/content-reports/';
  static String adminContentReportDecision(String id) =>
      '$adminBase/content-reports/$id/decision/';
  static const adminPlatformAnalytics = '$adminBase/analytics/platform/';

  static const adminUsers = '$adminBase/users/';
  static String adminUserStatus(String userId) =>
      '$adminBase/users/$userId/status/';
  static String adminReferenceCreate(String refType) =>
      '$adminBase/reference/$refType/';
  static String adminReferenceUpdate(String refType, String rowId) =>
      '$adminBase/reference/$refType/$rowId/';

  static const adminSubscriptions = '$adminBase/subscriptions/';
  static String adminSubscriptionOverride(String id) =>
      '$adminBase/subscriptions/$id/override/';
  static String adminSubscriptionAction(String id) =>
      adminSubscriptionOverride(id);
  static String adminBillingSnapshot(String snapshotId) =>
      '$adminBase/billing-snapshots/$snapshotId/';
  static String adminBillingAdjustment(String tenantId) =>
      '$adminBase/billing-snapshots/$tenantId/adjust/';
  static const adminAuditLogs = '$adminBase/audit-log/';

  static const fileUpload = '$mobileBase/files/upload/';
  static String fileDetail(String id) => '$mobileBase/files/$id/';

  static String referenceList(String type) => '$mobileBase/reference/$type/';

  static String publicInstitutionProfile(String tenantId) =>
      '$mobileBase/public/institutions/$tenantId/';

  static const students = '$mobileBase/students/';
  static String studentDetail(String id) => '$mobileBase/students/$id/';
  static String studentEnrollments(String studentId) =>
      '$mobileBase/students/$studentId/enrollments/';
  static String studentEnrollmentDetail(
    String studentId,
    String enrollmentId,
  ) => '$mobileBase/students/$studentId/enrollments/$enrollmentId/';

  static String studentWithdraw(String id) =>
      '$mobileBase/students/$id/withdraw/';
  static String studentGraduate(String id) =>
      '$mobileBase/students/$id/graduate/';
  static String studentReadmit(String id) =>
      '$mobileBase/students/$id/readmit/';
  static String studentLifecycle(String id) =>
      '$mobileBase/students/$id/lifecycle/';

  static const studentAccountSearch = '$mobileBase/students/account-search/';
  static String studentLinkRequests(String studentId) =>
      '$mobileBase/students/$studentId/link-requests/';
  static String studentLinkRequestCancel(String requestId) =>
      '$mobileBase/students/link-requests/$requestId/cancel/';
  static const studentMyLinkRequests = '$mobileBase/students/my-link-requests/';
  static String studentMyLinkRequestDecision(String id, String action) =>
      '$mobileBase/students/my-link-requests/$id/$action/';

  static const tenantSchoolClasses = '$tenantBase/school-classes/';
  static String tenantSchoolClassDetail(String classId) =>
      '$tenantBase/school-classes/$classId/';
  static String tenantSchoolClassSections(String classId) =>
      '$tenantBase/school-classes/$classId/sections/';
  static String tenantSchoolClassSectionDetail(
    String classId,
    String sectionId,
  ) => '$tenantBase/school-classes/$classId/sections/$sectionId/';

  static const tenantStaff = '$tenantBase/staff/';
  static String tenantStaffDetail(String id) => '$tenantBase/staff/$id/';

  static String tenantStaffAssignments(String id) =>
      '$tenantBase/staff/$id/assignments/';
  static String tenantStaffAssignmentDetail(String id, String assignmentId) =>
      '$tenantBase/staff/$id/assignments/$assignmentId/';
  static String tenantStaffEnd(String id) => '$tenantBase/staff/$id/end/';
  static String tenantStaffUnlink(String id) => '$tenantBase/staff/$id/unlink/';
  static const tenantStaffTeacherSearch = '$tenantBase/staff/teacher-search/';
  static const tenantStaffLinkRequests = '$tenantBase/staff/link-requests/';

  static const tenantJobPostings = '$tenantBase/job-postings/';
  static String tenantJobPostingDetail(String id) =>
      '$tenantBase/job-postings/$id/';
  static const tenantApplications = '$tenantBase/applications/';
  static String tenantJobPostingApplications(String postingId) =>
      '$tenantBase/job-postings/$postingId/applications/';
  static String tenantJobPostingApplicationDetail(
    String postingId,
    String applicationId,
  ) => '$tenantBase/job-postings/$postingId/applications/$applicationId/';
  static String tenantJobPostingApplicationNotes(
    String postingId,
    String applicationId,
  ) => '$tenantBase/job-postings/$postingId/applications/$applicationId/notes/';
  static String tenantJobPostingApplicationNoteSend(
    String postingId,
    String applicationId,
    String noteId,
  ) =>
      '$tenantBase/job-postings/$postingId/applications/$applicationId/notes/$noteId/send/';
  static String tenantJobPostingApplicationCredential(
    String postingId,
    String applicationId,
    String credentialId,
  ) =>
      '$tenantBase/job-postings/$postingId/applications/$applicationId/credentials/$credentialId/';

  static const teacherBase = '$mobileBase/teacher';
  static const teacherProfile = '$teacherBase/profile/';
  static const teacherCredentials = '$teacherBase/profile/credentials/';
  static const teacherJobPostings = '$teacherBase/job-postings/';
  static String teacherJobPostingDetail(String postingId) =>
      '$teacherBase/job-postings/$postingId/';
  static String teacherJobApply(String postingId) =>
      '$teacherBase/job-postings/$postingId/apply/';
  static const teacherApplications = '$teacherBase/applications/';
  static const teacherLinkRequests = '$teacherBase/link-requests/';
  static String teacherLinkRequestDecision(String id, String action) =>
      '$teacherBase/link-requests/$id/$action/';
  static String teacherApplicationWithdraw(String applicationId) =>
      '$teacherBase/applications/$applicationId/';
  static String teacherApplicationAction(String applicationId, String action) =>
      '$teacherBase/applications/$applicationId/$action/';

  static const publicInstitutions = '$mobileBase/public/institutions/';
  static String publicInstitutionDetail(String tenantId) =>
      '$mobileBase/public/institutions/$tenantId/';
  static const favourites = '$mobileBase/favourites/';
  static String favouriteDetail(String tenantId) =>
      '$mobileBase/favourites/$tenantId/';

  static const academicBase = '$mobileBase/academic';
  static const academicGradeBandDefaults =
      '$academicBase/grade-bands/defaults/';
  static const academicGradeBands = '$academicBase/grade-bands/';
  static String academicGradeBandDetail(String id) =>
      '$academicBase/grade-bands/$id/';
  static const academicDarsENizamiRoster =
      '$academicBase/dars-e-nizami/roster/';
  static const academicDarsENizamiResults =
      '$academicBase/dars-e-nizami/results/';
  static String academicDarsENizamiResultDetail(String id) =>
      '$academicBase/dars-e-nizami/results/$id/';
  static const academicSchoolTrackRoster = '$academicBase/school-track/roster/';
  static const academicSchoolTrackResults =
      '$academicBase/school-track/results/';
  static String academicSchoolTrackResultDetail(String id) =>
      '$academicBase/school-track/results/$id/';
  static const academicResults = '$academicBase/results/';
  static String academicResultCardData(String id) =>
      '$academicBase/results/$id/card-data/';
  static const academicResultFiles = '$academicBase/result-files/';

  static const attendanceBase = '$mobileBase/attendance';
  static const attendanceRoster = '$attendanceBase/roster/';
  static const attendanceSessionCreate = '$attendanceBase/sessions/create/';
  static const attendanceSessions = '$attendanceBase/sessions/';
  static String attendanceSessionDetail(String id) =>
      '$attendanceBase/sessions/$id/';
  static String attendanceSessionEntries(String id) =>
      '$attendanceBase/sessions/$id/entries/';
  static const attendanceAnalytics = '$attendanceBase/analytics/';
  static const attendanceLowAttendance = '$attendanceBase/low-attendance/';
  static const attendanceSettingsThreshold =
      '$attendanceBase/settings/threshold/';

  static const examinations = '$mobileBase/exams/';
  static String examinationDetail(String id) => '$mobileBase/exams/$id/';
  static String examinationPublish(String id) =>
      '$mobileBase/exams/$id/publish/';
  static String examinationComplete(String id) =>
      '$mobileBase/exams/$id/complete/';
  static String examinationCancel(String id) => '$mobileBase/exams/$id/cancel/';
  static String examinationTimetable(String id) =>
      '$mobileBase/exams/$id/timetable/';
  static String examinationTimetablePublish(String id) =>
      '$mobileBase/exams/$id/timetable/publish/';
  static String examinationTimetableNotify(String id) =>
      '$mobileBase/exams/$id/timetable/notify/';
  static const examinationsMine = '$mobileBase/exams/mine/';
  static String examinationTimetableEntry(String examId, String entryId) =>
      '$mobileBase/exams/$examId/timetable/$entryId/';

  static const portfolioBase = '$mobileBase/portfolio';
  static String studentPortfolioHome(String studentId) =>
      '$portfolioBase/students/$studentId/';
  static const myPortfolio = '$portfolioBase/my/';
  static String studentAcademicHistory(String studentId) =>
      '$portfolioBase/students/$studentId/academic-history/';
  static String studentDisciplineAchievements(String studentId) =>
      '$portfolioBase/students/$studentId/discipline-achievements/';
  static String studentDisciplineCreate(String studentId) =>
      '$portfolioBase/students/$studentId/discipline/';
  static String disciplineDetail(String entryId) =>
      '$portfolioBase/discipline/$entryId/';
  static String studentAchievementCreate(String studentId) =>
      '$portfolioBase/students/$studentId/achievements/';
  static String achievementDetail(String entryId) =>
      '$portfolioBase/achievements/$entryId/';

  static const financeBase = '$mobileBase/finance';
  static const financeDashboard = '$financeBase/dashboard/';
  static const financeCategories = '$financeBase/categories/';
  static const financeIncome = '$financeBase/income/';
  static const financeIncomeSummary = '$financeBase/income/summary/';
  static const financePeriods = '$financeBase/periods/';
  static const financePeriodClose = '$financeBase/periods/close/';
  static String financeIncomeDetail(String id) => '$financeBase/income/$id/';
  static String financeIncomeVoid(String id) => '$financeBase/income/$id/void/';
  static const financeExpenses = '$financeBase/expenses/';
  static String financeExpenseDetail(String id) => '$financeBase/expenses/$id/';
  static String financeExpenseVoid(String id) =>
      '$financeBase/expenses/$id/void/';
  static const financeDonors = '$financeBase/donors/';
  static String financeDonorDetail(String id) => '$financeBase/donors/$id/';
  static const financeBudgets = '$financeBase/budgets/';
  static String financeBudgetDetail(String id) => '$financeBase/budgets/$id/';

  static const feesBase = '$mobileBase/fees';
  static const feeStructures = '$feesBase/structures/';
  static String feeStructureDetail(String id) => '$feesBase/structures/$id/';
  static const feeAssignments = '$feesBase/assignments/';
  static const feeAssignmentsBulk = '$feesBase/assignments/bulk/';
  static const feeDueRecords = '$feesBase/due-records/';
  static String feeDueRecordDetail(String id) => '$feesBase/due-records/$id/';
  static String feeDueRecordInstallments(String id) =>
      '$feesBase/due-records/$id/installments/';
  static const feeCollections = '$feesBase/collections/';
  static String feeCollectionReceipt(String id) =>
      '$feesBase/collections/$id/receipt/';
  static String feeCollectionVoid(String id) =>
      '$feesBase/collections/$id/void/';
  static const feeDiscounts = '$feesBase/discounts/';
  static const feeAnalytics = '$feesBase/analytics/';
  static const feeProcessOverdue = '$feesBase/process-overdue/';

  static String guardianContacts(String studentId) =>
      '$mobileBase/students/$studentId/guardian-contacts/';

  static String guardianContactDetail(String studentId, String contactId) =>
      '$mobileBase/students/$studentId/guardian-contacts/$contactId/';

  static String guardianMessagePreview(String studentId, String contactId) =>
      '$mobileBase/students/$studentId/guardian-contacts/$contactId/message-preview/';

  static String guardianSendSms(String studentId, String contactId) =>
      '$mobileBase/students/$studentId/guardian-contacts/$contactId/send-sms/';

  static const commSettings =
      '$mobileBase/tenant/settings/guardian-communication/';

  static const commLog = '$mobileBase/guardian-communication-log/';

  static String commLogRetry(String logId) =>
      '$mobileBase/guardian-communication-log/$logId/resend/';

  static const health = '/health/';
}
