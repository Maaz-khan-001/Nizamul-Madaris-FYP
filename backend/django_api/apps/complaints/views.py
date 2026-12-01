from __future__ import annotations

from django.db import transaction
from django.db.models import Prefetch
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.exceptions import NotFoundError
from apps.common.pagination import StandardPagination
from apps.common.responses import success_response
from apps.complaints.models import SupportCase, SupportCaseMessage
from apps.complaints.serializers import (
    SupportCaseAdminMessageCreateSerializer,
    SupportCaseAssignSerializer,
    SupportCaseCreateSerializer,
    SupportCaseMessageCreateSerializer,
    SupportCaseSerializer,
    SupportCaseStatusUpdateSerializer,
)
from apps.complaints.services import SupportCaseService


class SupportCaseListCreateView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request: Request):
        pager = StandardPagination.from_request(request)
        queryset = SupportCase.objects.filter(created_by_user=request.user).select_related("tenant", "assigned_to").prefetch_related(
            "attachments__file",
            Prefetch(
                "messages",
                queryset=SupportCaseMessage.objects.filter(
                    visibility=SupportCaseMessage.Visibility.USER_VISIBLE
                ).select_related("created_by"),
            ),
        )
        return pager.response(SupportCaseSerializer(pager.slice(queryset), many=True).data)

    def post(self, request: Request):
        serializer = SupportCaseCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class SupportCaseDetailView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request: Request, case_id):
        support_case = SupportCaseService.get_owned_case(case_id, request.user)
        return success_response(SupportCaseSerializer(support_case).data)


class SupportCaseSubmitterMessageView(APIView):

    permission_classes = [IsAuthenticated]

    def post(self, request: Request, case_id):
        serializer = SupportCaseMessageCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        support_case = SupportCaseService.get_owned_case(case_id, request.user)
        message = SupportCaseService.add_submitter_follow_up(
            support_case=support_case,
            actor=request.user,
            body=serializer.validated_data["body"],
        )
        return success_response({"message_id": str(message.id)}, http_status=status.HTTP_201_CREATED)


class AdminSupportCaseListView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request: Request):
        return success_response(data={})


class AdminSupportCaseDetailView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request: Request, case_id):
        support_case = _operator_case(case_id, request.user)
        return success_response(SupportCaseSerializer(support_case).data)


class AdminSupportCaseAssignView(APIView):

    permission_classes = [IsAuthenticated]

    def post(self, request: Request, case_id):
        serializer = SupportCaseAssignSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AdminSupportCaseMessageView(APIView):

    permission_classes = [IsAuthenticated]

    @transaction.atomic
    def post(self, request: Request, case_id):
        serializer = SupportCaseAdminMessageCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class AdminSupportCaseStatusView(APIView):

    permission_classes = [IsAuthenticated]

    def patch(self, request: Request, case_id):
        serializer = SupportCaseStatusUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        support_case = _operator_case(case_id, request.user)
        support_case = SupportCaseService.update_status(
            support_case=support_case,
            actor=request.user,
            new_status=serializer.validated_data["status"],
            notes=serializer.validated_data.get("notes", ""),
        )
        return success_response({"case_id": str(support_case.id), "new_status": support_case.status})


def _operator_case(case_id, user) -> SupportCase:
    try:
        support_case = SupportCaseService.operator_queryset(user).get(id=case_id)
    except SupportCase.DoesNotExist as exc:
        raise NotFoundError("Support case not found.") from exc
    SupportCaseService.assert_can_view_as_operator(user, support_case)
    return support_case
