from django.db import models


class AccountType(models.TextChoices):
    STUDENT_PUBLIC = "student_public", "Student / Public"
    INSTITUTION_REP = "institution_rep", "Institution Representative"
    TEACHER = "teacher", "Teacher"
    ADMIN = "admin", "Platform Admin"


class UserStatus(models.TextChoices):
    PENDING_VERIFICATION = "pending_verification", "Pending Email Verification"
    PENDING_APPROVAL = "pending_approval", "Pending Approval"
    ACTIVE = "active", "Active"
    SUSPENDED = "suspended", "Suspended"
    FROZEN = "frozen", "Frozen"
    DELETED = "deleted", "Deleted"


class InstitutionType(models.TextChoices):
    MADRASA_ONLY = "madrasa_only", "Madrasa Only"
    HYBRID = "hybrid", "Hybrid (Madrasa + School)"


class TenantStatus(models.TextChoices):
    ACTIVE = "active", "Active"
    SUSPENDED = "suspended", "Suspended"
    INACTIVE = "inactive", "Inactive"
    CLOSED = "closed", "Closed"


class MadrasaProfileVisibility(models.TextChoices):
    LISTED = "listed", "Listed"
    UNLISTED = "unlisted", "Unlisted"
    UNDER_REVIEW = "under_review", "Under Review"
    SUSPENDED = "suspended", "Suspended"


class MadrasaProfileVersionStatus(models.TextChoices):
    DRAFT = "draft", "Draft"
    SUBMITTED = "submitted", "Submitted"
    APPROVED = "approved", "Approved"
    REJECTED = "rejected", "Rejected"
    SUPERSEDED = "superseded", "Superseded"


class TenantMembershipStatus(models.TextChoices):
    INVITED = "invited", "Invited"
    ACTIVE = "active", "Active"
    REVOKED = "revoked", "Revoked"


class PermissionEffect(models.TextChoices):
    ALLOW = "allow", "Allow"
    DENY = "deny", "Deny"


class PermissionSubjectType(models.TextChoices):
    ROLE = "role", "Role"
    USER = "user", "User"


class PlatformRole(models.TextChoices):
    SUPER_ADMIN = "super_admin", "Super Admin"
class TenantRole(models.TextChoices):
    OWNER_ADMIN = "owner_admin", "Owner Admin"
    ACADEMIC_MANAGER = "academic_manager", "Academic Manager"
    FINANCE_MANAGER = "finance_manager", "Finance Manager"
    STAFF_MANAGER = "staff_manager", "Staff Manager"
    ATTENDANCE_MARKER = "attendance_marker", "Attendance Marker"
    TEACHER = "teacher", "Teacher"
    VIEWER = "viewer", "Viewer"


class PermissionScope(models.TextChoices):
    ALL = "ALL", "All (Tenant-Wide)"
    DARJA = "DARJA", "Darja (Specific Level)"
    CLASS = "CLASS", "Class (School Track)"
    SUBJECT = "SUBJECT", "Subject"


class SubscriptionStatus(models.TextChoices):
    TRIAL = "trial", "Trial"
    ACTIVE = "active", "Active"
    GRACE_PERIOD = "grace_period", "Grace Period"
    SUSPENDED = "suspended", "Suspended"
    INACTIVE = "inactive", "Inactive"
    CANCELLED = "cancelled", "Cancelled"


class ProgrammeTypeFamily(models.TextChoices):
    STANDARD = "standard", "Standard"
    TAKHASSUS = "takhassus", "Takhassus"
    SHORT_COURSE = "short_course", "Short Course"
    ONLINE_COURSE = "online_course", "Online Course"


class EnrollmentStatus(models.TextChoices):
    ACTIVE = "active", "Active"
    COMPLETED = "completed", "Completed"
    WITHDRAWN = "withdrawn", "Withdrawn"
    TRANSFERRED = "transferred", "Transferred"
    SUSPENDED = "suspended", "Suspended"


class ApplicationStatus(models.TextChoices):
    DRAFT = "draft", "Draft"
    SUBMITTED = "submitted", "Submitted"
    UNDER_REVIEW = "under_review", "Under Review"
    SHORTLISTED = "shortlisted", "Shortlisted"
    INTERVIEW = "interview", "Interview"
    OFFERED = "offered", "Offered"
    ACCEPTED = "accepted", "Accepted"
    REJECTED = "rejected", "Rejected"
    WITHDRAWN = "withdrawn", "Withdrawn"


