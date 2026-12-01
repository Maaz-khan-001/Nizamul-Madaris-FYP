import re
import string
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from django.db import models

_SUFFIX_CHARS = string.ascii_uppercase + string.digits

_SUFFIX_LEN = 5
_PREFIX_LEN = 3
_PUBLIC_ID_LEN = _PREFIX_LEN + _SUFFIX_LEN

_PUBLIC_ID_RE = re.compile(r'^[a-z]{3}[A-Z0-9]{5}$')

PREFIX_STUDENT          = "std"
PREFIX_TEACHER          = "tec"
PREFIX_INSTITUTION      = "ins"
PREFIX_SUPER_ADMIN      = "sad"
PREFIX_SUPPORT_CASE     = "cmp"
PREFIX_BILLING_INVOICE  = "inv"
PREFIX_FEE_RECEIPT      = "rec"
PREFIX_LIBRARY_DOC      = "lib"
PREFIX_JOB_POSTING      = "job"
PREFIX_JOB_APPLICATION  = "app"
PREFIX_REVIEW_CASE      = "rep"
PREFIX_TENANT_EVENT     = "evt"
PREFIX_ANNOUNCEMENT     = "ann"
PREFIX_ATTENDANCE       = "att"
PREFIX_EXAMINATION      = "exm"
PREFIX_RESULT_SUB       = "res"
PREFIX_SYLLABUS         = "syl"
PREFIX_NOTIFICATION     = "not"

_ALL_PREFIXES: frozenset[str] = frozenset({
    PREFIX_STUDENT,
    PREFIX_TEACHER,
    PREFIX_INSTITUTION,
    PREFIX_SUPER_ADMIN,
    PREFIX_SUPPORT_CASE,
    PREFIX_BILLING_INVOICE,
    PREFIX_FEE_RECEIPT,
    PREFIX_LIBRARY_DOC,
    PREFIX_JOB_POSTING,
    PREFIX_JOB_APPLICATION,
    PREFIX_REVIEW_CASE,
    PREFIX_TENANT_EVENT,
    PREFIX_ANNOUNCEMENT,
    PREFIX_ATTENDANCE,
    PREFIX_EXAMINATION,
    PREFIX_RESULT_SUB,
    PREFIX_SYLLABUS,
    PREFIX_NOTIFICATION,
})

_MAX_RETRIES = 200


def generate_public_id(
    prefix: str,
    model_class: "type[models.Model] | None" = None,
    field_name: str = "public_id",
    max_retries: int = _MAX_RETRIES,
) -> str:
    return ""


def save_with_public_id_retry(
    instance,
    prefix: str,
    field_name: str,
    bound_save,
    *save_args,
    max_retries: int = 3,
    **save_kwargs,
):
    return None


def is_valid_public_id(value: str) -> bool:
    return bool(_PUBLIC_ID_RE.match(value))


def prefix_of(public_id: str) -> str:
    if not is_valid_public_id(public_id):
        raise ValueError(f"Not a valid public ID: {public_id!r}")
    return public_id[:_PREFIX_LEN]
