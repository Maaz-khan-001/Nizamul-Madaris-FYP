from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from rest_framework.views import APIView

from apps.common.access import OwnRecordsOnly, Public
from apps.common.access.engine import AccessGate
from apps.common.responses import success_response
from apps.library.models import ContentInteraction
from apps.library.serializers import (
    ContentInteractionSerializer,
    LibraryDocumentCreateSerializer,
    LibraryDocumentListSerializer,
    LibraryDocumentUpdateSerializer,
)
from django.shortcuts import get_object_or_404


PERSONAL = "support"


class PublicLibraryListView(APIView):

    access = {
        "GET": Public(
            "published platform library documents are public by design (API 8.1, Mod 7.27.3); only published rows "
            "are listed and no personal data is returned",
        ),
    }
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class LibraryDocumentListView(APIView):

    access = {
        "GET": OwnRecordsOnly(
            "the published platform library for any signed-in account; the interaction state returned is the caller's own",
            action_group="read",
        ),
    }
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class LibraryDocumentCreateView(APIView):

    access = {
        "POST": OwnRecordsOnly(
            "any signed-in account uploads as itself; publishing in a madrasa's name is checked in the view "
            "(library.publish_as_madrasa)",
            action_group="daily_work",
        ),
    }
    permission_classes = [AccessGate]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def post(self, request):
        serializer = LibraryDocumentCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class MyLibraryUploadsListView(APIView):

    access = {"GET": OwnRecordsOnly("the caller's own uploads (list_documents(uploader_user=request.user))", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class SavedLibraryDocumentsListView(APIView):

    access = {"GET": OwnRecordsOnly("the caller's own saved documents (list_saved_documents(user=request.user))", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class LibraryDocumentDetailView(APIView):

    access = {
        "GET": OwnRecordsOnly("a published document, or the caller's own unpublished one (visible_document)", action_group="read"),
        "PATCH": OwnRecordsOnly("only the uploader, or a platform admin, edits a document", action_group=PERSONAL),
        "DELETE": OwnRecordsOnly("only the uploader, or a platform admin, archives a document", action_group=PERSONAL),
    }
    permission_classes = [AccessGate]

    def get(self, request, pk):
        instance = get_object_or_404(ContentInteraction.objects.none(), pk=pk)
        return success_response(data=LibraryDocumentListSerializer(instance).data)


    def patch(self, request, pk):
        serializer = LibraryDocumentUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})

    def delete(self, request, pk):
        return success_response(data={})


class LibraryDocumentDownloadView(APIView):

    access = {"GET": OwnRecordsOnly("a published document, for any signed-in account", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request, pk):
        return success_response(data={})


class LibraryDocumentInteractionView(APIView):

    access = {"POST": OwnRecordsOnly("the caller's own vote, save, mute or report on a visible document", action_group=PERSONAL)}
    permission_classes = [AccessGate]

    def post(self, request, pk):
        serializer = ContentInteractionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class LibraryDocumentRemoveInteractionView(APIView):

    access = {"DELETE": OwnRecordsOnly("cancels only the caller's own interaction", action_group=PERSONAL)}
    permission_classes = [AccessGate]

    def delete(self, request, pk, interaction_type):
        return success_response(data={})


class LibraryStatsOverviewView(APIView):

    access = {
        "GET": Public("platform-wide counters of published documents and downloads; aggregate numbers, no personal data"),
    }
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})
