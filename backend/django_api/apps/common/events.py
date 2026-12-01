from __future__ import annotations

import logging
from dataclasses import dataclass, field
from typing import Any


logger = logging.getLogger(__name__)

BANNED_PAYLOAD_FIELDS = frozenset({
    "cnic", "cnic_number", "b_form", "bform", "b_form_number",
    "phone", "phone_number", "mobile", "mobile_number", "whatsapp", "whatsapp_number",
    "email", "email_address",
    "name", "full_name", "first_name", "last_name", "father_name", "mother_name",
    "guardian_name", "student_name", "teacher_name", "user_name", "username", "institution_name",
    "address", "street_address", "date_of_birth", "dob", "photo",
    "password", "token", "otp",
    "title", "body", "message",
})


class EventRegistryError(ValueError):
    """Event registry error."""


@dataclass(frozen=True)
class EventType:

    name: str
    fields: frozenset[str]
    consumers: tuple[str, ...] = ()
    schema_version: int = 1
    legacy_personal: frozenset[str] = field(default_factory=frozenset)
    legacy_stage: str = ""


CONSUMERS: dict[str, str] = {
    "tenant_attendance_event": "_notify_tenant_attendance_event",
    "platform_new_registration": "_notify_platform_new_registration",
    "institution_approved": "_notify_institution_approved",
    "institution_rejected": "_notify_institution_rejected",
    "registration_changes_requested": "_notify_registration_changes_requested",
    "platform_new_teacher_registration": "_notify_platform_new_teacher_registration",
    "teacher_approved": "_notify_teacher_approved",
    "teacher_rejected": "_notify_teacher_rejected",
    "platform_profile_change": "_notify_platform_profile_change",
    "institution_profile_approved": "_notify_institution_profile_approved",
    "institution_profile_rejected": "_notify_institution_profile_rejected",
    "member_invited": "_notify_member_invited",
    "tenant_job_application_submitted": "_notify_tenant_job_application_submitted",
    "teacher_application_status_changed": "_notify_teacher_application_status_changed",
    "teacher_application_note_sent": "_notify_teacher_application_note_sent",
    "tenant_application_accepted": "_notify_tenant_application_accepted",
    "matching_job_posting": "_notify_matching_job_posting",
    "posting_closed_or_removed": "_notify_posting_closed_or_removed",
    "exam_notifications": "examinations.notifications.dispatch_exam_notification",
    "academic_result_notices": "_notify_academic_results",
    "guardian_result_notifications": "guardian_comm.tasks.dispatch_guardian_result_notifications",
    "tenant_budget_threshold": "_notify_tenant_budget_threshold",
    "student_portfolio_record": "_notify_student_portfolio_record",
    "student_fee_receipt": "_notify_student_fee_receipt",
    "tenant_late_fee": "_notify_tenant_late_fee",
    "platform_support_case_submitted": "_notify_platform_support_case_submitted",
    "support_case_status_changed": "_notify_support_case_status_changed",
    "support_case_response_added": "_notify_support_case_response_added",
    "tenant_event_published": "_notify_tenant_event_published",
    "platform_content_report": "_notify_platform_content_report",
    "platform_announcement": "_notify_platform_announcement",
    "subscription_notices": "_notify_subscription_event",
    "tenant_guardian_event": "_notify_tenant_guardian_event",
}

_EVENTS: list[EventType] = []


def _e(name: str, fields: set[str], consumers: tuple[str, ...] = (), *, legacy: set[str] = frozenset(),
       stage: str = "") -> None:
    return None


_e("institution.registration.submitted", {"case_id"}, ("platform_new_registration",),
   legacy={"institution_name"}, stage="R3")
_e("institution.registration.resubmitted", {"case_id"}, ("platform_new_registration",))
_e("institution.registration.approved",
   {"case_id", "subject_type", "tenant_id", "membership_id", "profile_id", "user_id", "trial_ends_at"},
   ("institution_approved",))
_e("institution.registration.rejected", {"case_id", "subject_type", "reason_code"}, ("institution_rejected",))
_e("institution.registration.changes_requested", {"case_id", "subject_type", "required_changes"},
   ("registration_changes_requested",))
_e("teacher.registration.submitted", {"case_id", "teacher_user_id"}, ("platform_new_teacher_registration",))
_e("teacher.registration.resubmitted", {"case_id", "user_id"}, ("platform_new_teacher_registration",))
_e("teacher.registration.approved",
   {"case_id", "subject_type", "teacher_user_id", "user_id", "teacher_profile_id", "credential_count"},
   ("teacher_approved",))
_e("teacher.registration.rejected", {"case_id", "subject_type", "reason_code"}, ("teacher_rejected",))
_e("teacher.registration.changes_requested", {"case_id", "subject_type", "required_changes"},
   ("registration_changes_requested",))
