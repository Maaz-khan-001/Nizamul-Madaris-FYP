from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.views import APIView

from apps.common.responses import success_response
from apps.discovery.serializers import CreateFavouriteSerializer
from apps.discovery.services import FavouriteService


class PublicInstitutionListView(APIView):

    permission_classes = [AllowAny]

    def get(self, request):
        return success_response(data={})


class PublicInstitutionDetailView(APIView):

    permission_classes = [AllowAny]

    def get(self, request, tenant_id):
        return success_response(data={})


class FavouriteListView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request):
        return success_response(data={})

    def post(self, request):
        serializer = CreateFavouriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return success_response(data={})


class FavouriteDetailView(APIView):

    permission_classes = [IsAuthenticated]

    def delete(self, request, tenant_id):
        FavouriteService.remove_favourite(
            user=request.user,
            tenant_id=tenant_id,
        )
        return success_response(data=None, message="Institution removed from favourites.")
