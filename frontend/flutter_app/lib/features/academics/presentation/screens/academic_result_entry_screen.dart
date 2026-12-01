import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/student_name_label.dart';
import '../../../../localization/app_strings.dart';
import '../../../../core/enums/rbac_enums.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/tenant_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/academic_dto.dart';

class AcademicResultEntryScreen extends ConsumerStatefulWidget {
  const AcademicResultEntryScreen({
    super.key,
    this.initialTrack = 'dars_e_nizami',
  });

  final String initialTrack;

  @override
  ConsumerState<AcademicResultEntryScreen> createState() =>
      _AcademicResultEntryScreenState();
}

class _StudentMarkRow {
  _StudentMarkRow({required this.student, Map<String, double>? marks})
    : marks = marks ?? {},
      remarks = '';

  final AcademicRosterStudentDto student;
  final Map<String, double> marks;
  String remarks;

  final Set<String> absent = {};

  final Map<String, String> cellErrors = {};

  double totalObtained(List<AcademicSubjectDto> subjects) {
    return 0;
  }

  double totalPossible(List<AcademicSubjectDto> subjects) {
    return subjects.fold<double>(0.0, (sum, s) => sum + s.totalMarks);
  }

  double percentage(List<AcademicSubjectDto> subjects) {
    final possible = totalPossible(subjects);
    if (possible <= 0) return 0.0;
    return (totalObtained(subjects) / possible) * 100.0;
  }

  bool isPassed(List<AcademicSubjectDto> subjects, String track) {
    if (track == 'dars_e_nizami') {
      return percentage(subjects) >= 50.0;
    }
    return percentage(subjects) >= 40.0;
  }

  String getGrade(List<AcademicSubjectDto> subjects, String track) {
    return '';
  }

  Color getGradeColor(List<AcademicSubjectDto> subjects, String track) {
    final pct = percentage(subjects);
    if (track == 'dars_e_nizami') {
      if (pct >= 85.0) return AppColors.success;
      if (pct >= 70.0) return const Color(0xFF2A9D8F);
      if (pct >= 60.0) return const Color(0xFF1E6091);
      if (pct >= 50.0) return AppColors.warning;
      return AppColors.error;
    } else {
      if (pct >= 80.0) return AppColors.success;
      if (pct >= 70.0) return const Color(0xFF2A9D8F);
      if (pct >= 60.0) return const Color(0xFF1E6091);
      if (pct >= 50.0) return AppColors.warning;
      if (pct >= 40.0) return const Color(0xFFD97706);
      return AppColors.error;
    }
  }
}

