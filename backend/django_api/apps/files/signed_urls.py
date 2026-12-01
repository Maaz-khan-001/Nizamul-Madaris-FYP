from __future__ import annotations

from django.core.signing import TimestampSigner

_SIGNER = TimestampSigner(salt="madaris-file-download")


def build_download_token(file_id: str) -> str:
    return ""


def verify_download_token(token: str, *, max_age: int | None = None) -> str:
    return ""


def build_download_path(file_id: str) -> str:
    return ""