_e("profile.change.submitted", set(), ("platform_profile_change",))
_e("profile.change.approved", {"version_id", "decision_id"}, ("institution_profile_approved",))
_e("profile.change.rejected", {"version_id", "decision_id"}, ("institution_profile_rejected",))
_e("tenant.profile_updated", {"profile_id"})

_e("membership.member.invited", {"role", "tenant_id"}, ("member_invited",), legacy={"email"}, stage="R3")
_e("membership.ownership.transferred", {"from_user_id", "to_user_id", "tenant_id"})
_e("membership.permission.granted", {"subject_type", "subject_id", "permission_code", "scope_type", "scope_id"})
_e("staff.appointment.created", {"staff_appointment_id"})
_e("staff.appointment.updated", {"staff_appointment_id", "status"})
_e("staff.link.requested", {"staff_appointment_id", "link_request_id"})
_e("staff.link.decided", {"staff_appointment_id", "link_request_id", "decision"})
_e("staff.link.cancelled", {"staff_appointment_id", "link_request_id"})

_e("teacher.profile_updated", {"teacher_profile_id", "fields_changed", "requires_review"})
_e("teacher.credential_submitted", {"credential_id", "teacher_profile_id", "credential_type", "version_number"})
_e("job.posting.created", {"job_posting_id", "status"})
_e("job.posting.updated", {"job_posting_id", "status"})
_e("job.posting.opened",
   {"job_posting_id", "subject_ids", "subject_requirements", "position_type", "maslak_preference_id",
    "location_id"},
   ("matching_job_posting",))
_e("job.posting.closed", {"job_posting_id", "status", "application_ids", "teacher_user_ids"},
   ("posting_closed_or_removed",))
_e("job.posting.removed", {"job_posting_id", "status", "application_ids", "teacher_user_ids"},
   ("posting_closed_or_removed",))
_e("job.application.submitted", {"application_id", "job_posting_id", "teacher_profile_id", "teacher_user_id"},
   ("tenant_job_application_submitted",))
_e("job.application.status_changed",
   {"application_id", "job_posting_id", "teacher_user_id", "previous_status", "status"},
   ("teacher_application_status_changed",))
_e("job.application.note_sent", {"application_id", "note_id", "teacher_user_id"},
   ("teacher_application_note_sent",))
_e("job.application.accepted", {"application_id", "job_posting_id", "teacher_user_id", "staff_appointment_id"},
   ("tenant_application_accepted",))

_e("student.record.created", {"student_id"})
_e("student.record.updated", {"student_id"})
_e("student.enrollment.created", {"student_id", "enrollment_id"})
_e("student.enrollment.updated", {"student_id", "enrollment_id"})
_e("student_identity.account_linked", {"student_identity_id"})
_e("student.lifecycle.admitted", {"student_id", "effective_date"})
_e("student.lifecycle.withdrawn", {"student_id", "effective_date"})
_e("student.lifecycle.readmitted", {"student_id", "effective_date"})
_e("student.lifecycle.graduated", {"student_id", "effective_date"})
_e("attendance.session.submitted", {"session_id", "entry_count"})
_e("attendance.correction.applied", {"session_id", "correction_count"}, ("tenant_attendance_event",))
_e("attendance.month.locked", {"month", "session_count"}, ("tenant_attendance_event",))
_e("student.link.requested", {"student_id", "link_request_id"})
_e("student.link.decided", {"student_id", "link_request_id", "decision"})
_e("student.link.cancelled", {"student_id", "link_request_id"})
_e("discipline_record.created", {"record_id", "tenant_student_id", "category"}, ("student_portfolio_record",))
_e("achievement_record.created", {"record_id", "tenant_student_id"}, ("student_portfolio_record",),
   legacy={"title"}, stage="R3")

_RESULT_CONSUMERS = ("academic_result_notices", "guardian_result_notifications")
_e("academic.results.published",
   {"submission_id", "track_type", "darja_id", "session_label", "student_count"}, _RESULT_CONSUMERS)
_e("academic.school_results.published",
   {"submission_id", "track_type", "school_class_id", "school_section_id", "session_label", "student_count"},
   _RESULT_CONSUMERS)
_EXAM_FIELDS = {"exam_id", "exam_name", "session_label", "track_type", "scopes"}
_e("exam.published", _EXAM_FIELDS, ("exam_notifications",))
_e("exam.timetable.updated", _EXAM_FIELDS, ("exam_notifications",))
_e("exam.cancelled", _EXAM_FIELDS | {"reason"}, ("exam_notifications",))
_e("exam.created", {"exam_id", "track_type"})
_e("exam.updated", {"exam_id", "changed"})
_e("exam.status_changed", {"exam_id", "from_status", "to_status", "source"})
_e("academic.grade_bands.changed", {"grade_band_set_id", "owner_type", "version_number"})
_e("syllabus.document_uploaded", {"syllabus_id", "track_type"}, legacy={"title"}, stage="R3")

