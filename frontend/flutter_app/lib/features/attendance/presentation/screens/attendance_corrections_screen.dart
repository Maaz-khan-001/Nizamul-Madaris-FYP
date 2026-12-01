import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/attendance_dto.dart';
import '../providers/attendance_providers.dart';

class AttendanceCorrectionsScreen extends ConsumerStatefulWidget {
  const AttendanceCorrectionsScreen({super.key});

  @override
  ConsumerState<AttendanceCorrectionsScreen> createState() =>
      _AttendanceCorrectionsScreenState();
}

class _AttendanceCorrectionsScreenState
    extends ConsumerState<AttendanceCorrectionsScreen> {
  String? _selectedTrack;
  String? _selectedSessionId;
  final TextEditingController _reasonController = TextEditingController();
  final Map<String, String> _modifiedStatuses = {};
  bool _saving = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = AttendanceSessionsFilter(trackType: _selectedTrack);

    final recentSessionsAsync = ref.watch(
      attendanceSessionsListProvider(filter),
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantAttendanceAnalytics,
            titleEn: 'Attendance Corrections',
            titleUr: 'حاضری میں تصحیح',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTrackSegmented(),
                  const SizedBox(height: AppSpacing.s4),

                  recentSessionsAsync.when(
                    data: (paged) {
                      final sessions = paged.items;
                      if (sessions.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(AppSpacing.s6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDefault,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderDefault),
                          ),
                          alignment: Alignment.center,
                          child: const Column(
                            children: [
                              Icon(
                                Icons.event_note_outlined,
                                size: 40,
                                color: AppColors.textTertiary,
                              ),
                              SizedBox(height: AppSpacing.s2),
                              Text(
                                'No attendance sessions recorded yet / کوئی سیشن موجود نہیں',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        );
                      }

                      final effectiveSessionId =
                          (_selectedSessionId != null &&
                              sessions.any((s) => s.id == _selectedSessionId))
                          ? _selectedSessionId
                          : sessions.first.id;

                      return Container(
                        padding: const EdgeInsets.all(AppSpacing.s3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDefault,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderDefault),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Select Session / سیشن منتخب کریں',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: effectiveSessionId,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              items: sessions.map((s) {
                                final label = _formatSessionTitle(s);
                                return DropdownMenuItem<String>(
                                  value: s.id,
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedSessionId = val;
                                  _modifiedStatuses.clear();
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => Container(
                      height: 120,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                    error: (err, _) => Text('Error loading sessions: $err'),
                  ),
                  const SizedBox(height: AppSpacing.s4),

                  if (_selectedSessionId != null) ...[
                    _buildSessionDetailEditor(_selectedSessionId!),
                  ],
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
        _selectedSessionId = null;
        _modifiedStatuses.clear();
      }),
    );
  }

  String _formatSessionTitle(AttendanceSessionDto s) {
    return '';
  }

  Widget _buildSessionDetailEditor(String sessionId) {
    final detailAsync = ref.watch(attendanceSessionDetailProvider(sessionId));

    return detailAsync.when(
      data: (session) {
        final entries = session.entries;
        if (entries.isEmpty) {
          return const Center(
            child: Text('No student records in this session.'),
          );
        }

        final className = session.darjaName?.isNotEmpty == true
            ? session.darjaName!
            : (session.schoolClassName?.isNotEmpty == true
                  ? session.schoolClassName!
                  : session.trackType.toUpperCase());

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s3),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${session.sessionDate} • $className',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    'Status: ${session.status.toUpperCase()}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: session.status == 'locked'
                          ? const Color(0xFF7C3AED)
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s3),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final entry = entries[idx];
                final currentStatus =
                    _modifiedStatuses[entry.tenantStudentId] ?? entry.status;

                return Container(
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDefault,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: currentStatus != entry.status
                          ? AppColors.primary
                          : AppColors.borderDefault,
                      width: currentStatus != entry.status ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              entry.studentName.isNotEmpty
                                  ? entry.studentName
                                  : (entry.studentNameUr.isNotEmpty
                                        ? entry.studentNameUr
                                        : 'Student (طالب علم)'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (currentStatus != entry.status)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: const Text(
                                'Modified',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (session.subjectName != null &&
                          session.subjectName!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Subject: ${session.subjectName}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _buildCorrectionButton(
                              label: 'Present',
                              isSelected: currentStatus == 'present',
                              color: AppColors.success,
                              onTap: () {
                                setState(() {
                                  _modifiedStatuses[entry.tenantStudentId] =
                                      'present';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildCorrectionButton(
                              label: 'Absent',
                              isSelected: currentStatus == 'absent',
                              color: AppColors.error,
                              onTap: () {
                                setState(() {
                                  _modifiedStatuses[entry.tenantStudentId] =
                                      'absent';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildCorrectionButton(
                              label: 'Leave',
                              isSelected: currentStatus == 'leave',
                              color: AppColors.warning,
                              onTap: () {
                                setState(() {
                                  _modifiedStatuses[entry.tenantStudentId] =
                                      'leave';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.s4),

            TextField(
              key: const Key('attendance_correction_reason'),
              controller: _reasonController,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText:
                    '${AppStrings.attendanceCorrectionReason.en} / ${AppStrings.attendanceCorrectionReason.ur}',
              ),
            ),
            const SizedBox(height: AppSpacing.s3),

            FilledButton.icon(
              onPressed: _saving ? null : () => _saveCorrections(session),
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check, size: 18),
              label: const Text('Save Corrections'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (err, _) => Text('Failed to load session details: $err'),
    );
  }

  Widget _buildCorrectionButton({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : AppColors.borderDefault,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Future<void> _saveCorrections(AttendanceSessionDto session) async {}
}
