"""Academics views 3."""
from rest_framework.views import APIView

from apps.academics.models import AcademicResultSubmission
from apps.academics.views import VIEW_RESULTS
from apps.common.access import OwnRecordsOnly
from apps.common.access.engine import AccessGate
from apps.common.responses import success_response
from rest_framework import serializers


class ResultSheetRowSerializer(serializers.ModelSerializer):

    scope_name = serializers.SerializerMethodField()
    section_name = serializers.CharField(source="school_section.name", read_only=True, default=None)
    entries_count = serializers.IntegerField(read_only=True)
    passed_count = serializers.IntegerField(read_only=True)
    failed_count = serializers.IntegerField(read_only=True)
    absent_count = serializers.IntegerField(read_only=True)

    class Meta:
        model = AcademicResultSubmission
        fields = [
            "id", "track_type", "scope_name", "section_name", "session_label",
            "exam_id", "status", "submitted_at",
            "entries_count", "passed_count", "failed_count", "absent_count", "created_at",
        ]
        read_only_fields = fields

    def get_scope_name(self, obj):
        scope = obj.darja or obj.school_class
        return scope.display_name if scope else None


class ResultSheetListView(APIView):

    access = {"GET": VIEW_RESULTS}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})


class MyResultsView(APIView):

    access = {"GET": OwnRecordsOnly("the signed-in student's own official results", action_group="read")}
    permission_classes = [AccessGate]

    def get(self, request):
        return success_response(data={})
