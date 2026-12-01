from __future__ import annotations

import logging

from celery import shared_task

from apps.common.jobs import audited_job


logger = logging.getLogger(__name__)


@shared_task
@audited_job
def rescan_pending_files() -> dict[str, int]:
    return {}
