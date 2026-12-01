import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/fee_dto.dart';
import '../providers/fee_providers.dart';
import '../fee_feedback.dart';

class FeeDiscountsScreen extends ConsumerStatefulWidget {
  const FeeDiscountsScreen({super.key});

  @override
  ConsumerState<FeeDiscountsScreen> createState() => _FeeDiscountsScreenState();
}

class _FeeDiscountsScreenState extends ConsumerState<FeeDiscountsScreen> {
  String? _selectedDiscountType;

  @override
  Widget build(BuildContext context) {
    final discountsAsync = ref.watch(
      feeDiscountsProvider(
        FeeDiscountFilter(discountType: _selectedDiscountType),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Apply Discount / Waiver',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        onPressed: () => _openApplyDiscountModal(context),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Discounts & Waivers',
            titleUr: 'رعایتیں اور معافی',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(feeDiscountsProvider);
              },
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              label: 'All Types',
                              isSelected: _selectedDiscountType == null,
                              onSelected: () =>
                                  setState(() => _selectedDiscountType = null),
                            ),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                              label: 'Percentage / فیصد',
                              isSelected: _selectedDiscountType == 'percentage',
                              onSelected: () => setState(
                                () => _selectedDiscountType = 'percentage',
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                              label: 'Flat Amount / رقم',
                              isSelected:
                                  _selectedDiscountType == 'flat_amount',
                              onSelected: () => setState(
                                () => _selectedDiscountType = 'flat_amount',
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                              label: 'Full Waiver / مکمل معافی',
                              isSelected:
                                  _selectedDiscountType == 'full_waiver',
                              onSelected: () => setState(
                                () => _selectedDiscountType = 'full_waiver',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  discountsAsync.when(
                    loading: () => const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (err, _) => SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: AppColors.error,
                                size: 48,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                FeeFeedback.load(err).subtitle,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    ref.invalidate(feeDiscountsProvider),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    data: (discounts) {
                      if (discounts.isEmpty) {
                        return SliverFillRemaining(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: const BoxDecoration(
                                      color: AppColors.surfaceSunken,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.local_offer_outlined,
                                      size: 48,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No Active Discounts or Waivers',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'کوئی رعایت یا معافی کا ریکارڈ موجود نہیں ہے',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        _openApplyDiscountModal(context),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Apply First Discount'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final disc = discounts[index];
                            return _buildDiscountCard(context, disc);
                          }, childCount: discounts.length),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      backgroundColor: AppColors.surfaceDefault,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.textInverse : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 12,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.borderDefault,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildDiscountCard(BuildContext context, FeeDiscountDto disc) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            disc.studentName.isNotEmpty
                                ? disc.studentName
                                : 'Student Discount',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            disc.typeLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (disc.reason.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        disc.reason,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: AppColors.borderDefault),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Savings: ${disc.typeLabel}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        if (disc.appliedByName.isNotEmpty)
                          Text(
                            'Applied by: ${disc.appliedByName}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openApplyDiscountModal(BuildContext context) {}
}

class _ApplyDiscountSheet extends ConsumerStatefulWidget {
  const _ApplyDiscountSheet();

  @override
  ConsumerState<_ApplyDiscountSheet> createState() =>
      _ApplyDiscountSheetState();
}

class _ApplyDiscountSheetState extends ConsumerState<_ApplyDiscountSheet> {
  final _formKey = GlobalKey<FormState>();

  StudentDto? _selectedStudent;
  FeeDueRecordDto? _selectedDueRecord;
  String _discountType = 'flat_amount';
  final TextEditingController _valController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  bool _isSubmitting = false;

  final List<String> _quickReasons = [
    'Sibling Concession / بھائی بہن کی رعایت',
    'Financial Hardship / ناداری و غربت',
    'Merit Scholarship / تعلیمی وظیفہ',
    'Staff Child / عملے کا بچہ',
    'Special Madrasa Waiver / خصوصی معافی',
  ];

  @override
  void dispose() {
    _valController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(feeStudentsListProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Apply Discount or Waiver / رعایت یا معافی کی درخواست',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  studentsAsync.when(
                    data: (students) {
                      return DropdownButtonFormField<StudentDto>(
                        initialValue: _selectedStudent,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Select Student *',
                          border: OutlineInputBorder(),
                        ),
                        items: students.map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text(
                              '${s.fullName} (${s.localStudentCode.isNotEmpty ? s.localStudentCode : "No Code"})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() {
                          _selectedStudent = val;
                          _selectedDueRecord = null;
                        }),
                      );
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (e, s) => const Text('Could not load students'),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedStudent != null) ...[
                    _buildDueRecordSelector(),
                    const SizedBox(height: 14),
                  ],

                  DropdownButtonFormField<String>(
                    initialValue: _discountType,
                    decoration: const InputDecoration(
                      labelText: 'Discount Type / رعایت کی قسم *',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'flat_amount',
                        child: Text('Flat Amount (PKR) / رقم کی صورت میں'),
                      ),
                      DropdownMenuItem(
                        value: 'percentage',
                        child: Text('Percentage (%) / فیصد'),
                      ),
                      DropdownMenuItem(
                        value: 'full_waiver',
                        child: Text('Full Waiver (100%) / مکمل معافی'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _discountType = val);
                    },
                  ),
                  const SizedBox(height: 14),

                  if (_discountType != 'full_waiver') ...[
                    TextFormField(
                      controller: _valController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _discountType == 'percentage'
                            ? 'Percentage (%) *'
                            : 'Amount (PKR) *',
                        prefixText: _discountType == 'flat_amount'
                            ? 'PKR '
                            : null,
                        suffixText: _discountType == 'percentage' ? '%' : null,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Required';
                        }
                        final n = double.tryParse(v);
                        if (n == null || n <= 0) return 'Invalid';
                        if (_discountType == 'percentage' && n > 100) {
                          return 'Max 100%';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                  ],

                  const Text(
                    'Quick Reasons / منتخب وجوہات:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _quickReasons.map((r) {
                      return ActionChip(
                        label: Text(r, style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.surfaceSunken,
                        onPressed: () {
                          setState(() => _reasonController.text = r);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _reasonController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Reason for Discount / Waiver *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Reason is required'
                        : null,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitDiscount,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Apply Discount'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDueRecordSelector() {
    final duesAsync = ref.watch(
      feeDueRecordsProvider(FeeDueFilter(studentId: _selectedStudent!.id)),
    );
    return duesAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text(
        FeeFeedback.load(e).subtitle,
        style: const TextStyle(color: AppColors.error, fontSize: 12),
      ),
      data: (dues) {
        final open = dues
            .where((d) => d.status != 'paid' && d.status != 'waived')
            .toList();
        if (open.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'No outstanding fee dues for this student to discount.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          );
        }

        final validSelected =
            _selectedDueRecord != null &&
            open.any((d) => d.id == _selectedDueRecord!.id);
        return DropdownButtonFormField<FeeDueRecordDto>(
          initialValue: validSelected ? _selectedDueRecord : null,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Apply to Fee Due *',
            border: OutlineInputBorder(),
          ),
          items: open.map((d) {
            final label = d.feeStructureName.isNotEmpty
                ? d.feeStructureName
                : 'Fee Due';
            return DropdownMenuItem(
              value: d,
              child: Text(
                '$label · Balance PKR ${d.balanceDuePkr.toStringAsFixed(0)}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedDueRecord = val),
        );
      },
    );
  }

  Future<void> _submitDiscount() async {}
}
