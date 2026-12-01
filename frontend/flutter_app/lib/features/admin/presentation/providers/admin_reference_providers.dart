import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../data/models/admin_reference_dto.dart';
import 'admin_notifier.dart';

final selectedReferenceCategoryProvider =
    NotifierProvider<SelectedReferenceCategoryNotifier, ReferenceCategoryType>(
      SelectedReferenceCategoryNotifier.new,
    );

class SelectedReferenceCategoryNotifier
    extends Notifier<ReferenceCategoryType> {
  @override
  ReferenceCategoryType build() => ReferenceCategoryType.madrasaCategories;

  void select(ReferenceCategoryType category) {
    state = category;
  }
}

final adminReferenceDataProvider =
    AsyncNotifierProvider<
      AdminReferenceDataNotifier,
      List<AdminReferenceItemDto>
    >(AdminReferenceDataNotifier.new);

class AdminReferenceDataNotifier
    extends AsyncNotifier<List<AdminReferenceItemDto>> {
  @override
  Future<List<AdminReferenceItemDto>> build() async {
    final category = ref.watch(selectedReferenceCategoryProvider);
    final repo = ref.read(adminRepositoryProvider);
    try {
      return await repo.listReferenceData(category.slug);
    } on ApiException catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<AdminReferenceItemDto> createItem(Map<String, dynamic> data) async {
    throw UnimplementedError();
  }

  Future<AdminReferenceItemDto> updateItem(
    String rowId,
    Map<String, dynamic> data,
  ) async {
    throw UnimplementedError();
  }

  Future<void> toggleActive(String rowId, bool currentActive) async {
    await updateItem(rowId, {'active': !currentActive});
  }
}
