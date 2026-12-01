from django.db import transaction
from django.db.models import F

from apps.library.models import LibraryDocument, LibraryDocumentStats


class LibraryService:

    @staticmethod
    def visible_document(document_id, *, user=None, allow_uploader=False):
        return None

    @staticmethod
    def list_documents(
        user=None,
        category=None,
        subject=None,
        language=None,
        topic=None,
        q=None,
        ordering="-published_at",
        status=LibraryDocument.Status.PUBLISHED,
        uploader_user=None,
        tenant_id=None,
    ):
        return None

    @staticmethod
    def list_saved_documents(user, category=None, q=None, ordering="-published_at"):
        return None

    @staticmethod
    @transaction.atomic
    def create_document(uploader_user, validated_data, uploaded_file=None, tenant=None):
        return None

    @staticmethod
    @transaction.atomic
    def record_interaction(user, document_id, interaction_type, reason=None):
        return None

    @staticmethod
    @transaction.atomic
    def remove_interaction(user, document_id, interaction_type):
        return None

    @staticmethod
    @transaction.atomic
    def record_download(document_id, file_id=None, count_download=False):
        return None

    @staticmethod
    def count_download_once(file_record, user_key: str) -> bool:
        return False

    @staticmethod
    def record_view(document_id):
        stats, _ = LibraryDocumentStats.objects.get_or_create(
            library_document_id=document_id
        )
        LibraryDocumentStats.objects.filter(id=stats.id).update(
            view_count=F("view_count") + 1
        )
