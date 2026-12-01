from __future__ import annotations

from typing import Any

from django.db import models
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.common.access import Public, Requires
from apps.common.access.engine import AccessGate
from apps.references.models import (
    RefDarjaLevel,
    RefGradeBand,
    RefLocation,
    RefMadrasaCategory,
    RefMaslak,
    RefProgramme,
    RefProgrammeType,
    RefSubject,
)
from apps.common.responses import success_response

REFERENCE_MODELS: dict[str, type[models.Model]] = {
    "locations": RefLocation,
    "maslak": RefMaslak,
    "madrasa-categories": RefMadrasaCategory,
    "programmes": RefProgramme,
    "programme-types": RefProgrammeType,
    "darja-levels": RefDarjaLevel,
    "subjects": RefSubject,
    "grade-bands": RefGradeBand,
}


def _serialize_row(model_name: str, row: models.Model) -> dict[str, Any]:
    return {}


class ReferenceListView(APIView):

    access = {
        "GET": Public(
            "platform reference lists (locations, maslak, categories, programmes, grade bands, boards) are public data "
            "the sign-up forms need; a darja or subject row of one madrasa is returned only to its own active members",
        ),
        "POST": Requires("references.manage_own", module="core", action_group="daily_work"),
    }
    permission_classes = [AccessGate]

    def get(self, request: Request, ref_type: str):
        return success_response(data={})

    def post(self, request: Request, ref_type: str):
        return success_response(data={})


class ReferenceDetailView(APIView):

    access = {"DELETE": Requires("references.manage_own", module="core", action_group="daily_work")}
    permission_classes = [AccessGate]

    def delete(self, request: Request, ref_type: str, item_id: str):
        return success_response(data={})
