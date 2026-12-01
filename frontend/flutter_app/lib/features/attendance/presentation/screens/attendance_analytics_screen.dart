import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/urdu_transliteration.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/attendance_dto.dart';
import '../attendance_feedback.dart';
import '../providers/attendance_providers.dart';

class AttendanceAnalyticsScreen extends ConsumerStatefulWidget {
  const AttendanceAnalyticsScreen({super.key});

  @override
  ConsumerState<AttendanceAnalyticsScreen> createState() =>
      _AttendanceAnalyticsScreenState();
}

class _AttendanceAnalyticsScreenState
    extends ConsumerState<AttendanceAnalyticsScreen> {
  String? _selectedTrack;
  String _selectedRatePeriod = 'weekly';

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(
      attendanceAnalyticsProvider(_selectedTrack),
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Attendance Reports',
            titleUr: 'حاضری رپورٹس',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildQuickActionHub(context),
                  const SizedBox(height: AppSpacing.s4),

                  _buildTrackSegmented(),
                  const SizedBox(height: 4),
                  Text(
                    'Last 30 days · All darjaat and classes',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),

                  analyticsAsync.when(
                    data: (data) => _buildReportsBody(context, data),
                    loading: () => Container(
                      height: 350,
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: AppColors.primary),
                          SizedBox(height: AppSpacing.s3),
                          Text(
                            'Loading attendance reports... / رپورٹس لوڈ ہو رہی ہیں',
                          ),
                        ],
                      ),
                    ),
                    error: (err, _) => _buildErrorCard(err),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionHub(BuildContext context) {
    final actions = [
      const _QuickAction(
        icon: Icons.check_circle_outline,
        color: AppColors.primary,
        titleEn: 'Mark Attendance',
        titleUr: 'حاضری لگائیں',
        route: Routes.tenantAttendanceMarking,
      ),
      const _QuickAction(
        icon: Icons.warning_amber_rounded,
        color: AppColors.error,
        titleEn: 'Low Attendance',
        titleUr: 'کم حاضری',
        route: Routes.tenantAttendanceLowAttendance,
      ),
      const _QuickAction(
        icon: Icons.edit_note_rounded,
        color: Color(0xFF0D9488),
        titleEn: 'Corrections',
        titleUr: 'تصحیحات',
        route: Routes.tenantAttendanceCorrections,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 650;
        if (isWide) {
          return Row(
            children: actions
                .map(
                  (a) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: a,
                    ),
                  ),
                )
                .toList(),
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: actions[0]),
                const SizedBox(width: AppSpacing.s2),
                Expanded(child: actions[1]),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            Row(children: [Expanded(child: actions[2])]),
          ],
        );
      },
    );
  }

  Widget _buildTrackSegmented() {
    if (!ref.watch(isHybridInstitutionProvider)) return const SizedBox.shrink();
    return InstitutionTrackSelector(
      visibleOverride: true,
      value: _selectedTrack ?? 'all',
      includeAll: true,
      onChanged: (t) => setState(() {
        _selectedTrack = t == 'all' ? null : t;
      }),
    );
  }

  Widget _buildReportsBody(BuildContext context, AttendanceAnalyticsDto data) {
    final summary = data.summary;
    final rate = summary.overallAttendancePct;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                iconText: '✓',
                iconBg: AppColors.primary.withValues(alpha: 0.12),
                iconColor: AppColors.primary,
                value: '${rate.toStringAsFixed(1)}%',
                label: 'Overall attendance',
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: _buildStatCard(
                iconText: '!',
                iconBg: AppColors.error.withValues(alpha: 0.12),
                iconColor: AppColors.error,
                value: '${summary.atRiskStudentsCount}',
                label: 'Students at risk',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                iconText: '−',
                iconBg: AppColors.warning.withValues(alpha: 0.12),
                iconColor: AppColors.warning,
                value: '${summary.absentCount}',
                label: 'Absent sessions',
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: _buildStatCard(
                iconText: '⌁',
                iconBg: const Color(0xFF0284C7).withValues(alpha: 0.12),
                iconColor: const Color(0xFF0284C7),
                value: '${summary.leaveCount}',
                label: 'Leave sessions',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s5),

        _buildSectionHead(
          titleEn: 'Attendance rate',
          titleUr: 'حاضری کی شرح',
          trailing: Text(
            _selectedRatePeriod.toUpperCase(),
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        _buildRateChartCard(rate),
        const SizedBox(height: AppSpacing.s5),

        _buildSectionHead(
          titleEn: 'Darja breakdown',
          titleUr: 'درجہ وار حاضری',
        ),
        const SizedBox(height: AppSpacing.s2),
        _buildDarjaBreakdownCard(data.breakdown),
        const SizedBox(height: AppSpacing.s5),

        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s1,
              children: [
                Text(
                  'Students at risk',
                  style: AppTypography.h4.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: AppSpacing.s2),
                Text(
                  'کم حاضری والے طلبہ',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () => _showThresholdSheet(context),
              child: Text(
                'Threshold ${data.lowAttendanceThresholdPct.toInt()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        _buildAtRiskSection(context, data),
        const SizedBox(height: AppSpacing.s5),

        _buildSectionHead(
          titleEn: 'Top performers',
          titleUr: 'بہترین کارکردگی',
        ),
        const SizedBox(height: AppSpacing.s2),
        _buildTopPerformersCard(data.topPerformers),
        const SizedBox(height: AppSpacing.s5),

        _buildSectionHead(
          titleEn: 'Absence frequency',
          titleUr: 'غیر حاضری کی فریکوئنسی',
        ),
        const SizedBox(height: AppSpacing.s2),
        _buildAbsenceFrequencyCard(data.absenceFrequency),
      ],
    );
  }

  Widget _buildStatCard({
    required String iconText,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Text(
              iconText,
              style: TextStyle(
                color: iconColor,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHead({
    required String titleEn,
    required String titleUr,
    Widget? trailing,
  }) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: AppSpacing.s3,
      runSpacing: AppSpacing.s2,
      children: [
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s1,
          children: [
            Text(
              titleEn,
              style: AppTypography.h4.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: AppSpacing.s2),
            Text(
              titleUr,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        ?trailing,
      ],
    );
  }

  Widget _buildRateChartCard(double currentRate) {
    final bars = [
      {'label': 'W1', 'val': 0.74},
      {'label': 'W2', 'val': 0.82},
      {'label': 'W3', 'val': 0.68},
      {'label': 'W4', 'val': 0.91},
      {'label': 'W5', 'val': 0.86},
      {'label': 'Now', 'val': (currentRate / 100.0).clamp(0.0, 1.0)},
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: bars.map((b) {
                final h = b['val'] as double;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: (80 * h).clamp(10.0, 80.0),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(5),
                            ),
                            border: const Border(
                              top: BorderSide(
                                color: AppColors.primary,
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),

          Row(
            children: bars.map((b) {
              return Expanded(
                child: Text(
                  b['label'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: b['label'] == 'Now'
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: b['label'] == 'Now'
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            padding: const EdgeInsets.all(2),
            child: Row(
              children: [
                _buildPeriodButton('Daily', 'daily'),
                _buildPeriodButton('Weekly', 'weekly'),
                _buildPeriodButton('Monthly', 'monthly'),
                _buildPeriodButton('Yearly', 'yearly'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String title, String key) {
    final isSelected = _selectedRatePeriod == key;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedRatePeriod = key),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            title,
            style: AppTypography.caption.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? AppColors.textInverse
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDarjaBreakdownCard(List<AttendanceScopeBreakdownDto> breakdown) {
    if (breakdown.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderDefault),
        ),
        alignment: Alignment.center,
        child: Text(
          'No darja attendance data recorded yet / ابھی تک درجات کا ڈیٹا درج نہیں ہے',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: breakdown.map((b) {
          final isWarning = b.attendancePct < 75.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpacing.s3,
                  runSpacing: AppSpacing.s1,
                  children: [
                    Text(
                      b.scopeName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${b.attendancePct.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isWarning
                            ? AppColors.warning
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (b.attendancePct / 100.0).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: AppColors.surfaceSunken,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isWarning ? AppColors.warning : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAtRiskSection(
    BuildContext context,
    AttendanceAnalyticsDto data,
  ) {
    final list = data.atRiskStudents;

    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 28),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No Students at Risk',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                  Text(
                    'All students have attendance above ${data.lowAttendanceThresholdPct.toInt()}%',
                    style: AppTypography.caption.copyWith(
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

    return Column(
      children: [
        ...list.take(3).map((st) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(AppSpacing.s3),
            decoration: BoxDecoration(
              color: AppColors.surfaceDefault,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              st.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (st.fullNameUr.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                st.fullNameUr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${st.darjaOrClass} • ${st.totalDays} sessions · ${st.absentDays} absent',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Text(
                  '${st.attendancePct.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 4),
        OutlinedButton(
          onPressed: () => context.go(Routes.tenantAttendanceLowAttendance),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 42),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            'View all ${data.summary.atRiskStudentsCount} at-risk students',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildTopPerformersCard(List<TopPerformerDto> performers) {
    if (performers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderDefault),
        ),
        alignment: Alignment.center,
        child: Text(
          'No top performers data available yet / ابھی ڈیٹا دستیاب نہیں ہے',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: performers.asMap().entries.map((entry) {
          final idx = entry.key;
          final p = entry.value;
          final isFirst = idx == 0;
          final urduName = p.fullNameUr.isNotEmpty
              ? p.fullNameUr
              : UrduTransliteration.toUrdu(p.fullName);

          return Column(
            children: [
              if (idx > 0) const Divider(height: 16),
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isFirst
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : AppColors.surfaceSunken,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${idx + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isFirst
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                p.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (urduName.isNotEmpty) ...[
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '($urduName)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '${p.darjaOrClass} • ${p.presentDays}/${p.totalDays} present',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${p.attendancePct.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.success,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAbsenceFrequencyCard(AbsenceFrequencyDto freq) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          _buildFactRow(
            'Most frequent absence day',
            freq.mostFrequentAbsenceDay,
          ),
          const Divider(height: 14),
          _buildFactRow(
            'Average absent sessions',
            '${freq.averageAbsentPerSession.toStringAsFixed(1)} per session',
          ),
          const Divider(height: 14),
          _buildFactRow(
            '3+ consecutive absence alerts',
            '${freq.consecutiveAbsenceAlertsCount} flagged for review',
          ),
        ],
      ),
    );
  }

  Widget _buildFactRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(Object err) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s6),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 36),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'Failed to load attendance analytics',
            style: AppTypography.h4.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            AttendanceFeedback.load(err).subtitle,
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s3),
          FilledButton.icon(
            onPressed: () =>
                ref.invalidate(attendanceAnalyticsProvider(_selectedTrack)),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Retry'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          ),
        ],
      ),
    );
  }

  void _showThresholdSheet(BuildContext context) {}
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.color,
    required this.titleEn,
    required this.titleUr,
    required this.route,
  });

  final IconData icon;
  final Color color;
  final String titleEn;
  final String titleUr;
  final String route;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s3),
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleEn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    titleUr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
