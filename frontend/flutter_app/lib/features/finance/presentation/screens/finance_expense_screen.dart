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
import '../../../../shared/widgets/form_pickers.dart';

class FinanceExpenseScreen extends ConsumerStatefulWidget {
  const FinanceExpenseScreen({super.key});

  @override
  ConsumerState<FinanceExpenseScreen> createState() =>
      _FinanceExpenseScreenState();
}

class _FinanceExpenseScreenState extends ConsumerState<FinanceExpenseScreen> {
  String? _selectedCategoryId;
  String? _selectedTrack;
  String? _selectedStatus;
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

    final filter = FinanceExpenseFilter(
      categoryId: _selectedCategoryId,
      search: _searchQuery.isEmpty ? null : _searchQuery,
      status: _selectedStatus,
      trackType: _selectedTrack,
    );

    final expenseListAsync = ref.watch(financeExpenseListProvider(filter));
    final categoriesAsync = ref.watch(financeCategoriesProvider('EXPENSE'));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantFinanceDashboard,
            titleEn: 'Expense Records',
            titleUr: 'اخراجات کا ریکارڈ',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(financeExpenseListProvider);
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
                            final saved = await AddExpenseSheet.show(context);
                            if (saved == true) {
                              ref.invalidate(financeExpenseListProvider);
                            }
                          },
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          label: const Text(
                            'Add New Expense',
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
                                'Search description, reference, or approver…',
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

                  Expanded(
                    child: expenseListAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(
                        child: AppErrorState(
                          title: 'Could not load expense records',
                          subtitle: FinanceFeedback.load(e).subtitle,
                          onRetry: () =>
                              ref.invalidate(financeExpenseListProvider),
                        ),
                      ),
                      data: (records) {
                        if (records.isEmpty) {
                          return AppEmptyState(
                            title: 'No Expense Records',
                            subtitle:
                                _searchQuery.isNotEmpty ||
                                    _selectedCategoryId != null
                                ? 'No expense records match your selected filters.'
                                : 'Record your first expense entry to start tracking institutional expenditures.',
                            icon: Icons.money_off_outlined,
                            actionLabel:
                                _searchQuery.isNotEmpty ||
                                    _selectedCategoryId != null
                                ? 'Clear Filters'
                                : '+ Add Expense',
                            onAction: () {
                              if (_searchQuery.isNotEmpty ||
                                  _selectedCategoryId != null) {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedCategoryId = null;
                                });
                              } else {
                                AddExpenseSheet.show(context);
                              }
                            },
                          );
                        }

                        final totalAmount = records
                            .where((r) => !r.isVoid)
                            .fold<double>(0, (sum, r) => sum + r.amount);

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
                                        '${records.length} expense records',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'Total: PKR ${totalAmount.toStringAsFixed(0)}',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.error,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final record = records[index - 1];
                            return _ExpenseCard(
                              record: record,
                              onTap: () => _showExpenseDetail(context, record),
                              onVoid: () async {
                                final voided =
                                    await FinanceRecordVoidDialog.show(
                                      context,
                                      recordId: record.id,
                                      recordType: 'EXPENSE',
                                      amount: record.amount,
                                      categoryName: record.categoryName,
                                      recordedDate: record.recordedDate,
                                      paymentMethod: record.paymentMethod,
                                      description: record.description,
                                      createdBy: record.createdByName ?? '',
                                    );
                                if (voided == true) {
                                  ref.invalidate(financeExpenseListProvider);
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

  void _showExpenseDetail(
    BuildContext context,
    FinanceExpenseRecordDto record,
  ) {}
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.record,
    required this.onTap,
    required this.onVoid,
  });

  final FinanceExpenseRecordDto record;
  final VoidCallback onTap;
  final VoidCallback onVoid;

  @override
  Widget build(BuildContext context) {
    return FinanceRecordCard(
      amount: record.amount,
      isIncome: false,
      categoryName: record.categoryName,
      description: record.description,
      date: record.spentOnDate ?? record.recordedDate,
      paymentMethod: record.paymentMethod,
      referenceNumber: record.referenceNumber,
      personLabel: 'Approved By',
      personName: record.approvedByName,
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
