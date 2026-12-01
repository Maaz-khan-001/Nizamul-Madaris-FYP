from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class AuditEvent:

    name: str
    mandatory: bool = False
    sensitive: bool = False
    needs_target_tenant: bool = False
    reason_required: bool = False


class UnknownAuditEvent(ValueError):
    """Unknown audit event."""


_MANDATORY = {}

_SENSITIVE = {}

_NEEDS_TARGET_TENANT = set()

_REASON_REQUIRED = {}

_STRING_TYPES = {

"academic.grade_band_set_created", "academic.grade_band_defaults_loaded",

    "academic.school_results_draft_saved", "academic.school_results_submitted",
    "academic.dars_e_nizami_results_draft_saved", "academic.dars_e_nizami_results_submitted",

    "syllabus.document_created", "syllabus.document_updated", "syllabus.document_deleted",
    "result_file.deleted", "result_file.updated", "platform_admin.access_invited", "platform_admin.access_updated",
    "content.report_created", "content.report_decided", "verification.decision_recorded",
    "admin.high_risk_action", "admin.reference_created", "admin.reference_updated",
    "subscription.manual_override",
    "event.created", "event.updated", "exam.cancelled",
    "exam.created", "exam.updated", "exam.published", "exam.completed", "exam.status_changed", "exam.timetable_changed",
    "support_case.status_changed",
    "registration.resubmitted", "registration.assignment_changed", "registration.comment_added",
    "student.identity_changed", "tenant_membership.role_revoked", "institution_type.changed",
    "job.posting.deleted",
    "attendance.month_locked","attendance.threshold_changed",
    "tenant.module_switched",
    "staff.link_requested", "staff.link_approved", "staff.link_declined", "staff.unlinked",
    "staff.employment_ended", "staff.link_cancelled", "staff.teacher_contact_searched",
    "student.duplicate_confirmed", "student.link_requested", "student.link_approved", "student.link_declined",
    "student.link_cancelled", "student.account_searched",
    "fee.payment_collected", "fee.assigned", "fee.structure_saved",
    "finance.category_created", "finance.category_updated", "finance.budget_set",
    "finance.donor_created", "finance.donor_updated", "finance.period_closed", "fee.installments_saved",
    "student.withdrawn", "student.graduated", "student.readmitted",
}

PENDING: dict[str, str] = {}


def _build() -> dict[str, AuditEvent]:
    return {}


AUDIT_EVENTS: dict[str, AuditEvent] = _build()


def registry_strict() -> bool:
    return False


def get_audit_event(name: str) -> AuditEvent | None:
    return None
