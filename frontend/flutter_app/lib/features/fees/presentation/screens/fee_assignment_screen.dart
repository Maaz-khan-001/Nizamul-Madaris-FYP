import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../../../tenant/presentation/providers/tenant_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/fee_dto.dart';
import '../providers/fee_providers.dart';
import '../widgets/fee_track_selector.dart';

class FeeAssignmentScreen extends ConsumerStatefulWidget {
  const FeeAssignmentScreen({super.key});

  @override
  ConsumerState<FeeAssignmentScreen> createState() =>
      _FeeAssignmentScreenState();
}

class _FeeAssignmentScreenState extends ConsumerState<FeeAssignmentScreen> {
  String _assignmentMode = 'bulk';

  FeeStructureDto? _selectedBulkStructure;
  String _bulkTrack = 'madrasa';
  final Set<String> _selectedScopeKeys = {};
  DateTime _bulkDueDate = DateTime.now().add(const Duration(days: 30));
  final TextEditingController _bulkOverrideController = TextEditingController();
  bool _isBulkSubmitting = false;

  StudentDto? _selectedStudent;
  FeeStructureDto? _selectedIndivStructure;
  DateTime _indivDueDate = DateTime.now().add(const Duration(days: 30));
  final TextEditingController _indivCustomAmtController =
      TextEditingController();
  final TextEditingController _indivReasonController = TextEditingController();
  bool _isIndivSubmitting = false;

