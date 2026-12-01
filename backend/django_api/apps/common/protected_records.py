from __future__ import annotations


from django.db.models import ProtectedError

PROTECTED_MODELS: frozenset[str] = frozenset({
    "tenants.Tenant", "tenants.MadrasaProfile", "tenants.MadrasaProfileVersion",
    "students.TenantStudent", "students.TenantStudentEnrollment",
    "fees.FeeStructure", "fees.FeeStructureItem", "fees.FeeAssignment", "fees.FeeDueRecord",
    "fees.FeeInstallment", "fees.FeeCollection", "fees.FeeDiscount",
    "finance.FinanceCategory", "finance.FinanceDonor", "finance.FinanceIncomeRecord",
    "finance.FinanceExpenseRecord", "finance.FinanceBudget",
    "academics.AcademicResultSubmission", "academics.AcademicResultEntry", "academics.AcademicResultEntryMark",
    "academics.ResultPdfUpload",
    "attendance.AttendanceSession", "attendance.AttendanceEntry", "attendance.AttendanceCorrection",
    "examinations.Exam", "examinations.ExamTimetableEntry",
    "portfolio.DisciplineRecord", "portfolio.AchievementRecord",
    "guardian_comm.GuardianContact", "guardian_comm.GuardianCommunicationLog",
    "subscriptions.Subscription", "subscriptions.BillingSnapshot", "subscriptions.BillingInvoice",
    "subscriptions.InvoiceLineItem", "subscriptions.PaymentAttempt", "subscriptions.PaymentTransaction",
    "subscriptions.GatewayWebhookEvent",
})

PROTECTED_TARGETS: frozenset[str] = frozenset({"tenants.Tenant", "students.TenantStudent"})

CASCADE_PARTS: dict[tuple[str, str], str] = {
    ("academics.AcademicResultEntry", "submission"): "a student's line of one result sheet; the sheet's own "
    "delete is the allow-listed draft replace (academics/services.py)",
    ("academics.AcademicResultEntryMark", "result_entry"): "one subject mark of a result line",
}

NEVER_HARD_DELETED: frozenset[str] = frozenset({
    "fees.FeeDueRecord", "fees.FeeCollection", "fees.FeeDiscount",
    "finance.FinanceIncomeRecord", "finance.FinanceExpenseRecord",
    "subscriptions.BillingSnapshot", "subscriptions.BillingInvoice", "subscriptions.InvoiceLineItem",
    "subscriptions.PaymentAttempt", "subscriptions.PaymentTransaction",
})


class HardDeleteRefused(ProtectedError):
    """Hard delete refused."""


def connect_guards() -> None:
    return None
