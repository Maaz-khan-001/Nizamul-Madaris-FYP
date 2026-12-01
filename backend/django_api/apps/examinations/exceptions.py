from apps.common.exceptions import ConflictError, MadarisBaseException


class CompletedExamReadOnlyError(MadarisBaseException):

    status_code = 423
    default_code = "completed_read_only"
    default_detail = "Completed exams are read-only."


class InvalidExamTransitionError(ConflictError):

    default_code = "invalid_exam_transition"
    default_detail = "This action is not permitted in the exam's current state."
