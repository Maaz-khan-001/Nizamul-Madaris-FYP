import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../../../providers/platform_providers.dart';
import '../../data/models/finance_dto.dart';
import '../providers/finance_providers.dart';
import '../finance_feedback.dart';
import '../widgets/finance_record_card.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/form_pickers.dart';

class FinanceIncomeScreen extends ConsumerStatefulWidget {
  const FinanceIncomeScreen({super.key});

  @override
  ConsumerState<FinanceIncomeScreen> createState() =>
      _FinanceIncomeScreenState();
}

class _FinanceIncomeScreenState extends ConsumerState<FinanceIncomeScreen> {
  String? _selectedCategoryId;
  String? _selectedTrack;
  String? _selectedStatus;
  String _period = 'this_month';
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHybrid = ref.watch(rbacProvider).isHybridTenant;

    final filter = FinanceIncomeFilter(
      categoryId: _selectedCategoryId,
      search: _searchQuery.isEmpty ? null : _searchQuery,
      status: _selectedStatus,
      trackType: _selectedTrack,

      source: 'manual',
    );

    final incomeListAsync = ref.watch(financeIncomeListProvider(filter));
    final categoriesAsync = ref.watch(financeCategoriesProvider('INCOME'));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantFinanceDashboard,
            titleEn: 'Income Records',
            titleUr: 'آمدنی کا ریکارڈ',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(financeIncomeListProvider);
              },
              child: Column(
                children: [
                  Container(
                    color: AppColors.surfaceDefault,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s4,
                      AppSpacing.s2,
                      AppSpacing.s4,
                      AppSpacing.s3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final saved = await AddIncomeSheet.show(context);
                            if (saved == true) {
                              ref.invalidate(financeIncomeListProvider);
                            }
                          },
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          label: const Text(
                            'Add New Income',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textInverse,
                            minimumSize: const Size.fromHeight(44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            elevation: 1,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s3),

                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText:
                                'Search description, reference, or recipient…',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: AppColors.surfaceSunken,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 0,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (val) =>
                              setState(() => _searchQuery = val.trim()),
                          onSubmitted: (val) =>
                              setState(() => _searchQuery = val.trim()),
                        ),
                        const SizedBox(height: AppSpacing.s2),

                        if (isHybrid)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: 'All Tracks · تمام',
                                  isSelected: _selectedTrack == null,
                                  onTap: () =>
                                      setState(() => _selectedTrack = null),
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                _FilterChip(
                                  label: 'Madrasa · مدرسہ',
                                  isSelected: _selectedTrack == 'madrasa',
                                  onTap: () => setState(
                                    () => _selectedTrack =
                                        _selectedTrack == 'madrasa'
                                        ? null
                                        : 'madrasa',
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                _FilterChip(
                                  label: 'School · اسکول',
                                  isSelected: _selectedTrack == 'school',
                                  onTap: () => setState(
                                    () => _selectedTrack =
                                        _selectedTrack == 'school'
                                        ? null
                                        : 'school',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.s2),

                        categoriesAsync.when(
                          loading: () => const SizedBox(height: 32),
                          error: (_, _) => const SizedBox.shrink(),
                          data: (categories) => SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: 'All Categories',
                                  isSelected: _selectedCategoryId == null,
                                  onTap: () => setState(
                                    () => _selectedCategoryId = null,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                ...categories.map(
                                  (c) => Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppSpacing.s2,
                                    ),
                                    child: _FilterChip(
                                      label: c.name,
                                      isSelected: _selectedCategoryId == c.id,
                                      onTap: () => setState(() {
                                        _selectedCategoryId =
                                            _selectedCategoryId == c.id
                                            ? null
                                            : c.id;
                                      }),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.borderDefault),

                  _IncomeSummarySection(
                    period: _period,
                    track: _selectedTrack,
                    onPeriodChanged: (p) => setState(() => _period = p),
                  ),
                  const Divider(height: 1, color: AppColors.borderDefault),

                  Expanded(
                    child: incomeListAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(
                        child: AppErrorState(
                          title: 'Could not load income records',
                          subtitle: FinanceFeedback.load(e).subtitle,
                          onRetry: () =>
                              ref.invalidate(financeIncomeListProvider),
                        ),
                      ),
                      data: (records) {
                        if (records.isEmpty) {
                          return AppEmptyState(
                            title: 'No Income Records',
                            subtitle:
                                _searchQuery.isNotEmpty ||
                                    _selectedCategoryId != null
                                ? 'No income records match your selected filters.'
                                : 'Record your first income entry to start tracking institutional finances.',
                            icon: Icons.payments_outlined,
                            actionLabel:
                                _searchQuery.isNotEmpty ||
                                    _selectedCategoryId != null
                                ? 'Clear Filters'
                                : '+ Add Income',
                            onAction: () {
                              if (_searchQuery.isNotEmpty ||
                                  _selectedCategoryId != null) {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedCategoryId = null;
                                });
                              } else {
                                AddIncomeSheet.show(context);
                              }
                            },
                          );
                        }

                        final totalAmount = records.fold<double>(
                          0,
                          (sum, r) => sum + r.amount,
                        );

                        return ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          itemCount: records.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.s3,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSunken,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: AppSpacing.s3,
                                    runSpacing: AppSpacing.s1,
                                    children: [
                                      Text(
                                        '${records.length} records',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'Total: PKR ${totalAmount.toStringAsFixed(0)}',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final record = records[index - 1];
                            return _IncomeCard(
                              record: record,
                              onTap: () => _showIncomeDetail(context, record),
                              onVoid: () async {
                                final voided =
                                    await FinanceRecordVoidDialog.show(
                                      context,
                                      recordId: record.id,
                                      recordType: 'INCOME',
                                      amount: record.amount,
                                      categoryName: record.categoryName,
                                      recordedDate: record.recordedDate,
                                      paymentMethod: record.paymentMethod,
                                      description: record.description,
                                      createdBy: record.createdByName ?? '',
                                    );
                                if (voided == true) {
                                  ref.invalidate(financeIncomeListProvider);
                                }
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showIncomeDetail(BuildContext context, FinanceIncomeRecordDto record) {}
}

class _IncomeCard extends StatelessWidget {
  const _IncomeCard({
    required this.record,
    required this.onTap,
    required this.onVoid,
  });

  final FinanceIncomeRecordDto record;
  final VoidCallback onTap;
  final VoidCallback onVoid;

  @override
  Widget build(BuildContext context) {
    return FinanceRecordCard(
      amount: record.amount,
      isIncome: true,
      categoryName: record.categoryName,
      description: record.description,
      date: record.dateReceived ?? record.recordedDate,
      paymentMethod: record.paymentMethod,
      referenceNumber: record.referenceNumber,
      personLabel: 'Donor',
      personName: record.donorName,
      isVoid: record.isVoid,
      trackType: record.trackType,
      onTap: onTap,
      onVoid: onVoid,
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      label: label,
      selected: isSelected,
      onSelected: onTap,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelWidget = Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        );
        final valueWidget = Text(
          value,
          textAlign: constraints.maxWidth < 340
              ? TextAlign.left
              : TextAlign.right,
          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
        );
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: constraints.maxWidth < 340
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelWidget,
                    const SizedBox(height: 2),
                    valueWidget,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelWidget,
                    const SizedBox(width: 12),
                    Expanded(child: valueWidget),
                  ],
                ),
        );
      },
    );
  }
}

class _IncomeSummarySection extends ConsumerWidget {
  const _IncomeSummarySection({
    required this.period,
    required this.track,
    required this.onPeriodChanged,
  });

  final String period;
  final String? track;
  final ValueChanged<String> onPeriodChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(
      financeIncomeSummaryProvider(
        FinanceDashboardQuery(period: period, trackType: track),
      ),
    );
    return Container(
      color: AppColors.surfaceDefault,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s4,
        AppSpacing.s3,
        AppSpacing.s4,
        AppSpacing.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinancePeriodPicker(value: period, onChanged: onPeriodChanged),
          const SizedBox(height: AppSpacing.s3),
          summary.when(
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (e, _) => Text(
              FinanceFeedback.load(e).subtitle,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
            data: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${AppStrings.financeIncomeByCategory.en} · ${AppStrings.financeIncomeByCategory.ur}',
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      'PKR ${data.total.toStringAsFixed(0)}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s2),
                if (data.items.isEmpty)
                  Text(
                    '—',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final item in data.items)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s1,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.categoryName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption,
                                  ),
                                ),
                                Text(
                                  '${item.count} ${AppStrings.financeEntries.en} · '
                                  'PKR ${item.total.toStringAsFixed(0)}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  '${AppStrings.financeFeeIncomeNote.en} · ${AppStrings.financeFeeIncomeNote.ur}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
