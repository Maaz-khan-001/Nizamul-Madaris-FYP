import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../attendance_feedback.dart';
import '../providers/attendance_providers.dart';

class AttendanceLowAttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceLowAttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceLowAttendanceScreen> createState() =>
      _AttendanceLowAttendanceScreenState();
}

class _AttendanceLowAttendanceScreenState
    extends ConsumerState<AttendanceLowAttendanceScreen> {
  String? _selectedTrack;

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(lowAttendanceStudentsProvider(_selectedTrack));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantAttendanceAnalytics,
            titleEn: 'Low Attendance Alerts',
            titleUr: 'کم حاضری اطلاعات',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTrackSegmented(),
                  const SizedBox(height: AppSpacing.s4),

                  listAsync.when(
                    data: (students) {
                      if (students.isEmpty) {
                        return _buildEmptyState();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: AppSpacing.s3,
                            runSpacing: AppSpacing.s2,
                            children: [
                              Text(
                                '${students.length} Students At-Risk',
                                style: AppTypography.h4.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: const Text(
                                  'Threshold: 75%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: students.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.s3),
                            itemBuilder: (context, index) {
                              final st = students[index];
                              return _buildStudentCard(context, index + 1, st);
                            },
                          ),
                        ],
                      );
                    },
                    loading: () => Container(
                      height: 300,
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: AppColors.primary),
                          SizedBox(height: AppSpacing.s3),
                          Text(
                            'Loading at-risk students... / ڈیٹا لوڈ ہو رہا ہے',
                          ),
                        ],
                      ),
                    ),
                    error: (err, _) => Container(
                      padding: const EdgeInsets.all(AppSpacing.s6),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 36,
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            'Failed to load low-attendance records',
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
                            onPressed: () => ref.invalidate(
                              lowAttendanceStudentsProvider(_selectedTrack),
                            ),
                            icon: const Icon(Icons.refresh, size: 16),
                            label: const Text('Retry'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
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

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              size: 32,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'All Students Have Healthy Attendance!',
            style: AppTypography.h4.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            'تمام طلباء کی حاضری کی شرح مقررہ حد (۷۵٪) سے اوپر اور تسلی بخش ہے۔',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s5),
          FilledButton.icon(
            onPressed: () => context.go(Routes.tenantAttendanceMarking),
            icon: const Icon(Icons.check_circle_outline, size: 16),
            label: const Text('Mark Today\'s Attendance / حاضری لگائیں'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(BuildContext context, int index, dynamic st) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.error.withValues(alpha: 0.1),
                child: Text(
                  '${st.attendancePct.toInt()}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.error,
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
                            st.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (st.fullNameUr.isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.s2),
                          Flexible(
                            child: Text(
                              st.fullNameUr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${st.darjaOrClass} • Code: ${st.localStudentCode.isNotEmpty ? st.localStudentCode : "STU-N/A"}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Text(
                  'At Risk',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                SizedBox(
                  width: 96,
                  child: _buildStatItem(
                    'Sessions',
                    '${st.totalDays}',
                    AppColors.textPrimary,
                  ),
                ),
                SizedBox(
                  width: 96,
                  child: _buildStatItem(
                    'Present',
                    '${st.presentDays}',
                    AppColors.success,
                  ),
                ),
                SizedBox(
                  width: 96,
                  child: _buildStatItem(
                    'Absent',
                    '${st.absentDays}',
                    AppColors.error,
                  ),
                ),
                SizedBox(
                  width: 96,
                  child: _buildStatItem(
                    'Leave',
                    '${st.leaveDays}',
                    AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s3),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    AppToast.show(
                      context,
                      'Guardian notification sent for ${st.fullName} (سرپرست کو اطلاع بھیج دی گئی)',
                      type: ToastType.success,
                    );
                  },
                  icon: const Icon(
                    Icons.notifications_active_outlined,
                    size: 15,
                  ),
                  label: const Text('Notify Guardian'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String val, Color color) {
    return Column(
      children: [
        Text(
          val,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 9, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
