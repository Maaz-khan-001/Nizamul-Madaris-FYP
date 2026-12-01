from celery import shared_task

from apps.common.jobs import audited_job


@shared_task
@audited_job
def dispatch_scheduled_announcements() -> dict[str, int]:
    return {}
