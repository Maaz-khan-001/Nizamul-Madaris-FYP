import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/providers/tenant_notifier.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/fee_dto.dart';
import '../providers/fee_providers.dart';
import '../widgets/fee_track_selector.dart';

class FeeStructuresScreen extends ConsumerStatefulWidget {
  const FeeStructuresScreen({super.key});

  @override
  ConsumerState<FeeStructuresScreen> createState() =>
      _FeeStructuresScreenState();
}

class _FeeStructuresScreenState extends ConsumerState<FeeStructuresScreen> {
  String _search = '';
  String? _selectedType;
  String _selectedStatus = 'active';

  @override
  Widget build(BuildContext context) {
    final filter = FeeStructureFilter(
      search: _search.isEmpty ? null : _search,
      feeType: _selectedType,
      status: _selectedStatus == 'all' ? null : _selectedStatus,
    );
    final structuresAsync = ref.watch(feeStructuresProvider(filter));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      floatingActionButton: MediaQuery.sizeOf(context).width < 400
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              tooltip: 'Add Fee Structure',
              onPressed: () => _openAddEditModal(context),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Add Fee Structure',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () => _openAddEditModal(context),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Fee Structures',
            titleUr: 'فیس کا ڈھانچہ',
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxContentWidth,
                ),
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(feeStructuresProvider);
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                onChanged: (val) =>
                                    setState(() => _search = val.trim()),
                                decoration: InputDecoration(
                                  hintText: 'Search fee structure by name...',
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 20,
                                  ),
                                  filled: true,
                                  fillColor: AppColors.surfaceDefault,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.borderDefault,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.borderDefault,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _buildFilterChip(
                                      label: 'All Types',
                                      isSelected: _selectedType == null,
                                      onSelected: () =>
                                          setState(() => _selectedType = null),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildFilterChip(
                                      label: 'Monthly Tuition',
                                      isSelected:
                                          _selectedType == 'monthly_tuition',
                                      onSelected: () => setState(
                                        () => _selectedType = 'monthly_tuition',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildFilterChip(
                                      label: 'Admission',
                                      isSelected: _selectedType == 'admission',
                                      onSelected: () => setState(
                                        () => _selectedType = 'admission',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildFilterChip(
                                      label: 'Hostel',
                                      isSelected: _selectedType == 'hostel',
                                      onSelected: () => setState(
                                        () => _selectedType = 'hostel',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildFilterChip(
                                      label: 'Examination',
                                      isSelected:
                                          _selectedType == 'examination',
                                      onSelected: () => setState(
                                        () => _selectedType = 'examination',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildFilterChip(
                                      label: 'Transport',
                                      isSelected: _selectedType == 'transport',
                                      onSelected: () => setState(
                                        () => _selectedType = 'transport',
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    Container(
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSunken,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          _buildStatusTab('Active', 'active'),
                                          _buildStatusTab(
                                            'Archived',
                                            'archived',
                                          ),
                                          _buildStatusTab('All', 'all'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      structuresAsync.when(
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
                                    'Failed to load fee structures',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        ref.invalidate(feeStructuresProvider),
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        data: (structures) {
                          if (structures.isEmpty) {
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
                                          Icons.credit_card_outlined,
                                          size: 48,
                                          color: AppColors.textTertiary,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'No Fee Structures Found',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'کوئی فیس کا ڈھانچہ موجود نہیں ہے',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            _openAddEditModal(context),
                                        icon: const Icon(Icons.add),
                                        label: const Text(
                                          'Define Fee Structure',
                                        ),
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
                                final struct = structures[index];
                                return _buildStructureCard(context, struct);
                              }, childCount: structures.length),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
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

  Widget _buildStatusTab(String label, String value) {
    final isSelected = _selectedStatus == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedStatus = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildStructureCard(BuildContext context, FeeStructureDto struct) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _viewStructureDetails(context, struct),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: struct.isActive
                      ? AppColors.primary
                      : AppColors.disabledText,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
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
                              struct.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (struct.nameUr.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                struct.nameUr,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _typeBadge(struct.primaryFeeType),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: struct.isActive
                                        ? AppColors.success.withValues(
                                            alpha: 0.12,
                                          )
                                        : AppColors.disabledBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    struct.isActive ? 'Active' : 'Archived',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: struct.isActive
                                          ? AppColors.success
                                          : AppColors.disabledText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          size: 18,
                          color: AppColors.textTertiary,
                        ),
                        onSelected: (val) {
                          if (val == 'edit') {
                            _openAddEditModal(context, structure: struct);
                          } else if (val == 'archive') {
                            _toggleArchiveStructure(struct);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit Structure'),
                          ),
                          PopupMenuItem(
                            value: 'archive',
                            child: Text(
                              struct.isActive
                                  ? 'Archive Structure'
                                  : 'Re-activate Structure',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                  const Divider(height: 1, color: AppColors.borderDefault),
                  const SizedBox(height: 10),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final fields = [
                        _metaField(
                          'AMOUNT',
                          'PKR ${struct.totalAmountPkr.toStringAsFixed(0)}',
                        ),
                        _metaField('FREQUENCY', struct.frequencyLabel),
                        _metaField(
                          'APPLICABILITY',
                          struct.darjaName ??
                              struct.schoolClassName ??
                              'All Programmes',
                        ),
                      ];

                      if (constraints.maxWidth < 360) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: fields[0]),
                                Expanded(child: fields[1]),
                              ],
                            ),
                            const SizedBox(height: 12),
                            fields[2],
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final field in fields) Expanded(child: field),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _metaField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _viewStructureDetails(BuildContext context, FeeStructureDto struct) {}

  Future<void> _toggleArchiveStructure(FeeStructureDto struct) async {}

  void _openAddEditModal(BuildContext context, {FeeStructureDto? structure}) {}
}

class _AddEditFeeStructureSheet extends ConsumerStatefulWidget {
  const _AddEditFeeStructureSheet() : structure = null;

  final FeeStructureDto? structure;

  @override
  ConsumerState<_AddEditFeeStructureSheet> createState() =>
      _AddEditFeeStructureSheetState();
}

class _AddEditFeeStructureSheetState
    extends ConsumerState<_AddEditFeeStructureSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _descController;
  late TextEditingController _amountController;
  late TextEditingController _lateFeeAmtController;
  late TextEditingController _graceDaysController;

  String _feeType = 'monthly_tuition';
  String _frequency = 'monthly';
  String _lateFeeType = 'none';
  String _applicabilityScope = 'all';
  String _track = 'madrasa';
  String? _selectedProgrammeId;
  String? _selectedDarjaId;
  String? _selectedSchoolClassId;
  String? _selectedSchoolSectionId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final s = widget.structure;
    final item = s?.items.isNotEmpty == true ? s!.items.first : null;

    _descController = TextEditingController(text: s?.description ?? '');
    _amountController = TextEditingController(
      text: item?.amountPkr.toStringAsFixed(0) ?? '',
    );
    _lateFeeAmtController = TextEditingController(
      text: item?.lateFeeValue.toStringAsFixed(0) ?? '',
    );
    _graceDaysController = TextEditingController(
      text: item?.lateFeeGraceDays.toString() ?? '5',
    );

    if (item != null) {
      _feeType = item.feeType;
      _frequency = item.frequency;
      _lateFeeType = item.lateFeeType;
    }
    _selectedProgrammeId = s?.programmeId;
    _selectedDarjaId = s?.darjaId;
    _selectedSchoolClassId = s?.schoolClassId;
    _selectedSchoolSectionId = s?.schoolSectionId;
    _track = s?.trackType == 'school' ? 'school' : 'madrasa';
    if (_selectedProgrammeId != null || _selectedSchoolClassId != null) {
      _applicabilityScope = 'standard';
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    _lateFeeAmtController.dispose();
    _graceDaysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final darjaListAsync = ref.watch(feeDarjaLevelsProvider);
    final programmesAsync = ref.watch(feeProgrammesProvider);
    final schoolClassesAsync = ref.watch(schoolClassListProvider);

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
                  Text(
                    widget.structure != null
                        ? 'Edit Fee Structure / فیس ڈھانچہ میں ترمیم'
                        : 'Add Fee Structure / نیا فیس ڈھانچہ',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    '1. BASIC INFO',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    initialValue: _feeType,
                    decoration: const InputDecoration(
                      labelText: 'Fee Type / فیس کی قسم *',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'monthly_tuition',
                        child: Text('Monthly Tuition Fee / ماہانہ فیس'),
                      ),
                      DropdownMenuItem(
                        value: 'admission',
                        child: Text('Admission Fee / داخلہ فیس'),
                      ),
                      DropdownMenuItem(
                        value: 'hostel',
                        child: Text('Hostel Fee / ہاسٹل فیس'),
                      ),
                      DropdownMenuItem(
                        value: 'examination',
                        child: Text('Examination Fee / امتحانی فیس'),
                      ),
                      DropdownMenuItem(
                        value: 'transport',
                        child: Text('Transport Fee / ٹرانسپورٹ فیس'),
                      ),
                      DropdownMenuItem(
                        value: 'custom',
                        child: Text('Custom Fee / دیگر فیس'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _feeType = val;
                          if (val == 'admission') _frequency = 'one_time';
                          if (val == 'monthly_tuition') _frequency = 'monthly';
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    '2. AMOUNT & FREQUENCY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Amount (PKR) *',
                            prefixText: 'PKR ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Amount is required';
                            }
                            final n = double.tryParse(v);
                            if (n == null || n <= 0) return 'Invalid amount';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _frequency,
                          decoration: const InputDecoration(
                            labelText: 'Frequency *',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'one_time',
                              child: Text('One-time'),
                            ),
                            DropdownMenuItem(
                              value: 'monthly',
                              child: Text('Monthly'),
                            ),
                            DropdownMenuItem(
                              value: 'per_term',
                              child: Text('Per Term'),
                            ),
                            DropdownMenuItem(
                              value: 'annual',
                              child: Text('Annual'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _frequency = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    '3. APPLICABILITY (OPTIONAL)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  FeeTrackSelector(
                    visibleOverride:
                        ref
                                .watch(tenantProfileProvider)
                                .asData
                                ?.value
                                ?.isHybrid ==
                            true ||
                        ref
                                .watch(tenantProfileProvider)
                                .asData
                                ?.value
                                ?.schoolFeeEnabled ==
                            true,
                    value: _track,
                    onChanged: (track) => setState(() {
                      _track = track;
                      _applicabilityScope = 'standard';
                      _selectedProgrammeId = null;
                      _selectedDarjaId = null;
                      _selectedSchoolClassId = null;
                      _selectedSchoolSectionId = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                  if (_track == 'school')
                    schoolClassesAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) =>
                          const Text('Could not load school classes.'),
                      data: (classes) {
                        final scopes = schoolClassScopes(classes);
                        final selectedKey = _selectedSchoolClassId == null
                            ? null
                            : '${_selectedSchoolClassId!}:${_selectedSchoolSectionId ?? ''}';
                        return DropdownButtonFormField<String>(
                          key: ValueKey(selectedKey),
                          initialValue:
                              scopes.any((item) => item.key == selectedKey)
                              ? selectedKey
                              : null,
                          decoration: const InputDecoration(
                            labelText:
                                'Applicable Class & Section / کلاس اور سیکشن *',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            for (final scope in scopes)
                              DropdownMenuItem(
                                value: scope.key,
                                child: Text(scope.label),
                              ),
                          ],
                          validator: (value) =>
                              value == null ? 'Select a school class.' : null,
                          onChanged: (value) => setState(() {
                            _applicabilityScope = 'standard';
                            final scope = scopes.firstWhere(
                              (item) => item.key == value,
                            );
                            _selectedSchoolClassId = scope.schoolClass.id;
                            _selectedSchoolSectionId = scope.section?.id;
                          }),
                        );
                      },
                    )
                  else
                    programmesAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) => const Text(
                        'Could not load programme applicability options.',
                      ),
                      data: (programmes) {
                        final selectedProgramme = programmes
                            .where((item) => item.id == _selectedProgrammeId)
                            .firstOrNull;
                        final selectedScopeValue =
                            _applicabilityScope == 'standard'
                            ? 'standard:${_selectedProgrammeId ?? ''}'
                            : _applicabilityScope;
                        final validScopeValue =
                            [
                              'all',
                              for (final programme in programmes)
                                'standard:${programme.id}',
                            ].contains(selectedScopeValue)
                            ? selectedScopeValue
                            : 'all';

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<String>(
                              key: ValueKey(validScopeValue),
                              initialValue: validScopeValue,
                              decoration: const InputDecoration(
                                labelText: 'Applicable Programme / پروگرام *',
                                border: OutlineInputBorder(),
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: 'all',
                                  child: Text('All Programmes / تمام پروگرام'),
                                ),
                                ...programmes.map(
                                  (programme) => DropdownMenuItem(
                                    value: 'standard:${programme.id}',
                                    child: Text(
                                      programme.code == 'dars_e_nizami'
                                          ? 'Madrasa'
                                          : programme.name,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _selectedDarjaId = null;
                                  if (value.startsWith('standard:')) {
                                    _applicabilityScope = 'standard';
                                    _selectedProgrammeId = value.substring(
                                      'standard:'.length,
                                    );
                                  } else {
                                    _applicabilityScope = value;
                                    _selectedProgrammeId = null;
                                  }
                                });
                              },
                            ),
                            if (_applicabilityScope == 'standard') ...[
                              const SizedBox(height: 12),
                              darjaListAsync.when(
                                loading: () => const LinearProgressIndicator(),
                                error: (_, _) =>
                                    const Text('Could not load Darja list.'),
                                data: (darjas) {
                                  final scopedDarjas = darjas
                                      .where(
                                        (darja) =>
                                            darja.programmeId ==
                                            selectedProgramme?.id,
                                      )
                                      .toList();
                                  final selectedDarja =
                                      scopedDarjas.any(
                                        (darja) => darja.id == _selectedDarjaId,
                                      )
                                      ? _selectedDarjaId
                                      : null;
                                  return DropdownButtonFormField<String?>(
                                    key: ValueKey(selectedProgramme?.id),
                                    initialValue: selectedDarja,
                                    decoration: InputDecoration(
                                      labelText: selectedProgramme == null
                                          ? 'Applicable Darja / درجہ'
                                          : 'Applicable Darja (optional) / قابل اطلاق درجہ',
                                      border: const OutlineInputBorder(),
                                    ),
                                    items: [
                                      const DropdownMenuItem<String?>(
                                        value: null,
                                        child: Text('All Darjaat / تمام درجات'),
                                      ),
                                      for (final darja in scopedDarjas)
                                        DropdownMenuItem<String?>(
                                          value: darja.id,
                                          child: Text(
                                            '${darja.sortOrder}. ${darja.localizedTitle}',
                                          ),
                                        ),
                                    ],
                                    onChanged: (value) => setState(
                                      () => _selectedDarjaId = value,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  const SizedBox(height: 20),

                  const Text(
                    '4. LATE FEE RULES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _lateFeeType,
                          decoration: const InputDecoration(
                            labelText: 'Late Fee Type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'none',
                              child: Text('None'),
                            ),
                            DropdownMenuItem(
                              value: 'flat',
                              child: Text('Flat (PKR)'),
                            ),
                            DropdownMenuItem(
                              value: 'percentage',
                              child: Text('Percentage (%)'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _lateFeeType = val);
                          },
                        ),
                      ),
                      if (_lateFeeType != 'none') ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _lateFeeAmtController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: _lateFeeType == 'flat'
                                  ? 'Late Fee (PKR)'
                                  : 'Late Fee (%)',
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (_lateFeeType != 'none') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _graceDaysController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Grace Days (After Due Date)',
                        hintText: 'e.g. 5',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),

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
                          onPressed: _isSubmitting ? null : _submitForm,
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
                              : const Text('Save Structure'),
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

  Future<void> _submitForm() async {}
}
