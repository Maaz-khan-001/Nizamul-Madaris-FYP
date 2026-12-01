import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/urdu_transliteration.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/tenant_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/attendance_dto.dart';
import '../providers/attendance_providers.dart';
import '../providers/attendance_subject_filter.dart';

class AttendanceMarkingScreen extends ConsumerStatefulWidget {
  const AttendanceMarkingScreen({
    super.key,
    this.initialTrack = 'madrasa',
    this.initialDarjaId,
    this.initialSchoolClassId,
    this.initialDate,
  });

  final String initialTrack;
  final String? initialDarjaId;
  final String? initialSchoolClassId;
  final String? initialDate;

  @override
  ConsumerState<AttendanceMarkingScreen> createState() =>
      _AttendanceMarkingScreenState();
}

class _AttendanceMarkingScreenState
    extends ConsumerState<AttendanceMarkingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<SchoolClassDto> _schoolClasses = [];
  bool _loadingClasses = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initDefaultState();
      _fetchSchoolClasses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initDefaultState() {}

  Future<void> _fetchSchoolClasses() async {}

  Future<void> _selectDate(BuildContext context, String currentDateStr) async {}

  void _navigateDate(int days) {}

  Future<void> _confirmAndSubmit() async {}

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(attendanceMarkingProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;

    final isHybrid =
        profile?.isHybrid ?? ref.watch(rbacProvider).isHybridTenant;
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final darjaLevels = refsAsync.asData?.value.darjaLevels ?? [];
    final subjects = refsAsync.asData?.value.subjects ?? [];

    final scope = AttendanceSubjectScope(
      trackType: state.trackType,
      darjaId: state.selectedDarjaId,
      darjaName: state.selectedDarjaName,
      programmeId: state.selectedProgrammeId,
      programmeName: state.selectedProgrammeName,
      schoolClassId: state.selectedSchoolClassId,
      schoolClassName: state.selectedSchoolClassName,
      schoolSectionId: state.selectedSchoolSectionId,
    );
    final scopedSubjectsAsync = ref.watch(scopedSubjectsProvider(scope));
    final scopedSubjects =
        scopedSubjectsAsync.asData?.value ??
        (state.isNazraOrHifz
            ? const <ReferenceItemDto>[]
            : (state.trackType == 'madrasa'
                  ? filterMadrasaSubjectsForDarja(
                      subjects,
                      state.selectedDarjaName ?? state.selectedProgrammeName,
                    )
                  : filterSchoolSubjectsForClass(
                      subjects,
                      state.selectedSchoolClassName,
                    )));

    final allProgrammes = refsAsync.asData?.value.programmes ?? [];
    final programmes = darjaLevels.isNotEmpty
        ? allProgrammes.where((p) => !p.code.contains('dars')).toList()
        : allProgrammes;

    if ((darjaLevels.isNotEmpty || programmes.isNotEmpty) &&
        state.selectedDarjaId == null &&
        state.selectedProgrammeId == null &&
        state.trackType == 'madrasa') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            state.selectedDarjaId == null &&
            state.selectedProgrammeId == null) {
          if (widget.initialDarjaId != null) {
            final matched = darjaLevels
                .where((d) => d.id == widget.initialDarjaId)
                .firstOrNull;
            if (matched != null) {
              ref
                  .read(attendanceMarkingProvider.notifier)
                  .setDarja(matched.id, matched.name);
              return;
            }
          }
          if (darjaLevels.isNotEmpty) {
            ref
                .read(attendanceMarkingProvider.notifier)
                .setDarja(darjaLevels.first.id, darjaLevels.first.name);
          } else if (programmes.isNotEmpty) {
            ref
                .read(attendanceMarkingProvider.notifier)
                .setProgramme(programmes.first.id, programmes.first.name);
          }
        }
      });
    }

    final filteredRoster = state.roster.where((st) {
      if (_searchQuery.isEmpty) return true;
      final name = st.fullName.toLowerCase();
      final nameUr = st.fullNameUr.toLowerCase();
      final code = st.localStudentCode.toLowerCase();
      return name.contains(_searchQuery) ||
          nameUr.contains(_searchQuery) ||
          code.contains(_searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        children: [
          TenantSubpageHeader(
            fallbackRoute: Routes.tenantAttendanceAnalytics,
            titleEn: 'Attendance Marking',
            titleUr: 'حاضری کا اندراج',
            englishStyle: AppTypography.body.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildControlsCard(
                    context,
                    state,
                    isHybrid,
                    darjaLevels,
                    programmes,
                    scopedSubjects,
                    isLoadingSubjects: scopedSubjectsAsync.isLoading,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  if (state.errorMessage != null) ...[
                    _buildErrorBanner(state.errorMessage!),
                    const SizedBox(height: AppSpacing.s4),
                  ],
                  if (state.successMessage != null) ...[
                    _buildSuccessBanner(state.successMessage!),
                    const SizedBox(height: AppSpacing.s4),
                  ],
                  _buildKpiSummaryBar(state),
                  const SizedBox(height: AppSpacing.s4),
                  _buildToolbar(state),
                  const SizedBox(height: AppSpacing.s4),
                  _buildRosterSection(state, filteredRoster),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomActionBar(state),
    );
  }

  Widget _buildControlsCard(
    BuildContext context,
    AttendanceMarkingState state,
    bool isHybrid,
    List<DarjaReferenceDto> darjas,
    List<ReferenceItemDto> programmes,
    List<ReferenceItemDto> subjects, {
    bool isLoadingSubjects = false,
  }) {
    final isMadrasa = state.trackType == 'madrasa';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      color: AppColors.surfaceDefault,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isHybrid) ...[
              InstitutionTrackSelector(
                visibleOverride: true,
                value: state.trackType,
                onChanged: (track) => ref
                    .read(attendanceMarkingProvider.notifier)
                    .setTrackType(track),
              ),
              const SizedBox(height: AppSpacing.s4),
            ],

            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 750;
                final scopeWidget = isMadrasa
                    ? _buildDarjaDropdown(state, darjas, programmes)
                    : _buildSchoolScope(state);
                final subjectWidget = _buildSubjectDropdown(
                  state,
                  subjects,
                  isLoading: isLoadingSubjects,
                );
                final dateWidget = _buildDatePicker(context, state);

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(flex: 3, child: scopeWidget),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(flex: 3, child: subjectWidget),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(flex: 2, child: dateWidget),
                    ],
                  );
                }
                return Column(
                  children: [
                    scopeWidget,
                    const SizedBox(height: AppSpacing.s3),
                    subjectWidget,
                    const SizedBox(height: AppSpacing.s3),
                    dateWidget,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDarjaDropdown(
    AttendanceMarkingState state,
    List<DarjaReferenceDto> darjas,
    List<ReferenceItemDto> programmes,
  ) {
    if (darjas.isEmpty && programmes.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s3,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppSpacing.s2),
            Expanded(
              child: Text(
                'Loading options / اختیارات لوڈ ہو رہے ہیں...',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall,
              ),
            ),
          ],
        ),
      );
    }

    final isValidDarja =
        state.selectedDarjaId != null &&
        darjas.any((d) => d.id == state.selectedDarjaId);
    final isValidProgramme =
        state.selectedProgrammeId != null &&
        programmes.any((p) => p.id == state.selectedProgrammeId);

    String? effectiveValue;
    if (isValidDarja) {
      effectiveValue = 'darja_${state.selectedDarjaId}';
    } else if (isValidProgramme) {
      effectiveValue = 'prog_${state.selectedProgrammeId}';
    } else {
      if (darjas.isNotEmpty) {
        effectiveValue = 'darja_${darjas.first.id}';
      } else if (programmes.isNotEmpty) {
        effectiveValue = 'prog_${programmes.first.id}';
      }
    }

    return DropdownButtonFormField<String>(
      key: ValueKey('darja_$effectiveValue'),
      isExpanded: true,
      initialValue: effectiveValue,
      decoration: InputDecoration(
        labelText: 'Select Darja / درجہ منتخب کریں',
        prefixIcon: const Icon(Icons.menu_book_outlined, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s3,
        ),
      ),
      items: [
        ...darjas.map((d) {
          return DropdownMenuItem<String>(
            value: 'darja_${d.id}',
            child: Text(
              d.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall,
            ),
          );
        }),
        ...programmes.map((p) {
          return DropdownMenuItem<String>(
            value: 'prog_${p.id}',
            child: Text(
              p.localizedTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall,
            ),
          );
        }),
      ],
      onChanged: (val) {
        if (val != null) {
          if (val.startsWith('darja_')) {
            final id = val.replaceFirst('darja_', '');
            final found = darjas.firstWhere((d) => d.id == id);
            ref
                .read(attendanceMarkingProvider.notifier)
                .setDarja(found.id, found.name);
          } else if (val.startsWith('prog_')) {
            final id = val.replaceFirst('prog_', '');
            final found = programmes.firstWhere((p) => p.id == id);
            ref
                .read(attendanceMarkingProvider.notifier)
                .setProgramme(found.id, found.name);
          }
        }
      },
    );
  }

  Widget _buildSchoolScope(AttendanceMarkingState state) {
    if (_loadingClasses) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    final items = schoolClassScopes(_schoolClasses);

    if (items.isEmpty) {
      return const Text(
        'No school classes configured / کوئی اسکول جماعت شامل نہیں ہے',
      );
    }

    final selectedKey = items
        .where(
          (item) =>
              item.schoolClass.id == state.selectedSchoolClassId &&
              item.section?.id == state.selectedSchoolSectionId,
        )
        .map((item) => item.key)
        .firstOrNull;
    return DropdownButtonFormField<String>(
      key: ValueKey('school_scope_${selectedKey ?? items.first.key}'),
      isExpanded: true,
      initialValue: selectedKey ?? items.first.key,
      decoration: InputDecoration(
        labelText: 'Select Class / جماعت منتخب کریں',
        prefixIcon: const Icon(Icons.class_outlined, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s3,
        ),
      ),
      items: items.map((scope) {
        return DropdownMenuItem<String>(
          value: scope.key,
          child: Text(
            scope.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall,
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          final found = items.firstWhere((scope) => scope.key == val);
          ref
              .read(attendanceMarkingProvider.notifier)
              .setSchoolClassAndSection(
                found.schoolClass.id,
                found.schoolClass.displayName,
                found.section?.id,
                found.section?.name,
              );
        }
      },
    );
  }

  Widget _buildSubjectDropdown(
    AttendanceMarkingState state,
    List<ReferenceItemDto> subjects, {
    bool isLoading = false,
  }) {
    if (state.isNazraOrHifz) {
      return DropdownButtonFormField<String>(
        key: const ValueKey('subject_disabled_nazra_hifz'),
        isExpanded: true,
        items: const [],
        onChanged: null,
        decoration: InputDecoration(
          labelText: 'Subject (مضمون)',
          hintText:
              'Not required for Nazra / Hifz (ناظرہ / حفظ کے لیے مضمون لازمی نہیں)',
          prefixIcon: const Icon(
            Icons.block,
            size: 20,
            color: AppColors.textSecondary,
          ),
          filled: true,
          fillColor: AppColors.surfaceSunken,
          enabled: false,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.borderDefault),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s3,
          ),
        ),
      );
    }

    if (subjects.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s3,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Row(
          children: [
            if (isLoading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const Icon(
                Icons.menu_book_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: Text(
                isLoading
                    ? 'Loading subjects... / مضامین لوڈ ہو رہے ہیں'
                    : 'No subjects configured / کوئی مضمون دستیاب نہیں',
                style: AppTypography.bodySmall,
              ),
            ),
          ],
        ),
      );
    }

    final isValidSubject =
        state.selectedSubjectId != null &&
        subjects.any((s) => s.id == state.selectedSubjectId);

    return DropdownButtonFormField<String>(
      key: ValueKey('subject_${state.selectedSubjectId}'),
      isExpanded: true,
      initialValue: isValidSubject ? state.selectedSubjectId : null,
      decoration: InputDecoration(
        labelText: 'Select Subject / مضمون منتخب کریں',
        hintText: 'Choose Subject / مضمون منتخب کریں',
        prefixIcon: const Icon(Icons.menu_book_outlined, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s3,
        ),
      ),
      items: subjects.map((s) {
        return DropdownMenuItem<String>(
          value: s.id,
          child: Text(
            s.localizedTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall,
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          final found = subjects.firstWhere((s) => s.id == val);
          ref
              .read(attendanceMarkingProvider.notifier)
              .setSubject(found.id, found.name);
        }
      },
    );
  }

  Widget _buildDatePicker(BuildContext context, AttendanceMarkingState state) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous Day',
            icon: const Icon(Icons.chevron_left, size: 20),
            onPressed: () => _navigateDate(-1),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _selectDate(context, state.sessionDate),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Flexible(
                      child: Text(
                        state.sessionDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Next Day',
            icon: const Icon(Icons.chevron_right, size: 20),
            onPressed: () => _navigateDate(1),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.success),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.success,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(color: AppColors.success),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiSummaryBar(AttendanceMarkingState state) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  '${state.totalStudents}',
                  style: AppTypography.h3.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Total Students',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 32, color: AppColors.borderDefault),
          Expanded(
            child: Column(
              children: [
                Text(
                  '${state.presentCount}',
                  style: AppTypography.h3.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Present',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 32, color: AppColors.borderDefault),
          Expanded(
            child: Column(
              children: [
                Text(
                  '${state.absentCount}',
                  style: AppTypography.h3.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Absent',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 32, color: AppColors.borderDefault),
          Expanded(
            child: Column(
              children: [
                Text(
                  '${state.leaveCount}',
                  style: AppTypography.h3.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Leave',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(AttendanceMarkingState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search student name or roll #... / تلاش کریں',
            prefixIcon: const Icon(Icons.search, size: 18),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () => _searchController.clear(),
                  )
                : null,
            filled: true,
            fillColor: AppColors.surfaceDefault,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.borderDefault),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
          ),
          style: AppTypography.bodySmall,
        ),

        if (!state.hasExistingSession) ...[
          const SizedBox(height: AppSpacing.s3),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                OutlinedButton.icon(
                  icon: const Icon(
                    Icons.done_all,
                    size: 15,
                    color: AppColors.success,
                  ),
                  label: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mark all present'),
                      Text('سب کو حاضر کریں', style: TextStyle(fontSize: 9)),
                    ],
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.success,
                    side: const BorderSide(color: AppColors.success),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                      vertical: 6,
                    ),
                    textStyle: AppTypography.caption.copyWith(fontSize: 11),
                  ),
                  onPressed: () => ref
                      .read(attendanceMarkingProvider.notifier)
                      .markAll('present'),
                ),
                const SizedBox(width: AppSpacing.s2),
                OutlinedButton.icon(
                  icon: const Icon(
                    Icons.clear,
                    size: 15,
                    color: AppColors.error,
                  ),
                  label: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mark all absent'),
                      Text(
                        'سب کو غیر حاضر کریں',
                        style: TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                      vertical: 6,
                    ),
                    textStyle: AppTypography.caption.copyWith(fontSize: 11),
                  ),
                  onPressed: () => ref
                      .read(attendanceMarkingProvider.notifier)
                      .markAll('absent'),
                ),
                const SizedBox(width: AppSpacing.s2),
                OutlinedButton.icon(
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: 15,
                    color: AppColors.warning,
                  ),
                  label: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reset / Mark leave'),
                      Text('رخصت لگائیں', style: TextStyle(fontSize: 9)),
                    ],
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warning,
                    side: const BorderSide(color: AppColors.warning),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                      vertical: 6,
                    ),
                    textStyle: AppTypography.caption.copyWith(fontSize: 11),
                  ),
                  onPressed: () => ref
                      .read(attendanceMarkingProvider.notifier)
                      .markAll('leave'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRosterSection(
    AttendanceMarkingState state,
    List<AttendanceRosterStudentDto> filteredRoster,
  ) {
    if (state.loadingRoster) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: AppSpacing.s3),
            Text('Loading student roster... / طلباء کی فہرست لوڈ ہو رہی ہے'),
          ],
        ),
      );
    }

    if (!state.isNazraOrHifz && state.selectedSubjectId == null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.s6),
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.menu_book_outlined,
              size: 48,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              'Select a Subject to Load Roster',
              style: AppTypography.h4.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              'طلباء کی فہرست اور حاضری لوڈ کرنے کے لیے اوپر سے مضمون منتخب کریں۔',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (state.roster.isEmpty) {
      final isMadrasa = state.trackType == 'madrasa';
      final scopeName = isMadrasa
          ? (state.selectedDarjaName ?? 'Selected Darja')
          : (state.selectedSchoolClassName ?? 'Selected Class');

      return Container(
        padding: const EdgeInsets.all(AppSpacing.s6),
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.people_outline,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              'No Students Enrolled in $scopeName',
              style: AppTypography.h4.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              'اس درجہ/جماعت میں کوئی فعال طالب علم داخل نہیں ہے۔\n'
              'طلباء کو اس درجہ میں رجسٹر کرنے کے بعد حاضری درج کی جا سکتی ہے۔',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s4),
            FilledButton.icon(
              onPressed: () =>
                  ref.read(attendanceMarkingProvider.notifier).loadRoster(),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Refresh Roster'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            ),
          ],
        ),
      );
    }

    if (filteredRoster.isEmpty && _searchQuery.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.s6),
        alignment: Alignment.center,
        child: Text(
          'No students matching "$_searchQuery".',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredRoster.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s3),
      itemBuilder: (context, index) {
        final st = filteredRoster[index];
        final currentStatus = state.statusMap[st.tenantStudentId] ?? 'present';
        return _buildStudentCard(
          context,
          index + 1,
          st,
          currentStatus,
          state.hasExistingSession,
        );
      },
    );
  }

  Widget _buildStudentCard(
    BuildContext context,
    int index,
    AttendanceRosterStudentDto student,
    String currentStatus,
    bool isSessionLockedOrMarked,
  ) {
    final effectiveUrduName = student.fullNameUr.isNotEmpty
        ? student.fullNameUr
        : UrduTransliteration.toUrdu(student.fullName);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: currentStatus == 'absent'
              ? AppColors.error.withValues(alpha: 0.35)
              : currentStatus == 'leave'
              ? AppColors.warning.withValues(alpha: 0.35)
              : AppColors.borderDefault,
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  '$index',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            student.localStudentCode.isNotEmpty
                                ? student.localStudentCode
                                : student.publicId.isNotEmpty
                                ? student.publicId
                                : 'STU-${student.tenantStudentId.substring(0, student.tenantStudentId.length >= 5 ? 5 : student.tenantStudentId.length).toUpperCase()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (effectiveUrduName.isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.s2),
                          Flexible(
                            child: Text(
                              effectiveUrduName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.end,
                              style: AppTypography.urduBody.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Expanded(
                child: _buildAttendanceButton(
                  label: 'Present',
                  status: 'present',
                  isSelected: currentStatus == 'present',
                  activeBgColor: AppColors.success,
                  onTap: () {
                    if (isSessionLockedOrMarked) {
                      AppToast.show(
                        context,
                        'Session already submitted. Go to Attendance Corrections to update.',
                        type: ToastType.warning,
                      );
                      return;
                    }
                    ref
                        .read(attendanceMarkingProvider.notifier)
                        .setStudentStatus(student.tenantStudentId, 'present');
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildAttendanceButton(
                  label: 'Absent',
                  status: 'absent',
                  isSelected: currentStatus == 'absent',
                  activeBgColor: AppColors.error,
                  onTap: () {
                    if (isSessionLockedOrMarked) {
                      AppToast.show(
                        context,
                        'Session already submitted. Go to Attendance Corrections to update.',
                        type: ToastType.warning,
                      );
                      return;
                    }
                    ref
                        .read(attendanceMarkingProvider.notifier)
                        .setStudentStatus(student.tenantStudentId, 'absent');
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildAttendanceButton(
                  label: 'Leave',
                  status: 'leave',
                  isSelected: currentStatus == 'leave',
                  activeBgColor: AppColors.warning,
                  onTap: () {
                    if (isSessionLockedOrMarked) {
                      AppToast.show(
                        context,
                        'Session already submitted. Go to Attendance Corrections to update.',
                        type: ToastType.warning,
                      );
                      return;
                    }
                    ref
                        .read(attendanceMarkingProvider.notifier)
                        .setStudentStatus(student.tenantStudentId, 'leave');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceButton({
    required String label,
    required String status,
    required bool isSelected,
    required Color activeBgColor,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: label,
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? activeBgColor : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? activeBgColor : AppColors.borderDefault,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(AttendanceMarkingState state) {
    if (state.hasExistingSession) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surfaceDefault,
          border: Border(top: BorderSide(color: AppColors.borderDefault)),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        'Attendance marked for ${state.sessionDate} (${state.presentCount} Present, ${state.absentCount} Absent)',
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              OutlinedButton.icon(
                onPressed: () => context.go(Routes.tenantAttendanceCorrections),
                icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                label: const Text('Corrections'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceDefault,
        border: Border(top: BorderSide(color: AppColors.borderDefault)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, -4),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 600;

            final summaryColumn = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Marked: ${state.presentCount + state.absentCount + state.leaveCount} of ${state.totalStudents}',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Date: ${state.sessionDate} • ${state.attendancePercentage.toStringAsFixed(1)}% Present',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            );

            final submitButton = ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              onPressed: state.submitting || state.roster.isEmpty
                  ? null
                  : _confirmAndSubmit,
              icon: state.submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(
                state.submitting ? 'Submitting...' : 'Submit Attendance',
                style: AppTypography.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            );

            if (isNarrow) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  summaryColumn,
                  const SizedBox(height: AppSpacing.s2),
                  submitButton,
                ],
              );
            }

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: summaryColumn),
                const SizedBox(width: AppSpacing.s3),
                submitButton,
              ],
            );
          },
        ),
      ),
    );
  }
}