  @override
  void dispose() {
    _bulkOverrideController.dispose();
    _indivCustomAmtController.dispose();
    _indivReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final structuresAsync = ref.watch(
      feeStructuresProvider(const FeeStructureFilter(status: 'active')),
    );
    final darjasAsync = ref.watch(feeDarjaLevelsProvider);
    final programmesAsync = ref.watch(feeProgrammesProvider);
    final schoolClassesAsync = ref.watch(schoolClassListProvider);
    final studentsAsync = ref.watch(feeStudentsListProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final showSchoolTrack =
        profile?.isHybrid == true || profile?.schoolFeeEnabled == true;

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Fee Assignment',
            titleUr: 'فیس کی تفویض',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildSegmentButton(
                          label: 'Bulk Assignment · بلک',
                          mode: 'bulk',
                          icon: Icons.groups_outlined,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: _buildSegmentButton(
                          label: 'Individual · انفرادی',
                          mode: 'individual',
                          icon: Icons.person_outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s5),

                  if (_assignmentMode == 'bulk')
                    _buildBulkAssignmentForm(
                      structuresAsync,
                      darjasAsync,
                      programmesAsync,
                      schoolClassesAsync,
                      showSchoolTrack,
                    )
                  else
                    _buildIndividualAssignmentForm(
                      structuresAsync,
                      studentsAsync,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton({
    required String label,
    required String mode,
    required IconData icon,
  }) {
    final isSelected = _assignmentMode == mode;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => setState(() => _assignmentMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s3,
          horizontal: AppSpacing.s2,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderDefault,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? AppColors.textInverse
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.textInverse
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBulkAssignmentForm(
    AsyncValue<List<FeeStructureDto>> structuresAsync,
    AsyncValue<List<DarjaReferenceDto>> darjasAsync,
    AsyncValue<List<ReferenceItemDto>> programmesAsync,
    AsyncValue<List<SchoolClassDto>> schoolClassesAsync,
    bool showSchoolTrack,
  ) {
    final availableScopeKeys = _bulkTrack == 'school'
        ? schoolClassScopes(
            schoolClassesAsync.value ?? const <SchoolClassDto>[],
          ).map((scope) => 'school:${scope.key}').toSet()
        : <String>{
            for (final programme
                in programmesAsync.value ?? const <ReferenceItemDto>[])
              if (programme.code != 'dars_e_nizami')
                'programme:${programme.id}',
            for (final darja
                in darjasAsync.value ?? const <DarjaReferenceDto>[])
              'darja:${darja.id}',
          };
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.groups_outlined, color: AppColors.primary, size: 22),
                SizedBox(width: 8),
                Text(
                  'Bulk Assignment / بلک تفویض',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'منتخب درجات کے تمام فعال طلبہ کو ایک ہی بار میں فیس کا ڈھانچہ تفویض کریں۔',
              textDirection: ui.TextDirection.rtl,
              style: AppTypography.urduBody.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            structuresAsync.when(
              data: (structures) {
                final trackStructures = structures
                    .where(
                      (structure) =>
                          structure.trackType.isEmpty ||
                          structure.trackType == _bulkTrack,
                    )
                    .toList();
                return DropdownButtonFormField<FeeStructureDto>(
                  initialValue: _selectedBulkStructure,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select Fee Structure / فیس کا ڈھانچہ *',
                    border: OutlineInputBorder(),
                  ),
                  items: trackStructures.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(
                        '${s.name} (PKR ${s.totalAmountPkr.toStringAsFixed(0)} · ${s.frequencyLabel})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedBulkStructure = val),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const Text('Could not load fee structures'),
            ),
            const SizedBox(height: 20),

            if (showSchoolTrack) ...[
              FeeTrackSelector(
                visibleOverride: true,
                value: _bulkTrack,
                onChanged: (track) => setState(() {
                  _bulkTrack = track;
                  _selectedScopeKeys.clear();
                  if (_selectedBulkStructure?.trackType != track) {
                    _selectedBulkStructure = null;
                  }
                }),
              ),
              const SizedBox(height: 20),
            ],

            Row(
              children: [
                Expanded(
                  child: Text(
                    _bulkTrack == 'school'
                        ? 'Target Classes / منتخب کلاسیں *'
                        : 'Target Programmes & Darjaat / پروگرام اور درجات *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (availableScopeKeys.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (_selectedScopeKeys.containsAll(
                          availableScopeKeys,
                        )) {
                          _selectedScopeKeys.removeAll(availableScopeKeys);
                        } else {
                          _selectedScopeKeys.addAll(availableScopeKeys);
                        }
                      });
                    },
                    child: Text(
                      _selectedScopeKeys.containsAll(availableScopeKeys)
                          ? 'Deselect All'
                          : 'Select All',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            if (_bulkTrack == 'school')
              schoolClassesAsync.when(
                data: (classes) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: schoolClassScopes(classes).map((scope) {
                    final key = 'school:${scope.key}';
                    final isSel = _selectedScopeKeys.contains(key);
                    return FilterChip(
                      label: Text(scope.label),
                      selected: isSel,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        color: isSel
                            ? AppColors.textInverse
                            : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: isSel
                            ? AppColors.primary
                            : AppColors.borderStrong,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedScopeKeys.add(key);
                          } else {
                            _selectedScopeKeys.remove(key);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, s) => const Text('Could not load class list'),
              )
            else
              _buildMadrasaTargets(darjasAsync, programmesAsync),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickBulkDueDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Due Date / آخری تاریخ *',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today, size: 18),
                      ),
                      child: Text(
                        DateFormat('dd MMM yyyy').format(_bulkDueDate),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _bulkOverrideController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Override Amount (Optional)',
                      hintText: 'Default if empty',
                      prefixText: 'PKR ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            if (_selectedBulkStructure != null &&
                _selectedScopeKeys.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '"${_selectedBulkStructure!.name}" منتخب ${_selectedScopeKeys.length} ${_bulkTrack == 'school' ? 'کلاسوں/سیکشنز' : 'پروگراموں/درجات'} کے تمام فعال طلبہ کو تفویض کیا جائے گا۔\nآخری تاریخ: ${DateFormat("dd MMM yyyy").format(_bulkDueDate)}',
                        textDirection: ui.TextDirection.rtl,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    _isBulkSubmitting ||
                        _selectedBulkStructure == null ||
                        _selectedScopeKeys.isEmpty
                    ? null
                    : _confirmAndSubmitBulk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isBulkSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Generate Due Records',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMadrasaTargets(
    AsyncValue<List<DarjaReferenceDto>> darjasAsync,
    AsyncValue<List<ReferenceItemDto>> programmesAsync,
  ) {
    if (darjasAsync.isLoading || programmesAsync.isLoading) {
      return const LinearProgressIndicator();
    }
    if (darjasAsync.hasError || programmesAsync.hasError) {
      return const Text('Could not load Madrasa programmes and Darjaat.');
    }

    final darjas = darjasAsync.value ?? const <DarjaReferenceDto>[];
    final programmes = (programmesAsync.value ?? const <ReferenceItemDto>[])
        .where((programme) => programme.code != 'dars_e_nizami')
        .toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final programme in programmes)
          _buildTargetChip(
            keyValue: 'programme:${programme.id}',
            label: programme.localizedTitle,
          ),
        for (final darja in darjas)
          _buildTargetChip(
            keyValue: 'darja:${darja.id}',
            label: '${darja.sortOrder}. ${darja.name}',
          ),
      ],
    );
  }

  Widget _buildTargetChip({required String keyValue, required String label}) {
    final selected = _selectedScopeKeys.contains(keyValue);
    return FilterChip(
      label: Text(label),
      selected: selected,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        color: selected ? AppColors.textInverse : AppColors.textSecondary,
      ),
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.borderStrong,
      ),
      onSelected: (value) => setState(() {
        if (value) {
          _selectedScopeKeys.add(keyValue);
        } else {
          _selectedScopeKeys.remove(keyValue);
        }
      }),
    );
  }

  Future<void> _pickBulkDueDate() async {
    final picked = await Future<dynamic>.value();
    if (picked != null) setState(() => _bulkDueDate = picked);
  }

  Future<void> _confirmAndSubmitBulk() async {}

  Widget _buildIndividualAssignmentForm(
    AsyncValue<List<FeeStructureDto>> structuresAsync,
    AsyncValue<List<StudentDto>> studentsAsync,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.person_add_alt_1_outlined,
                  color: AppColors.primary,
                  size: 22,
                ),
                SizedBox(width: 8),
                Text(
                  'Individual Assignment / انفرادی تفویض',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Assign a specific fee structure or customized amount to an individual student.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),

            studentsAsync.when(
              data: (students) {
                return DropdownButtonFormField<StudentDto>(
                  initialValue: _selectedStudent,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select Student / طالب علم منتخب کریں *',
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
                  onChanged: (val) => setState(() => _selectedStudent = val),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const Text('Could not load student list'),
            ),
            const SizedBox(height: 16),

            structuresAsync.when(
              data: (structures) {
                return DropdownButtonFormField<FeeStructureDto>(
                  initialValue: _selectedIndivStructure,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select Fee Structure / فیس کا ڈھانچہ *',
                    border: OutlineInputBorder(),
                  ),
                  items: structures.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(
                        '${s.name} (PKR ${s.totalAmountPkr.toStringAsFixed(0)})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedIndivStructure = val),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const Text('Could not load fee structures'),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _indivCustomAmtController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Custom Amount (Optional)',
                      hintText: 'Override structure amount',
                      prefixText: 'PKR ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _pickIndivDueDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Due Date *',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today, size: 18),
                      ),
                      child: Text(
                        DateFormat('dd MMM yyyy').format(_indivDueDate),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _indivReasonController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Reason for Adjustment (if custom amount) / وجہ',
                hintText: 'e.g. Sibling concession / Special scholarship',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    _isIndivSubmitting ||
                        _selectedStudent == null ||
                        _selectedIndivStructure == null
                    ? null
                    : _submitIndividualAssignment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isIndivSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Assign Fee to Student / فیس تفویض کریں',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickIndivDueDate() async {
    final picked = await Future<dynamic>.value();
    if (picked != null) setState(() => _indivDueDate = picked);
  }

  Future<void> _submitIndividualAssignment() async {}
}