class ExamStatus(models.TextChoices):
    DRAFT = "draft", "Draft"
    SCHEDULED = "scheduled", "Scheduled"
    ACTIVE = "active", "Active"
    COMPLETED = "completed", "Completed"
    CANCELLED = "cancelled", "Cancelled"


class CredentialStatus(models.TextChoices):
    PENDING = "pending", "Pending Verification"
    VERIFIED = "verified", "Verified"
    REJECTED = "rejected", "Rejected"
    EXPIRED = "expired", "Expired"
    REVOKED = "revoked", "Revoked"
    SUPERSEDED = "superseded", "Superseded"


class RegistrationReviewState(models.TextChoices):
    SUBMITTED = "submitted", "Submitted"
    ASSIGNED = "assigned", "Assigned to Verifier"
    DOCUMENTS_REQUESTED = "documents_requested", "Additional Documents Requested"
    DOCUMENTS_RECEIVED = "documents_received", "Documents Received"
    UNDER_REVIEW = "under_review", "Under Review"
    APPROVED = "approved", "Approved"
    REJECTED = "rejected", "Rejected"
    APPEALED = "appealed", "Appealed"


class EventType(models.TextChoices):
    ANNOUNCEMENT = "announcement", "Announcement"
    EVENT = "event", "Event"
    NOTICE = "notice", "Notice"
    EXAM_SCHEDULE = "exam_schedule", "Exam Schedule"
    HOLIDAY = "holiday", "Holiday"


class VisibilityStatus(models.TextChoices):
    DRAFT = "draft", "Draft"
    SCHEDULED = "scheduled", "Scheduled"
    PUBLISHED = "published", "Published"
    ARCHIVED = "archived", "Archived"


class PaymentMethod(models.TextChoices):
    CASH = "cash", "Cash"
    BANK_TRANSFER = "bank_transfer", "Bank Transfer"
    CARD = "card", "Card"
    CHEQUE = "cheque", "Cheque"
    SAFEPAY = "safepay", "Safepay"


class FinanceCategoryKind(models.TextChoices):
    INCOME = "income", "Income"
    EXPENSE = "expense", "Expense"


class FinancePaymentMethod(models.TextChoices):
    CASH = "cash", "Cash"
    BANK_TRANSFER = "bank_transfer", "Bank Transfer"
    CHEQUE = "cheque", "Cheque"
    OTHER = "other", "Other"
    UNKNOWN = "unknown", "Unknown"


class FinanceDonationType(models.TextChoices):
    ZAKAT = "zakat", "Zakat"
    SADAQAH = "sadaqah", "Sadaqah"
    BUILDING_FUND = "building_fund", "Building Fund"
    GENERAL = "general", "General"
    OTHER = "other", "Other"


class FinanceEntryType(models.TextChoices):
    NORMAL = "normal", "Normal"
    OFFSETTING = "offsetting", "Offsetting"


class FinanceRecordStatus(models.TextChoices):
    POSTED = "posted", "Posted"
    VOIDED = "voided", "Voided"


class FinanceBudgetPeriod(models.TextChoices):
    MONTHLY = "monthly", "Monthly"
    YEARLY = "yearly", "Yearly"


class FeeStructureStatus(models.TextChoices):
    ACTIVE = "active", "Active"
    ARCHIVED = "archived", "Archived"


class FeeType(models.TextChoices):
    ADMISSION = "admission", "Admission"
    MONTHLY_TUITION = "monthly_tuition", "Monthly Tuition"
    HOSTEL = "hostel", "Hostel"
    EXAMINATION = "examination", "Examination"
    TRANSPORT = "transport", "Transport"
    CUSTOM = "custom", "Custom"


class FeeFrequency(models.TextChoices):
    ONE_TIME = "one_time", "One Time"
    MONTHLY = "monthly", "Monthly"
    PER_TERM = "per_term", "Per Term"
    ANNUAL = "annual", "Annual"


class FeeLateFeeType(models.TextChoices):
    NONE = "none", "None"
    FLAT = "flat", "Flat Amount"
    PERCENTAGE = "percentage", "Percentage"


class FeeAssignmentStatus(models.TextChoices):
    ACTIVE = "active", "Active"
    CANCELLED = "cancelled", "Cancelled"


class FeeDueStatus(models.TextChoices):
    ASSIGNED = "assigned", "Assigned"
    DUE = "due", "Due"
    OVERDUE = "overdue", "Overdue"
    PAID = "paid", "Paid"
    PARTIALLY_PAID = "partially_paid", "Partially Paid"
    WAIVED = "waived", "Waived"


