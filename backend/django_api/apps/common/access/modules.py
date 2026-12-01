"""Common modules."""
from __future__ import annotations

CORE = "core"
FINANCE = "finance_module"
FEES = "fee_management"
EXAMS = "examination_management"
PARENT_COMMUNICATION = "parent_communication"

OPTIONAL_MODULES: tuple[str, ...] = (FINANCE, FEES, EXAMS, PARENT_COMMUNICATION)
MODULES: frozenset[str] = frozenset((CORE, *OPTIONAL_MODULES))

MODULE_LABELS: dict[str, str] = {
    CORE: "Core",
    FINANCE: "Finance",
    FEES: "Fee management",
    EXAMS: "Examinations",
    PARENT_COMMUNICATION: "Parent communication",
}

APP_MODULES: dict[str, str] = {
    "finance": FINANCE,
    "fees": FEES,
    "examinations": EXAMS,
    "guardian_comm": PARENT_COMMUNICATION,
}
