from __future__ import annotations

import logging
from typing import Any, Protocol

from apps.identity.models import User

logger = logging.getLogger(__name__)


class NotificationProvider(Protocol):

    def send(self, user: User, payload: dict[str, Any]) -> str:
        """Send."""


class LoggingNotificationProvider:

    def send(self, user: User, payload: dict[str, Any]) -> str:
        return ""


def get_notification_provider() -> NotificationProvider:
    return None