class FeeInstallmentStatus(models.TextChoices):
    PENDING = "pending", "Pending"
    PAID = "paid", "Paid"
    PARTIALLY_PAID = "partially_paid", "Partially Paid"


class FeePaymentMethod(models.TextChoices):
    CASH = "cash", "Cash"
    BANK_TRANSFER = "bank_transfer", "Bank Transfer"
    CHEQUE = "cheque", "Cheque"
    OTHER = "other", "Other"


class FeeEntryType(models.TextChoices):
    NORMAL = "normal", "Normal"
    OFFSETTING = "offsetting", "Offsetting"


class FeeCollectionStatus(models.TextChoices):
    POSTED = "posted", "Posted"
    VOIDED = "voided", "Voided"


class FeeDiscountType(models.TextChoices):
    PERCENTAGE = "percentage", "Percentage"
    FLAT_AMOUNT = "flat_amount", "Flat Amount"
    FULL_WAIVER = "full_waiver", "Full Waiver"


class GuardianOptOut(models.TextChoices):
    OPTED_IN = "opted_in", "Opted In"
    OPTED_OUT_ALL = "opted_out_all", "Opted Out (All)"
    OPTED_OUT_MARKETING = "opted_out_marketing", "Opted Out (Marketing Only)"


class GuardianRelationship(models.TextChoices):
    FATHER = "father", "Father"
    MOTHER = "mother", "Mother"
    GUARDIAN = "guardian", "Guardian"
    OTHER = "other", "Other"


class GuardianConsentStatus(models.TextChoices):
    OPTED_IN = "opted_in", "Opted In"
    OPTED_OUT = "opted_out", "Opted Out"


class GuardianMessageType(models.TextChoices):
    MONTHLY_SUMMARY = "monthly_summary", "Monthly Summary"
    ABSENCE_ALERT = "absence_alert", "Absence Alert"
    FEE_REMINDER = "fee_reminder", "Fee Reminder"
    FEE_OVERDUE = "fee_overdue", "Fee Overdue"
    RESULT_NOTIFICATION = "result_notification", "Result Notification"
    DISCIPLINE_ALERT = "discipline_alert", "Discipline Alert"
    SUSPENSION_ALERT = "suspension_alert", "Suspension Alert"
    GENERAL = "general", "General"


class GuardianChannel(models.TextChoices):
    SMS = "sms", "SMS"
    EMAIL = "email", "Email"


class GuardianCommStatus(models.TextChoices):
    QUEUED = "queued", "Queued"
    SENT = "sent", "Sent"
    FAILED = "failed", "Failed"


class CaseStatus(models.TextChoices):
    OPEN = "open", "Open"
    IN_PROGRESS = "in_progress", "In Progress"
    AWAITING_RESPONSE = "awaiting_response", "Awaiting Response"
    RESOLVED = "resolved", "Resolved"
    CLOSED = "closed", "Closed"
    ESCALATED = "escalated", "Escalated"


