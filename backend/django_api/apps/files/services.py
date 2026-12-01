from __future__ import annotations

import re
import uuid
from typing import Any

from django.core.files.uploadedfile import UploadedFile

from apps.files.models import FileRecord

ALLOWED_CONTENT_TYPES = {
    "application/pdf",
    "image/jpeg",
    "image/png",
    "image/webp",
}
MAX_BYTES = 5 * 1024 * 1024
SAFE_STORAGE_COMPONENT = re.compile(r"^[a-z0-9][a-z0-9_]{0,99}$")
LIBRARY_CONTENT_TYPES_BY_EXTENSION = {
    ".pdf": {"application/pdf"},
    ".epub": {"application/epub+zip"},
    ".doc": {"application/msword"},
    ".docx": {
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    },
    ".xls": {"application/vnd.ms-excel"},
    ".xlsx": {
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    },
    ".ppt": {"application/vnd.ms-powerpoint"},
    ".pptx": {
        "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    },
    ".txt": {"text/plain"},
    ".md": {"text/markdown", "text/x-markdown", "text/plain"},
    ".csv": {"text/csv", "application/csv", "application/vnd.ms-excel", "text/plain"},
    ".odt": {"application/vnd.oasis.opendocument.text"},
    ".ods": {"application/vnd.oasis.opendocument.spreadsheet"},
    ".odp": {"application/vnd.oasis.opendocument.presentation"},
    ".rtf": {"application/rtf", "text/rtf"},
    ".mp3": {"audio/mpeg", "audio/mp3"},
    ".m4a": {"audio/mp4", "audio/x-m4a", "audio/m4a"},
    ".wav": {"audio/wav", "audio/x-wav", "audio/wave"},
    ".ogg": {"audio/ogg", "application/ogg", "audio/vorbis"},
    ".aac": {"audio/aac", "audio/x-aac", "audio/aacp"},
    ".mp4": {"video/mp4"},
    ".webm": {"video/webm"},
    ".mov": {"video/quicktime"},
    ".jpg": {"image/jpeg"},
    ".jpeg": {"image/jpeg"},
    ".png": {"image/png"},
    ".webp": {"image/webp"},
    ".gif": {"image/gif"},
}
SYLLABUS_OWNER_TYPES = {"academic_syllabus"}
SYLLABUS_CONTENT_TYPES_BY_EXTENSION = {
    ".pdf": {"application/pdf"},
    ".doc": {"application/msword"},
    ".docx": {
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    },
    ".ppt": {"application/vnd.ms-powerpoint"},
    ".pptx": {
        "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    },
    ".xls": {"application/vnd.ms-excel"},
    ".xlsx": {
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    },
    ".csv": {"text/csv", "application/csv", "application/vnd.ms-excel"},
    ".jpg": {"image/jpeg"},
    ".jpeg": {"image/jpeg"},
    ".png": {"image/png"},
    ".webp": {"image/webp"},
}
LIBRARY_LARGE_MEDIA_EXTENSIONS = {".mp3", ".m4a", ".wav", ".ogg", ".aac", ".mp4", ".webm", ".mov"}
LIBRARY_LARGE_MEDIA_MAX_BYTES = 25 * 1024 * 1024
_CANONICAL_CONTENT_TYPE = {
    ".mp3": "audio/mpeg",
    ".m4a": "audio/mp4",
    ".wav": "audio/wav",
    ".rtf": "application/rtf",
    ".csv": "text/csv",
    ".md": "text/markdown",
    ".ogg": "audio/ogg",
    ".aac": "audio/aac",
}


_GENERIC_CONTENT_TYPES = {"", "application/octet-stream", "binary/octet-stream"}


_ZIP_MAX_ENTRIES = 2000
_ZIP_MAX_UNCOMPRESSED = 200 * 1024 * 1024
_ZIP_BAD_SUFFIXES = (".exe", ".dll", ".apk", ".bat", ".js", ".vbs", ".cmd", ".com", ".scr", ".msi", ".jar")
_OOXML_MAIN_PART = {
    ".docx": "word/document.xml",
    ".pptx": "ppt/presentation.xml",
    ".xlsx": "xl/workbook.xml",
}
_ODF_MIMETYPES = {
    ".odt": b"application/vnd.oasis.opendocument.text",
    ".ods": b"application/vnd.oasis.opendocument.spreadsheet",
    ".odp": b"application/vnd.oasis.opendocument.presentation",
}
_LEGACY_MACRO_MARKERS = (b"VBA", b"_VBA_PROJECT", b"Macros", b"_VBA_PROJECT_CUR")


class FileUploadService:

    @staticmethod
    def upload_registration_file(
        uploaded: UploadedFile,
        *,
        owner_id: uuid.UUID,
        document_type: str,
        owner_type: str = "institution_registration",
        uploaded_by: Any | None = None,
        tenant: Any | None = None,
    ) -> FileRecord:
        return None


    @staticmethod
    def upload_library_file(
        uploaded: UploadedFile,
        *,
        owner_id: uuid.UUID,
        uploaded_by: Any,
        tenant: Any | None = None,
    ) -> FileRecord:
        return None
