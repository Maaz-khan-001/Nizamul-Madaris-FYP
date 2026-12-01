from __future__ import annotations

import logging

from celery import shared_task


logger = logging.getLogger(__name__)


@shared_task(bind=True, max_retries=5)
def deliver_notification(
    self,
    notification_id: str,
    channels: list[str],
) -> dict[str, int]:
    return {}
