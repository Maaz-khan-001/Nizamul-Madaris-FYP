import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../shared/widgets/ui/institution_track_selector.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../providers/platform_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/fee_dto.dart';
import '../providers/fee_providers.dart';
import '../fee_feedback.dart';

class FeeCollectionScreen extends ConsumerStatefulWidget {
  const FeeCollectionScreen({super.key, this.initialStudentId});

  final String? initialStudentId;

  @override
  ConsumerState<FeeCollectionScreen> createState() =>
      _FeeCollectionScreenState();
}

class _FeeCollectionScreenState extends ConsumerState<FeeCollectionScreen> {
  StudentDto? _selectedStudent;
  FeeStudentScopeFilter? _selectedScope;
  String _track = 'madrasa';
  final Set<String> _selectedDueRecordIds = {};

  String _paymentMethod = 'cash';
  DateTime _paymentDate = DateTime.now();
  final TextEditingController _amountPaidController = TextEditingController();
  final TextEditingController _refNumberController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _selectedReceivedBy;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialStudentId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _preselectStudent(widget.initialStudentId!);
      });
    }
  }

  Future<void> _preselectStudent(String studentId) async {}

  @override
  void dispose() {
    _amountPaidController.dispose();
    _refNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double _calculateSelectedTotal(List<FeeDueRecordDto> dues) {
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final darjasAsync = ref.watch(feeDarjaLevelsProvider);
    final schoolClassesAsync = ref.watch(schoolClassListProvider);
    final staffAsync = ref.watch(feeStaffListProvider);
    final isHybridTenant = ref.watch(rbacProvider).isHybridTenant;
    final studentsAsync = _selectedScope == null
        ? ref.watch(feeStudentsForTrackProvider(_track))
        : ref.watch(feeStudentsForScopeProvider(_selectedScope!));

    final duesAsync = _selectedStudent != null
        ? ref.watch(
            feeDueRecordsProvider(
              FeeDueFilter(studentId: _selectedStudent!.id),
            ),
          )
        : null;

    final auth = ref.watch(authStateProvider).asData?.value;
    final isTeacher = auth is Authenticated && auth.user.isTeacher;

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TenantSubpageHeader(
            fallbackRoute: isTeacher
                ? Routes.teacherDashboard
                : Routes.tenantDashboard,
            titleEn: 'Fee Collection',
            titleUr: 'فیس وصولی',
            subtitleEn: isTeacher ? 'Teacher / Staff' : null,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStudentSelectorCard(
                    showTrackSelector: isHybridTenant,
                    darjasAsync: darjasAsync,
                    schoolClassesAsync: schoolClassesAsync,
                    studentsAsync: studentsAsync,
                  ),
                  const SizedBox(height: 16),

                  if (_selectedStudent != null) ...[
                    _buildStudentContextCard(_selectedStudent!),
                    const SizedBox(height: 16),

                    if (duesAsync != null)
                      duesAsync.when(
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        error: (err, _) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(FeeFeedback.load(err).subtitle),
                          ),
                        ),
                        data: (dues) => _buildDuesAndPayment(dues, staffAsync),
                      ),
                  ] else ...[
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceSunken,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_search_outlined,
                                size: 48,
                                color: AppColors.textTertiary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Select a student to collect fees',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'براہ کرم فیس وصولی کے لیے طالب علم منتخب کریں',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentSelectorCard({
    required bool showTrackSelector,
    required AsyncValue<List<DarjaReferenceDto>> darjasAsync,
    required AsyncValue<List<SchoolClassDto>> schoolClassesAsync,
    required AsyncValue<List<StudentDto>> studentsAsync,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Darja or Class / درجہ یا کلاس منتخب کریں',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (showTrackSelector) ...[
              InstitutionTrackSelector(
                visibleOverride: true,
                value: _track,
                onChanged: (track) => setState(() {
                  _track = track;
                  _selectedScope = null;
                  _selectedStudent = null;
                  _selectedDueRecordIds.clear();
                }),
              ),
              const SizedBox(height: 12),
            ],
            _buildScopeSelector(darjasAsync, schoolClassesAsync),
            const SizedBox(height: 16),
            const Text(
              'Select Student / طالب علم منتخب کریں',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            studentsAsync.when(
              data: (allStudents) {
                if (allStudents.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'No students are registered in this institution yet. Add a student before collecting fees.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push(Routes.tenantStudentCreate),
                        icon: const Icon(Icons.person_add_alt_1_outlined),
                        label: const Text('Add Student'),
                      ),
                    ],
                  );
                }

                final students = allStudents;

                final dropdownValue = students
                    .where((student) => student.id == _selectedStudent?.id)
                    .firstOrNull;
                return DropdownButtonFormField<StudentDto>(
                  key: ValueKey(
                    '${_selectedScope?.id}:$_track:${dropdownValue?.id}',
                  ),
                  initialValue: dropdownValue,
                  isExpanded: true,
                  decoration: InputDecoration(
                    hintText: 'Search or select student by name / code...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: AppColors.surfaceDefault,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.borderDefault,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  items: students.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(
                        '${s.fullName} · ${s.localStudentCode.isNotEmpty ? s.localStudentCode : "No Code"}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedStudent = val;
                      _selectedDueRecordIds.clear();
                      _amountPaidController.clear();
                    });
                  },
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const Text('Could not load students'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScopeSelector(
    AsyncValue<List<DarjaReferenceDto>> darjasAsync,
    AsyncValue<List<SchoolClassDto>> schoolClassesAsync,
  ) {
    final darjas = darjasAsync.value ?? const <DarjaReferenceDto>[];
    final schoolClasses = schoolClassesAsync.value ?? const <SchoolClassDto>[];

    final bool isLoading =
        (darjasAsync.isLoading && darjas.isEmpty) ||
        (schoolClassesAsync.isLoading &&
            schoolClasses.isEmpty &&
            !darjasAsync.hasValue);

    if (isLoading) {
      return const LinearProgressIndicator();
    }
    if (darjasAsync.hasError && darjas.isEmpty && schoolClasses.isEmpty) {
      return const Text('Could not load darjas and classes');
    }
    final scopes = _track == 'madrasa'
        ? <_FeeCollectionScopeOption>[
            for (final darja in darjas) _FeeCollectionScopeOption.darja(darja),
          ]
        : <_FeeCollectionScopeOption>[
            for (final scope in schoolClassScopes(schoolClasses))
              _FeeCollectionScopeOption.schoolClass(scope),
          ];
    if (scopes.isEmpty &&
        (darjasAsync.isLoading || schoolClassesAsync.isLoading)) {
      return const LinearProgressIndicator();
    }
    if (scopes.isEmpty) {
      return const Text('No classes or darjas available');
    }
    final selected = scopes
        .where((scope) => scope.filter == _selectedScope)
        .firstOrNull;
    return DropdownButtonFormField<_FeeCollectionScopeOption>(
      key: ValueKey(_selectedScope),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: 'Choose a darja or class...',
        prefixIcon: const Icon(Icons.school_outlined, size: 20),
        filled: true,
        fillColor: AppColors.surfaceDefault,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      items: scopes
          .map(
            (scope) => DropdownMenuItem(
              value: scope,
              child: Text(scope.label, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (scope) {
        setState(() {
          _selectedScope = scope?.filter;
          _selectedStudent = null;
          _selectedDueRecordIds.clear();
          _amountPaidController.clear();
        });
      },
    );
  }

  Widget _buildStudentContextCard(StudentDto student) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            child: Text(
              student.fullName.isNotEmpty
                  ? student.fullName[0].toUpperCase()
                  : 'S',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Code: ${student.localStudentCode.isNotEmpty ? student.localStudentCode : "N/A"} · Guardian: ${student.guardianName.isNotEmpty ? student.guardianName : "N/A"}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDuesAndPayment(
    List<FeeDueRecordDto> dues,
    AsyncValue<List<StaffAppointmentDto>> staffAsync,
  ) {
    final pendingDues = dues
        .where((d) => d.status != 'paid' && d.status != 'waived')
        .toList();

    if (dues.isEmpty) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderDefault),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              children: [
                const Icon(
                  Icons.assignment_outlined,
                  size: 48,
                  color: AppColors.warning,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No Fee Assigned',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'A fee structure is only a template. Assign it to this student or class to generate a collectible due.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => context.push(Routes.tenantFeeAssignment),
                  icon: const Icon(Icons.assignment_add),
                  label: const Text('Go to Fee Assignment'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (pendingDues.isEmpty) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderDefault),
        ),
        child: const Padding(
          padding: EdgeInsets.all(32),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 48,
                  color: AppColors.success,
                ),
                SizedBox(height: 12),
                Text(
                  'No Outstanding Dues',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'اس طالب علم کے تمام واجبات ادا ہو چکے ہیں',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final selectedTotal = _calculateSelectedTotal(pendingDues);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.borderDefault),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Outstanding Dues / واجب الادا فیس',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          if (_selectedDueRecordIds.length ==
                              pendingDues.length) {
                            _selectedDueRecordIds.clear();
                            _amountPaidController.clear();
                          } else {
                            _selectedDueRecordIds.addAll(
                              pendingDues.map((d) => d.id),
                            );
                            _amountPaidController.text =
                                _calculateSelectedTotal(
                                  pendingDues,
                                ).toStringAsFixed(0);
                          }
                        });
                      },
                      child: Text(
                        _selectedDueRecordIds.length == pendingDues.length
                            ? 'Deselect All'
                            : 'Select All',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1, color: AppColors.borderDefault),
                const SizedBox(height: 8),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pendingDues.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: AppColors.borderDefault),
                  itemBuilder: (context, idx) {
                    final due = pendingDues[idx];
                    final isChecked = _selectedDueRecordIds.contains(due.id);
                    return CheckboxListTile(
                      value: isChecked,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedDueRecordIds.add(due.id);
                          } else {
                            _selectedDueRecordIds.remove(due.id);
                          }
                          final tot = _calculateSelectedTotal(pendingDues);
                          if (tot > 0) {
                            _amountPaidController.text = tot.toStringAsFixed(0);
                          } else {
                            _amountPaidController.clear();
                          }
                        });
                      },
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              due.feeStructureName.isNotEmpty
                                  ? due.feeStructureName
                                  : 'Fee Due',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (due.isOverdue)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'OVERDUE',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        'Due: ${due.dueDate} · Balance: PKR ${due.balanceDuePkr.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      secondary: Text(
                        'PKR ${due.netPayablePkr.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Card(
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
                const Text(
                  'Payment Details / ادائیگی کی تفصیلات',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _amountPaidController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Amount Paid (PKR) *',
                          prefixText: 'PKR ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _paymentMethod,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Payment Method *',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'cash',
                            child: Text('Cash / نقد'),
                          ),
                          DropdownMenuItem(
                            value: 'bank_transfer',
                            child: Text('Bank Transfer / بینک ٹرانسفر'),
                          ),
                          DropdownMenuItem(
                            value: 'cheque',
                            child: Text('Cheque / چیک'),
                          ),
                          DropdownMenuItem(
                            value: 'other',
                            child: Text('Other / دیگر'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _paymentMethod = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final p = await Future<dynamic>.value();
                          if (p != null) setState(() => _paymentDate = p);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Payment Date *',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today, size: 18),
                          ),
                          child: Text(
                            DateFormat('dd MMM yyyy').format(_paymentDate),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _refNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Reference / Trx #',
                          hintText: 'e.g. Bank Slip / Ref',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                staffAsync.when(
                  data: (staffList) {
                    return DropdownButtonFormField<String?>(
                      initialValue: _selectedReceivedBy,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Received By (Staff Member)',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Default (Current logged-in staff)'),
                        ),
                        ...staffList.map(
                          (s) => DropdownMenuItem<String?>(
                            value: s.id,
                            child: Text(
                              s.displayName.isNotEmpty
                                  ? s.displayName
                                  : 'Staff',
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedReceivedBy = val),
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (e, s) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes / Remarks (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCanvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Selected Balance:',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'PKR ${selectedTotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting || _selectedDueRecordIds.isEmpty
                        ? null
                        : () => _submitCollection(pendingDues),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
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
                        : const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Record Payment & Issue Receipt',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitCollection(List<FeeDueRecordDto> pendingDues) async {}
}

class _FeeCollectionScopeOption {
  const _FeeCollectionScopeOption._({
    required this.filter,
    required this.label,
  });

  factory _FeeCollectionScopeOption.darja(DarjaReferenceDto darja) =>
      _FeeCollectionScopeOption._(
        filter: FeeStudentScopeFilter.darja(id: darja.id),
        label: 'Darja · ${darja.localizedTitle}',
      );

  factory _FeeCollectionScopeOption.schoolClass(SchoolClassScopeDto scope) =>
      _FeeCollectionScopeOption._(
        filter: FeeStudentScopeFilter.schoolClass(
          id: scope.schoolClass.id,
          schoolSectionId: scope.section?.id,
        ),
        label: scope.label,
      );

  final FeeStudentScopeFilter filter;
  final String label;
}