_e("finance.budget_threshold_exceeded",
   {"budget_id", "category_id", "category_name", "period_label", "budget_amount_pkr", "total_spent_pkr",
    "spent_percentage", "alert_threshold_pct"},
   ("tenant_budget_threshold",))
_e("finance.record_recorded", {"record_id", "kind", "amount_pkr", "category_id", "track_type"})
_e("finance.record_voided", {"record_id", "offsetting_record_id", "kind", "amount_pkr", "track_type"})
_e("finance.period_closed", {"month"})
_e("fee.payment_receipt_generated",
   {"collection_id", "tenant_student_id", "receipt_number", "receipt_serial", "amount_received_pkr"},
   ("student_fee_receipt",))
_e("fee.payment_voided",
   {"collection_id", "offsetting_collection_id", "tenant_student_id", "receipt_number", "amount_received_pkr"})
_e("fee.late_fee_applied", {"fee_due_record_id", "tenant_student_id", "late_fee_pkr"}, ("tenant_late_fee",))
_SUBJECT = {"subject_type", "subject_id"}
_e("subscription.payment_confirmed", _SUBJECT | {"invoice_id", "reactivated"}, ("subscription_notices",))
_e("subscription.payment_failed", _SUBJECT, ("subscription_notices",))
_e("subscription.reminder",
   _SUBJECT | {"phase", "milestone", "days_remaining", "deadline", "reminder_key"}, ("subscription_notices",))
_e("subscription.billing_fee_changed",
   _SUBJECT | {"billing_snapshot_id", "previous_fee", "upcoming_fee"}, ("subscription_notices",))
for _status in ("grace_period", "suspended", "inactive"):
    _e(f"subscription.{_status}", _SUBJECT | {"status"}, ("subscription_notices",))
_e("subscription.payment_needs_review",
   {"reason", "tracker", "expected_amount", "reported_amount", "reported_currency"})
_e("subscription.duplicate_payment_detected",
   {"reason", "invoice_id", "subject_type", "subject_id", "transaction_id", "amount", "currency"})
_e("subscription.excess_payment_refunded",
   {"transaction_id", "refund_transaction_id", "amount", "currency", "subject_id"})

_e("complaint.submitted", {"case_id", "case_type", "reference_number", "submitter_user_id"},
   ("platform_support_case_submitted",))
_e("complaint.status_changed", {"case_id", "reference_number", "status", "submitter_user_id"},
   ("support_case_status_changed",))
_e("complaint.response_added", {"case_id", "submitter_user_id"}, ("support_case_response_added",))
_e("event.published", {"event_id", "tenant_id", "audience", "target_city_id"}, ("tenant_event_published",),
   legacy={"title"}, stage="R3")
_e("content.report_created", {"case_id", "event_id", "document_id", "tenant_id"}, ("platform_content_report",))
_ANNOUNCEMENT = {"announcement_id", "target_audience", "target_city_id", "status", "send_at"}
_e("platform_announcement.delivered", _ANNOUNCEMENT, ("platform_announcement",),
   legacy={"title", "body"}, stage="R3")
_e("platform_announcement.scheduled", _ANNOUNCEMENT, legacy={"title", "body"}, stage="R3")

_GUARDIAN = {"student_id", "contact_id"}
_e("guardian.monthly_summary", _GUARDIAN | {"month"}, ("tenant_guardian_event",))
_e("guardian.absence_alert", _GUARDIAN | {"consecutive_days"}, ("tenant_guardian_event",))
_e("guardian.result_notification",
   _GUARDIAN | {"result_entry_id", "submission_id", "corrected", "session_label"}, ("tenant_guardian_event",))
_e("guardian.fee_reminder", _GUARDIAN | {"fee_due_record_id", "amount_pkr", "due_date"}, ("tenant_guardian_event",))
_e("guardian.fee_overdue", _GUARDIAN | {"fee_due_record_id", "amount_pkr", "due_date"}, ("tenant_guardian_event",))
_e("guardian.discipline_alert", _GUARDIAN | {"discipline_record_id", "category"}, ("tenant_guardian_event",))
_e("guardian.suspension_alert", _GUARDIAN | {"discipline_record_id", "category"}, ("tenant_guardian_event",))

EVENTS: dict[str, EventType] = {event.name: event for event in _EVENTS}
if len(EVENTS) != len(_EVENTS):
    raise RuntimeError("Duplicate domain event declaration in apps/common/events.py")
del _EVENTS


def get_event_type(name: str) -> EventType | None:
    return None


def emit(
    event_type: str,
    *,
    aggregate_type: str,
    aggregate_id: Any,
    payload: dict | None = None,
    tenant_id: Any | None = None,
    actor_id: Any | None = None,
):
    return None
