import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/admin_reference_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_reference_providers.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class PlatformReferenceDataScreen extends ConsumerStatefulWidget {
  const PlatformReferenceDataScreen({super.key});

  @override
  ConsumerState<PlatformReferenceDataScreen> createState() =>
      _PlatformReferenceDataScreenState();
}

class _PlatformReferenceDataScreenState
    extends ConsumerState<PlatformReferenceDataScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final selectedCategory = ref.watch(selectedReferenceCategoryProvider);
    final itemsAsync = ref.watch(adminReferenceDataProvider);

    if (!access.canManageReferenceData) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'Reference Data Restricted',
          subtitle:
              'Platform reference data management is restricted strictly to Super Administrators.',
          icon: Icons.lock_outline,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.s8),
        children: [
          AdminPageHeader(
            title: 'Platform Reference Data',
            urduTitle: 'پلیٹ فارم ریفرنس ڈیٹا',
            breadcrumb: 'Dashboard > Platform > Reference Data',
            trailing: AppOutlineButton(
              label: 'Refresh',
              isSmall: true,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              onPressed: () => ref.invalidate(adminReferenceDataProvider),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 960;

                final categoryNav = Container(
                  width: isWide ? 260 : double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDefault,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.borderDefault),
                    boxShadow: AppElevation.restingCard,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.s2),
                        child: Text(
                          'DATA CATEGORIES',
                          style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      ...ReferenceCategoryType.values.map((cat) {
                        final isSelected = cat == selectedCategory;
                        return InkWell(
                          onTap: () {
                            ref
                                .read(
                                  selectedReferenceCategoryProvider.notifier,
                                )
                                .select(cat);
                            _searchCtrl.clear();
                          },
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s3,
                              vertical: AppSpacing.s2,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primarySubtle
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getCategoryIcon(cat),
                                  size: 18,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                Expanded(
                                  child: Text(
                                    cat.title,
                                    style: AppTypography.bodySmall.copyWith(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.textPrimary,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );

                final contentArea = AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedCategory.title,
                                  style: AppTypography.h4,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  selectedCategory.description,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppPrimaryButton(
                            label: '+ Add Value',
                            isSmall: true,
                            onPressed: () => _openItemDrawer(
                              context,
                              category: selectedCategory,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      AppTextField(
                        label: 'Filter values',
                        hint: 'Search by code, title, or name...',
                        controller: _searchCtrl,
                        leadingIcon: const Icon(Icons.search_rounded, size: 20),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      itemsAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.s8,
                          ),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        error: (err, _) => AppErrorState(
                          title: AdminFeedback.load(
                            err,
                            resourceEn: 'reference data',
                            resourceUr: 'حوالہ جاتی ڈیٹا',
                          ).title,
                          subtitle: AdminFeedback.load(
                            err,
                            resourceEn: 'reference data',
                            resourceUr: 'حوالہ جاتی ڈیٹا',
                          ).subtitle,
                          onRetry: () =>
                              ref.invalidate(adminReferenceDataProvider),
                        ),
                        data: (items) {
                          final query = _searchCtrl.text.trim().toLowerCase();
                          final filtered = items.where((item) {
                            if (query.isEmpty) return true;
                            return item.code.toLowerCase().contains(query) ||
                                item.title.toLowerCase().contains(query) ||
                                (item.nameUr?.toLowerCase().contains(query) ??
                                    false) ||
                                (item.city?.toLowerCase().contains(query) ??
                                    false) ||
                                (item.district?.toLowerCase().contains(query) ??
                                    false);
                          }).toList();

                          if (filtered.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.s6,
                              ),
                              child: AppEmptyState(
                                title: 'No Values Found',
                                subtitle:
                                    'No reference values in this category match your search.',
                                icon: Icons.folder_open_outlined,
                              ),
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s3,
                                  vertical: AppSpacing.s2,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceSunken,
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.borderDefault,
                                    ),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    SizedBox(
                                      width: 100,
                                      child: _RefHeaderCell('CODE'),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: _RefHeaderCell('NAME / TITLE'),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: _RefHeaderCell('ATTRIBUTES'),
                                    ),
                                    SizedBox(
                                      width: 90,
                                      child: _RefHeaderCell('STATUS'),
                                    ),
                                    SizedBox(
                                      width: 80,
                                      child: _RefHeaderCell('ACTIONS'),
                                    ),
                                  ],
                                ),
                              ),

                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) => const Divider(
                                  height: 1,
                                  color: AppColors.borderDefault,
                                ),
                                itemBuilder: (context, index) {
                                  final item = filtered[index];
                                  return _ReferenceTableRow(
                                    item: item,
                                    category: selectedCategory,
                                    onEdit: () => _openItemDrawer(
                                      context,
                                      category: selectedCategory,
                                      item: item,
                                    ),
                                    onToggleActive: () => _promptToggleActive(
                                      context,
                                      item: item,
                                      category: selectedCategory,
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      categoryNav,
                      const SizedBox(width: AppSpacing.s4),
                      Expanded(child: contentArea),
                    ],
                  );
                }

                return Column(
                  children: [
                    categoryNav,
                    const SizedBox(height: AppSpacing.s4),
                    contentArea,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(ReferenceCategoryType type) {
    switch (type) {
      case ReferenceCategoryType.madrasaCategories:
        return Icons.category_outlined;
      case ReferenceCategoryType.darjaLevels:
        return Icons.stairs_outlined;
      case ReferenceCategoryType.gradeBands:
        return Icons.grade_outlined;
      case ReferenceCategoryType.maslak:
        return Icons.account_balance_outlined;
      case ReferenceCategoryType.locations:
        return Icons.location_on_outlined;
      case ReferenceCategoryType.subjects:
        return Icons.menu_book_outlined;
      case ReferenceCategoryType.programmes:
        return Icons.school_outlined;
    }
  }

  Future<void> _openItemDrawer(
    BuildContext context, {
    required ReferenceCategoryType category,
    AdminReferenceItemDto? item,
  }) async {}

  Future<void> _promptToggleActive(
    BuildContext context, {
    required AdminReferenceItemDto item,
    required ReferenceCategoryType category,
  }) async {}
}

class _ReferenceTableRow extends StatelessWidget {
  const _ReferenceTableRow({
    required this.item,
    required this.category,
    required this.onEdit,
    required this.onToggleActive,
  });

  final AdminReferenceItemDto item;
  final ReferenceCategoryType category;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              item.code,
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: item.active
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                if (item.nameUr != null && item.nameUr!.isNotEmpty)
                  Text(
                    item.nameUr!,
                    style: AppTypography.adminUrdu(
                      AppTypography.caption,
                    ).copyWith(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              _buildAttributes(),
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),

          SizedBox(
            width: 90,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: item.active
                    ? AppColors.successSubtle
                    : AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                item.active ? 'ACTIVE' : 'RETIRED',
                style: AppTypography.caption.copyWith(
                  color: item.active
                      ? AppColors.success
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          SizedBox(
            width: 96,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  tooltip: 'Edit Item',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: Icon(
                    item.active
                        ? Icons.archive_outlined
                        : Icons.unarchive_outlined,
                    size: 18,
                    color: item.active ? AppColors.warning : AppColors.success,
                  ),
                  tooltip: item.active ? 'Retire Value' : 'Restore Value',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  onPressed: onToggleActive,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _buildAttributes() {
    return '';
  }
}

class _RefHeaderCell extends StatelessWidget {
  const _RefHeaderCell(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.caption.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}
