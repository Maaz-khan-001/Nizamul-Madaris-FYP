import uuid
from django.conf import settings
from django.db import models
from django.utils import timezone

from apps.common.tenant_links import ParentTenantManager, ParentTenantMixin


class LibraryDocument(models.Model):

    class Language(models.TextChoices):
        AR = "ar", "Arabic"
        UR = "ur", "Urdu"
        EN = "en", "English"
        BILINGUAL = "bilingual", "Bilingual"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        PUBLISHED = "published", "Published"
        REMOVED = "removed", "Removed"
        ARCHIVED = "archived", "Archived"

    class Category(models.TextChoices):
        PDF_BOOK = "pdf_book", "PDF Book"
        ISLAMIC_LITERATURE = "islamic_literature", "Islamic Literature"
        EDUCATIONAL_DOC = "educational_doc", "Educational Document"
        REFERENCE_MATERIAL = "reference_material", "Reference Material"
        LECTURE_NOTES = "lecture_notes", "Lecture Notes"
        SCHOLARLY_ARTICLE = "scholarly_article", "Scholarly Article"
        QURAN_TAFSEER = "quran_tafseer", "Quran and Tafseer"
        HADITH = "hadith", "Hadith"
        FIQH_FATWA = "fiqh_fatwa", "Fiqh and Fatwa"
        AQEEDAH = "aqeedah", "Aqeedah"
        SEERAH_HISTORY = "seerah_history", "Seerah and Islamic History"
        ARABIC_LANGUAGE = "arabic_language", "Arabic Language and Grammar"
        TAJWEED = "tajweed", "Tajweed and Qiraat"
        PAST_PAPERS = "past_papers", "Past Papers"
        AUDIO_LECTURE = "audio_lecture", "Audio Lecture"
        VIDEO_LECTURE = "video_lecture", "Video Lecture"
        CURRICULUM = "curriculum", "Curriculum and Syllabus"
        ARTICLES = "articles", "Articles"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    tenant = models.ForeignKey(
        "tenants.Tenant",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="library_documents",
    )
    uploader_user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="uploaded_library_documents",
    )
    title = models.CharField(max_length=255)
    author_source = models.CharField(max_length=255, null=True, blank=True)
    category = models.CharField(
        max_length=100,
        choices=Category.choices,
        default=Category.PDF_BOOK,
    )
    subject = models.CharField(max_length=100, null=True, blank=True)
    description = models.TextField(null=True, blank=True)

    language = models.CharField(
        max_length=20,
        choices=Language.choices,
        default=Language.UR,
    )
    title_ur = models.CharField(max_length=255, null=True, blank=True)
    title_en = models.CharField(max_length=255, null=True, blank=True)
    description_ur = models.TextField(null=True, blank=True)
    description_en = models.TextField(null=True, blank=True)

    compliance_acknowledged_at = models.DateTimeField(null=True, blank=True)
    status = models.CharField(
        max_length=20,
        choices=Status.choices,
        default=Status.DRAFT,
    )
    published_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(default=timezone.now)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "library_documents"
        ordering = ["-published_at", "-created_at"]
        indexes = [
            models.Index(fields=["status", "published_at"]),
            models.Index(fields=["uploader_user"]),
            models.Index(fields=["category", "subject"]),
        ]

    def __str__(self):
        return f"{self.title} ({self.status})"

    def ensure_stats_exist(self):
        if not hasattr(self, "stats"):
            LibraryDocumentStats.objects.create(library_document=self)


class LibraryDocumentFile(ParentTenantMixin, models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    TENANT_PARENT = "library_document"

    tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+",
    )
    library_document = models.ForeignKey(
        LibraryDocument,
        on_delete=models.CASCADE,
        related_name="files",
    )
    file_record = models.ForeignKey(
        "files.FileRecord",
        on_delete=models.CASCADE,
        related_name="library_files",
    )
    created_at = models.DateTimeField(default=timezone.now)

    objects = ParentTenantManager()

    class Meta:
        db_table = "library_document_files"
        ordering = ["created_at"]

    def __str__(self):
        return f"File for {self.library_document.title}"


class LibraryDocumentStats(ParentTenantMixin, models.Model):

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    TENANT_PARENT = "library_document"

    tenant = models.ForeignKey(
        "tenants.Tenant", null=True, blank=True, on_delete=models.PROTECT, related_name="+",
    )
    library_document = models.OneToOneField(
        LibraryDocument,
        on_delete=models.CASCADE,
        related_name="stats",
    )
    download_count = models.BigIntegerField(default=0)
    view_count = models.BigIntegerField(default=0)
    upvote_count = models.BigIntegerField(default=0)
    downvote_count = models.BigIntegerField(default=0)
    report_count = models.BigIntegerField(default=0)
    save_count = models.BigIntegerField(default=0)
    updated_at = models.DateTimeField(auto_now=True)

    objects = ParentTenantManager()

    class Meta:
        db_table = "library_document_stats"

    def __str__(self):
        return (
            f"Stats for {self.library_document.title}: "
            f"DL={self.download_count}, UP={self.upvote_count}, "
            f"DN={self.downvote_count}, RPT={self.report_count}"
        )


class ContentInteraction(models.Model):

    class ContentType(models.TextChoices):
        LIBRARY_DOCUMENT = "library_document", "Library Document"
        TENANT_EVENT = "tenant_event", "Tenant Event"

    class InteractionType(models.TextChoices):
        UPVOTE = "upvote", "Upvote"
        DOWNVOTE = "downvote", "Downvote"
        SAVE = "save", "Save"
        MUTE = "mute", "Mute"
        REPORT = "report", "Report"

    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        DISMISSED = "dismissed", "Dismissed"
        REVIEWED = "reviewed", "Reviewed"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    content_type = models.CharField(
        max_length=30,
        choices=ContentType.choices,
    )
    content_id = models.UUIDField()
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="content_interactions",
    )
    interaction_type = models.CharField(
        max_length=20,
        choices=InteractionType.choices,
    )
    reason = models.TextField(null=True, blank=True)
    status = models.CharField(
        max_length=20,
        choices=Status.choices,
        default=Status.ACTIVE,
    )
    created_at = models.DateTimeField(default=timezone.now)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "content_interactions"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["content_type", "content_id", "interaction_type"]),
            models.Index(fields=["user", "interaction_type"]),
            models.Index(fields=["content_type", "interaction_type", "status"]),
        ]

    def __str__(self):
        return f"{self.user} - {self.interaction_type} on {self.content_type}:{self.content_id}"
