DEVELOPMENT_SAFE_PERIODIC_TASKS = frozenset(
    {
        "dispatch-domain-events",
        "dispatch-scheduled-announcements",
        "rescan-pending-files",
    }
)


def development_periodic_schedule(schedule, *, business_automation_enabled):
    raise NotImplementedError  # TODO: implement
