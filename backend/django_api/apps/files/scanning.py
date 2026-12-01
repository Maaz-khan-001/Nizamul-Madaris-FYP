from __future__ import annotations

import logging


logger = logging.getLogger(__name__)

EICAR_SIGNATURE = (
    b"X5O!P%@AP[4\\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*"
)


def scan_file_content(content: bytes) -> str:
    return ""