class _AcademicResultEntryScreenState
    extends ConsumerState<AcademicResultEntryScreen> {
  late String _track;

  String _term = 'Annual Examination';
  String? _selectedDarjaId;
  String? _selectedDarjaName;
  String? _selectedSchoolClassId;
  String? _selectedSchoolSectionId;

  bool _isTableView = true;
  bool _loadingRoster = false;
  bool _submitting = false;
  String? _errorMessage;
  bool _initialLoaded = false;

  List<AcademicSubjectDto> _subjects = [];
  List<_StudentMarkRow> _rows = [];
  List<SchoolClassDto> _schoolClasses = [];

  final Map<String, TextEditingController> _controllers = {};

  TextEditingController _getController(
    String studentId,
    String subjectName,
    double? initialMark,
  ) {
    throw UnimplementedError();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  final _terms = const [
    'Annual Examination',
    'Midterm Examination',
    'First Term Examination',
    'Final Term Examination',
    'Supplementary Examination',
  ];

  static List<AcademicSubjectDto> _getDefaultSubjects(String track) {
    return [];
  }

  @override
  void initState() {
    super.initState();
    _track = widget.initialTrack;
    _subjects = List<AcademicSubjectDto>.from(_getDefaultSubjects(_track));

    _rows = [];
    _loadSchoolClasses();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialLoaded) {
      _initialLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadRosterAndSubjects();
      });
    }
  }

  Future<void> _loadSchoolClasses() async {}

  Future<void> _loadRosterAndSubjects() async {}

  void _showAddSubjectDialog() {}

  void _showEditSubjectDialog(int index) {}

  Future<void> _confirmDeleteSubject(int index) async {}

  void _onMarkChanged(int studentIndex, String subjectName, String value) {}

  void _toggleAbsent(int studentIndex, String subjectName) {}

  String _nameOf(_StudentMarkRow row) => studentListName(
    name: row.student.fullName,
    fatherName: row.student.fatherName,
    repeated: repeatedStudentNames(_rows.map((r) => r.student.fullName)),
  );

  void _autofillSampleMarks() {}

  void _clearAllMarks() {}

  void _showAddStudentDialog() {}

  void _removeStudent(int index) {}

  Future<void> _submitResults() async {}

  Future<void> _saveDraft() async {}

  @override
  Widget build(BuildContext context) {
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final rbac = ref.watch(rbacProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final isHybrid = profile?.isHybrid ?? rbac.isHybridTenant;

    final allDarjaLevels = refsAsync.asData?.value.darjaLevels ?? [];
    final isScopedTeacher = rbac.tenantRole == TenantRole.teacher;
    final resultScopes = rbac.scopedPermissions['academic.results.submit'];
    final hasAllDarjaScope =
        rbac.isOwnerAdmin ||
        rbac.isAcademicManager ||
        resultScopes?.contains('ALL') == true ||
        resultScopes?.contains('all') == true;
    final darjaLevels = hasAllDarjaScope || !isScopedTeacher
        ? allDarjaLevels
        : allDarjaLevels
              .where((darja) => resultScopes?.contains(darja.id) == true)
              .toList();

    final schoolResultScopes = rbac.scopedPermissions['school.result.submit'];
    final hasAllClassScope =
        rbac.isOwnerAdmin ||
        rbac.isAcademicManager ||
        schoolResultScopes?.contains('ALL') == true ||
        schoolResultScopes?.contains('all') == true;
    final availableSchoolClasses = hasAllClassScope || !isScopedTeacher
        ? _schoolClasses
        : _schoolClasses
              .where(
                (schoolClass) =>
                    schoolResultScopes?.contains(schoolClass.id) == true,
              )
              .toList();
    final availableSchoolScopes = schoolClassScopes(availableSchoolClasses);

    if (darjaLevels.isNotEmpty &&
        !darjaLevels.any((darja) => darja.id == _selectedDarjaId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !darjaLevels.any((darja) => darja.id == _selectedDarjaId)) {
          setState(() {
            _selectedDarjaId = darjaLevels.first.id;
            _selectedDarjaName = darjaLevels.first.name;
          });
          _loadRosterAndSubjects();
        }
      });
    }
    if (_track == 'school_track' &&
        availableSchoolScopes.isNotEmpty &&
        !availableSchoolScopes.any(
          (scope) =>
              scope.schoolClass.id == _selectedSchoolClassId &&
              scope.section?.id == _selectedSchoolSectionId,
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || availableSchoolScopes.isEmpty) return;
        if (!availableSchoolScopes.any(
          (scope) =>
              scope.schoolClass.id == _selectedSchoolClassId &&
              scope.section?.id == _selectedSchoolSectionId,
        )) {
          final first = availableSchoolScopes.first;
          setState(() {
            _selectedSchoolClassId = first.schoolClass.id;
            _selectedSchoolSectionId = first.section?.id;
          });
          _loadRosterAndSubjects();
        }
      });
    }

    final totalStudents = _rows.length;
    final passedStudents = _rows
        .where((r) => r.isPassed(_subjects, _track))
        .length;
    final failedStudents = totalStudents - passedStudents;
    final classAverage = totalStudents > 0
        ? _rows.fold<double>(0.0, (sum, r) => sum + r.percentage(_subjects)) /
              totalStudents
        : 0.0;

    final auth = ref.watch(authStateProvider).asData?.value;
    final isTeacher = auth is Authenticated && auth.user.isTeacher;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          fallbackRoute: isTeacher
              ? Routes.teacherDashboard
              : Routes.tenantAcademicsResults,
          titleEn: 'Enter Student Results',
          titleUr: 'تعلیمی نتائج کا اندراج',
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.s4),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s5),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDefault,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.borderDefault),
                    boxShadow: AppElevation.restingCard,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s2),
                            decoration: const BoxDecoration(
                              color: AppColors.primarySubtle,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Class & Exam Selection / درجہ و امتحان کا انتخاب',
                                  style: AppTypography.h4.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      if (isHybrid) ...[
                        InstitutionTrackSelector(
                          visibleOverride: true,
                          value: _track == 'dars_e_nizami'
                              ? 'madrasa'
                              : 'school',
                          onChanged: (t) {
                            if (t == 'madrasa') {
                              setState(() {
                                _track = 'dars_e_nizami';
                                _selectedDarjaId = darjaLevels.isEmpty
                                    ? null
                                    : darjaLevels.first.id;
                              });
                            } else {
                              setState(() {
                                _track = 'school_track';
                                if (availableSchoolScopes.isNotEmpty) {
                                  final first = availableSchoolScopes.first;
                                  _selectedSchoolClassId = first.schoolClass.id;
                                  _selectedSchoolSectionId = first.section?.id;
                                }
                              });
                            }
                            _loadRosterAndSubjects();
                          },
                        ),
                        const SizedBox(height: AppSpacing.s4),
                      ],

                      Row(
                        children: [
                          Expanded(
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Exam Term / امتحانی مرحلہ',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s3,
                                  vertical: AppSpacing.s1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _terms.contains(_term)
                                      ? _term
                                      : _terms.first,
                                  isExpanded: true,
                                  isDense: true,
                                  items: _terms
                                      .map(
                                        (t) => DropdownMenuItem(
                                          value: t,
                                          child: Text(
                                            t,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _term = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s3),

                      if (_track == 'dars_e_nizami')
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Select Darja / درجہ منتخب کریں *',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.s3,
                              vertical: AppSpacing.s1,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value:
                                  darjaLevels.any(
                                    (d) => d.id == _selectedDarjaId,
                                  )
                                  ? _selectedDarjaId
                                  : (darjaLevels.isNotEmpty
                                        ? darjaLevels.first.id
                                        : null),
                              isExpanded: true,
                              isDense: true,
                              items: darjaLevels
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d.id,
                                      child: Text(
                                        d.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  final dName = darjaLevels
                                      .firstWhere(
                                        (e) => e.id == val,
                                        orElse: () => darjaLevels.first,
                                      )
                                      .name;
                                  setState(() {
                                    _selectedDarjaId = val;
                                    _selectedDarjaName = dName;
                                  });
                                  _loadRosterAndSubjects();
                                }
                              },
                            ),
                          ),
                        )
                      else
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Select Class / جماعت *',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.s3,
                              vertical: AppSpacing.s1,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value:
                                  availableSchoolScopes
                                      .where(
                                        (scope) =>
                                            scope.schoolClass.id ==
                                                _selectedSchoolClassId &&
                                            scope.section?.id ==
                                                _selectedSchoolSectionId,
                                      )
                                      .map((scope) => scope.key)
                                      .firstOrNull ??
                                  (availableSchoolScopes.isNotEmpty
                                      ? availableSchoolScopes.first.key
                                      : null),
                              isExpanded: true,
                              isDense: true,
                              items: availableSchoolScopes.isNotEmpty
                                  ? availableSchoolScopes
                                        .map(
                                          (scope) => DropdownMenuItem(
                                            value: scope.key,
                                            child: Text(
                                              scope.label,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList()
                                  : const [
                                      DropdownMenuItem(
                                        value: null,
                                        child: Text('No classes found'),
                                      ),
                                    ],
                              onChanged: (val) {
                                if (val != null) {
                                  final scope = availableSchoolScopes
                                      .firstWhere((item) => item.key == val);
                                  setState(() {
                                    _selectedSchoolClassId =
                                        scope.schoolClass.id;
                                    _selectedSchoolSectionId =
                                        scope.section?.id;
                                  });
                                  _loadRosterAndSubjects();
                                }
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),

                if (_errorMessage != null) ...[
                  AppErrorState(
                    title: 'Roster Loading Notice',
                    subtitle: _errorMessage!,
                    onRetry: _loadRosterAndSubjects,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                ],

                if (_loadingRoster)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.s8),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (_rows.isEmpty && !_loadingRoster) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s8,
                      horizontal: AppSpacing.s4,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.group_off_outlined,
                          size: 64,
                          color: AppColors.textTertiary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          'No Registered Students Found',
                          style: AppTypography.h4.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          'No students are registered for this darja/class.\n'
                          'Please add students in Student Management first.\n\n'
                          'طلباء کا اندراج پہلے طلباء مینجمنٹ میں کریں',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        FilledButton.icon(
                          onPressed: _loadRosterAndSubjects,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Refresh'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (_subjects.isNotEmpty && _rows.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.s3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDefault,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.borderDefault),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.menu_book_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Text(
                              'Subjects (${_subjects.length})',
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            OutlinedButton.icon(
                              onPressed: _showAddSubjectDialog,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s2,
                                  vertical: 4,
                                ),
                                minimumSize: const Size(0, 30),
                                side: const BorderSide(
                                  color: AppColors.primary,
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 14),
                              label: const Text(
                                'Add Subject',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_subjects.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s2),

                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (var i = 0; i < _subjects.length; i++)
                                Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    2,
                                    4,
                                    2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    border: Border.all(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.2,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${_subjects[i].subjectName} (${_subjects[i].totalMarks.toInt()})',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      InkWell(
                                        onTap: () => _showEditSubjectDialog(i),
                                        borderRadius: BorderRadius.circular(10),
                                        child: const Padding(
                                          padding: EdgeInsets.all(2),
                                          child: Icon(
                                            Icons.edit_outlined,
                                            size: 13,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _confirmDeleteSubject(i),
                                        borderRadius: BorderRadius.circular(10),
                                        child: const Padding(
                                          padding: EdgeInsets.all(2),
                                          child: Icon(
                                            Icons.close_rounded,
                                            size: 14,
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDefault,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.borderDefault),
                      boxShadow: AppElevation.restingCard,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _SummaryStatItem(
                          label: 'Enrolled Students',
                          labelUr: 'کل طلباء',
                          value: totalStudents.toString(),
                          color: AppColors.textPrimary,
                        ),
                        Container(
                          height: 48,
                          width: 1,
                          color: AppColors.borderDefault,
                        ),
                        _SummaryStatItem(
                          label: 'Passed Students',
                          labelUr:
                              'کامیاب طلباء (≥${_track == 'dars_e_nizami' ? 50 : 40}%)',
                          value: passedStudents.toString(),
                          color: AppColors.success,
                        ),
                        Container(
                          height: 48,
                          width: 1,
                          color: AppColors.borderDefault,
                        ),
                        _SummaryStatItem(
                          label: 'Failed Students',
                          labelUr:
                              'راسب طلباء (<${_track == 'dars_e_nizami' ? 50 : 40}%)',
                          value: failedStudents.toString(),
                          color: AppColors.error,
                        ),
                        Container(
                          height: 48,
                          width: 1,
                          color: AppColors.borderDefault,
                        ),
                        _SummaryStatItem(
                          label: 'Class Average',
                          labelUr: 'کلاس کی اوسط',
                          value: '${classAverage.toStringAsFixed(1)}%',
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),

                  Wrap(
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        'STUDENT MARKS SHEET (${_rows.length})',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SegmentedButton<bool>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment<bool>(
                                value: true,
                                icon: Icon(
                                  Icons.table_chart_outlined,
                                  size: 16,
                                ),
                                label: Text('Table (جدول)'),
                              ),
                              ButtonSegment<bool>(
                                value: false,
                                icon: Icon(
                                  Icons.view_agenda_outlined,
                                  size: 16,
                                ),
                                label: Text('Cards (کارڈز)'),
                              ),
                            ],
                            selected: {_isTableView},
                            onSelectionChanged: (set) =>
                                setState(() => _isTableView = set.first),
                            style: SegmentedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _showAddStudentDialog,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s3,
                                vertical: AppSpacing.s1,
                              ),
                            ),
                            icon: const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 16,
                            ),
                            label: const Text('Add Student'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),

                  if (_isTableView)
                    _buildSpreadsheetTableView()
                  else
                    _buildStudentCardsView(),

                  const SizedBox(height: AppSpacing.s6),

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDefault,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: AppColors.borderDefault),
                      boxShadow: AppElevation.restingCard,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.s3,
                      runSpacing: AppSpacing.s3,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Wrap(
                          spacing: AppSpacing.s2,
                          runSpacing: AppSpacing.s2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _autofillSampleMarks,
                              icon: const Icon(
                                Icons.auto_fix_high_rounded,
                                size: 16,
                              ),
                              label: const Text('Autofill Sample Marks'),
                            ),
                            OutlinedButton(
                              onPressed: _clearAllMarks,
                              child: const Text('Clear Marks'),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: _submitting ? null : _saveDraft,
                          icon: const Icon(
                            Icons.cloud_upload_outlined,
                            size: 18,
                          ),
                          label: const Text('Save Draft'),
                        ),
                        FilledButton.icon(
                          onPressed: _submitting ? null : _submitResults,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s5,
                              vertical: AppSpacing.s3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                          ),
                          icon: _submitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.lock_rounded, size: 18),
                          label: Text(
                            _submitting
                                ? 'Publishing & Locking...'
                                : 'Publish & Lock Result Sheet (${_rows.length} Students)',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  AppEmptyState(
                    title: 'No Students Found',
                    subtitle: 'No student records found for this darja/class.',
                    actionLabel: 'Refresh Roster',
                    onAction: _loadRosterAndSubjects,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpreadsheetTableView() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.surfaceSunken),
          dataRowMinHeight: 56,
          dataRowMaxHeight: 64,
          columnSpacing: 20,
          columns: [
            const DataColumn(
              label: Text('#', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const DataColumn(
              label: Text(
                'Student Name & Roll No\nطالب علم کا نام اور رول نمبر',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            for (var i = 0; i < _subjects.length; i++)
              DataColumn(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_subjects[i].subjectName}\n(Max: ${_subjects[i].totalMarks.toInt()})',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 24,
                        minHeight: 24,
                      ),
                      tooltip: 'Subject Options',
                      onSelected: (val) {
                        if (val == 'edit') {
                          _showEditSubjectDialog(i);
                        } else if (val == 'delete') {
                          _confirmDeleteSubject(i);
                        }
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 8),
                              Text('Edit Subject / ترمیم'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                size: 16,
                                color: AppColors.error,
                              ),
                              SizedBox(width: 8),
                              Text('Delete Subject / حذف'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const DataColumn(
              label: Text(
                'Total\nکل نمبر',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const DataColumn(
              label: Text(
                'Percentage\nفیصد',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const DataColumn(
              label: Text(
                'Grade / Division\nگریڈ / درجہ',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const DataColumn(
              label: Text(
                'Action\nعمل',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows: [
            for (var i = 0; i < _rows.length; i++) _buildDataRow(i, _rows[i]),
          ],
        ),
      ),
    );
  }

  DataRow _buildDataRow(int index, _StudentMarkRow row) {
    throw UnimplementedError();
  }

  Widget _buildStudentCardsView() {
    return Column(
      children: [
        for (var i = 0; i < _rows.length; i++) ...[
          _StudentMarkEntryCard(
            index: i + 1,
            row: _rows[i],
            subjects: _subjects,
            track: _track,
            getController: (stdId, subName, initVal) =>
                _getController(stdId, subName, initVal),
            displayName: _nameOf(_rows[i]),
            onToggleAbsent: (sub) => _toggleAbsent(i, sub),
            onMarkChanged: (sub, val) => _onMarkChanged(i, sub, val),
            onRemarksChanged: (val) => _rows[i].remarks = val,
            onRemove: () => _removeStudent(i),
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
      ],
    );
  }
}

class _SummaryStatItem extends StatelessWidget {
  const _SummaryStatItem({
    required this.label,
    required this.labelUr,
    required this.value,
    required this.color,
  });

  final String label;
  final String labelUr;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTypography.h3.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              labelUr,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontFamily: 'NotoNaskhArabic',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentMarkEntryCard extends StatelessWidget {
  const _StudentMarkEntryCard({
    required this.index,
    required this.row,
    required this.subjects,
    required this.track,
    required this.getController,
    required this.onMarkChanged,
    required this.displayName,
    required this.onToggleAbsent,
    required this.onRemarksChanged,
    required this.onRemove,
  });

  final int index;
  final _StudentMarkRow row;
  final List<AcademicSubjectDto> subjects;
  final String track;
  final TextEditingController Function(
    String studentId,
    String subjectName,
    double? initialMark,
  )
  getController;
  final void Function(String subjectName, String value) onMarkChanged;
  final ValueChanged<String> onRemarksChanged;
  final String displayName;
  final ValueChanged<String> onToggleAbsent;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final obtained = row.totalObtained(subjects);
    final possible = row.totalPossible(subjects);
    final pct = row.percentage(subjects);
    final isPass = row.isPassed(subjects, track);
    final grade = row.getGrade(subjects, track);
    final gradeColor = row.getGradeColor(subjects, track);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isPass
              ? AppColors.borderDefault
              : AppColors.error.withValues(alpha: 0.3),
        ),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primarySubtle,
                child: Text(
                  index.toString(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Roll No: ${row.student.rollNumber ?? 'N/A'}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s1,
                ),
                decoration: BoxDecoration(
                  color: gradeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: gradeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  grade,
                  style: AppTypography.caption.copyWith(
                    color: gradeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                color: AppColors.textTertiary,
                tooltip: 'Remove from sheet',
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            spacing: AppSpacing.s3,
            runSpacing: AppSpacing.s3,
            children: [
              for (final sub in subjects)
                SizedBox(
                  width: 140,
                  child: TextFormField(
                    controller: getController(
                      row.student.tenantStudentId,
                      sub.subjectName,
                      row.marks[sub.subjectName],
                    ),
                    readOnly: row.absent.contains(sub.subjectName),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      errorText: row.cellErrors[sub.subjectName],
                      errorMaxLines: 2,
                      suffixIcon: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        iconSize: 16,
                        tooltip: AcademicStrings.absentHint.en,
                        icon: Icon(
                          row.absent.contains(sub.subjectName)
                              ? Icons.person_off
                              : Icons.person_off_outlined,
                          color: row.absent.contains(sub.subjectName)
                              ? AppColors.error
                              : AppColors.textTertiary,
                        ),
                        onPressed: () => onToggleAbsent(sub.subjectName),
                      ),
                      labelText: row.absent.contains(sub.subjectName)
                          ? '${sub.subjectName} · ${AcademicStrings.absent.en}'
                          : '${sub.subjectName} (${sub.totalMarks.toInt()})',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: AppSpacing.s2,
                      ),
                      labelStyle: const TextStyle(fontSize: 12),
                    ),
                    onChanged: (val) => onMarkChanged(sub.subjectName, val),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceCanvas,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Text(
                  'Total: ${obtained.toStringAsFixed(0)} / ${possible.toStringAsFixed(0)}',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  'Percentage: ${pct.toStringAsFixed(1)}%',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: gradeColor,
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