class AuditEventType(models.TextChoices):
    ACCOUNT_REGISTERED = "account.registered", "Account Registered"
    ACCOUNT_EMAIL_VERIFIED = "account.email_verified", "Email Verified"
    ACCOUNT_APPROVED = "account.approved", "Account Approved"
    ACCOUNT_REJECTED = "account.rejected", "Account Rejected"
    ACCOUNT_SUSPENDED = "account.suspended", "Account Suspended"
    ACCOUNT_FROZEN = "account.frozen", "Account Frozen"
    ACCOUNT_REACTIVATED = "account.reactivated", "Account Reactivated"
    ACCOUNT_DELETED = "account.deleted", "Account Deleted"

    AUTH_LOGIN = "auth.login", "Login"
    AUTH_LOGIN_FAILED = "auth.login_failed", "Login Failed"
    AUTH_LOGOUT = "auth.logout", "Logout"
    AUTH_PASSWORD_RESET = "auth.password_reset", "Password Reset"
    AUTH_SESSION_REVOKED = "auth.session_revoked", "Session Revoked"
    AUTH_ACCOUNT_LOCKED = "auth.account_locked", "Account Locked"

    ROLE_PLATFORM_ASSIGNED = "role.platform_assigned", "Platform Role Assigned"
    ROLE_PLATFORM_REVOKED = "role.platform_revoked", "Platform Role Revoked"
    ROLE_TENANT_ASSIGNED = "role.tenant_assigned", "Tenant Role Assigned"
    ROLE_TENANT_REVOKED = "role.tenant_revoked", "Tenant Role Revoked"

    PERMISSION_SCOPE_ASSIGNED = "permission.scope_assigned", "Permission Scope Assigned"
    PERMISSION_SCOPE_REVOKED = "permission.scope_revoked", "Permission Scope Revoked"

    TENANT_CREATED = "tenant.created", "Tenant Created"
    TENANT_PROFILE_UPDATED = "tenant.profile_updated", "Tenant Profile Updated"
    TENANT_PROFILE_APPROVED = "tenant.profile_approved", "Tenant Profile Approved"
    TENANT_PROFILE_REJECTED = "tenant.profile_rejected", "Tenant Profile Rejected"
    TENANT_STATUS_CHANGED = "tenant.status_changed", "Tenant Status Changed"

    FINANCE_INCOME_RECORD_CREATED = "finance.income_record_created", "Income Record Created"
    FINANCE_INCOME_RECORD_VOIDED = "finance.income_record_voided", "Income Record Voided"
    FINANCE_EXPENSE_RECORD_CREATED = "finance.expense_record_created", "Expense Record Created"
    FINANCE_EXPENSE_RECORD_VOIDED = "finance.expense_record_voided", "Expense Record Voided"
    FINANCE_DONOR_ACCESSED = "finance.donor_accessed", "Donor Record Accessed"
    FINANCE_BUDGET_THRESHOLD_EXCEEDED = "finance.budget_threshold_exceeded", "Budget Threshold Exceeded"

    STUDENT_CNIC_REVEALED = "student.cnic_revealed", "Student CNIC Revealed"
    STUDENT_BFORM_REVEALED = "student.bform_revealed", "Student B-Form Revealed"
    STUDENT_IDENTITY_ACCOUNT_LINKED = "student_identity.account_linked", "Student Identity Account Linked"

    SUBSCRIPTION_OVERRIDE = "subscription.override", "Subscription Manual Override"
    SUBSCRIPTION_SUSPENDED = "subscription.suspended", "Subscription Suspended"
    SUBSCRIPTION_CANCELLED = "subscription.cancelled", "Subscription Cancelled"

    ACADEMIC_RESULT_CARD_ACCESSED = "academic.result_card_accessed", "Result Card Accessed"

    ATTENDANCE_CORRECTION = "attendance.correction", "Attendance Corrected"

    FEE_DISCOUNT_APPLIED = "fee.discount_applied", "Fee Discount Applied"
    FEE_WAIVER_APPLIED = "fee.waiver_applied", "Fee Waiver Applied"
    FEE_COLLECTION_RECORD_VOIDED = "fee.collection_record_voided", "Fee Collection Record Voided"

    FILE_REGISTRATION_DOC_ACCESSED = "file.registration_doc_accessed", "Registration Doc Accessed"
    FILE_CREDENTIAL_DOC_ACCESSED = "file.credential_doc_accessed", "Credential Doc Accessed"
    TEACHER_CREDENTIAL_VIEWED = "teacher.credential_viewed", "Teacher Credential Viewed"

    JOB_APPLICATION_NOTE_ADDED = "job.application_note_added", "Application Note Added"
    JOB_APPLICATION_NOTE_SENT = "job.application_note_sent", "Application Note Sent"

    GUARDIAN_OPT_OUT_CHANGED = "guardian.optout_changed", "Guardian Opt-Out Changed"
    GUARDIAN_CONTACT_ACCESSED = "guardian.contact_accessed", "Guardian Contact Accessed"

    ADMIN_CONTENT_MODERATED = "admin.content_moderated", "Content Moderated"
    ADMIN_ANNOUNCEMENT_COMPOSED = "admin.announcement_composed", "Platform Announcement Composed"
    ADMIN_ANNOUNCEMENT_CANCELLED = "admin.announcement_cancelled", "Platform Announcement Cancelled"
    ADMIN_CROSS_TENANT_LOOKUP = "admin.cross_tenant_lookup", "Cross-Tenant Student Lookup"


GRACE_PERIOD_DAYS: int = 7
INACTIVE_AFTER_DAYS: int = 30
ATTENDANCE_LOW_THRESHOLD_DEFAULT: int = 75
ABSENCE_ALERT_CONSECUTIVE_DAYS: int = 3
BASE_DAILY_RATE_PKR: int = 1
BILLING_CYCLE_DAYS: int = 30
