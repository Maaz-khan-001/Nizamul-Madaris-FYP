"""Firebase.py firebase."""
import logging
import os
from pathlib import Path

import firebase_admin
from django.core.exceptions import ImproperlyConfigured
from firebase_admin import credentials

logger = logging.getLogger(__name__)

BASE_DIR = Path(__file__).resolve().parent.parent
SERVICE_ACCOUNT_PATH = BASE_DIR / "firebase" / "serviceAccountKey.json"


def initialize_firebase() -> None:
    if firebase_admin._apps:
        return
    if not SERVICE_ACCOUNT_PATH.exists():
        if os.environ.get("DJANGO_ENV") == "production":
            raise ImproperlyConfigured(
                "Firebase service account key is missing; it is required in production."
            )
        logger.warning(
            "Firebase service account key not found; Firebase is not initialised."
        )
        return
    firebase_admin.initialize_app(credentials.Certificate(SERVICE_ACCOUNT_PATH))
