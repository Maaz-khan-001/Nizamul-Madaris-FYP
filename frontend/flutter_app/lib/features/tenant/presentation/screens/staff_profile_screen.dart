import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../module2_feedback.dart';
import '../../data/models/module2_dto.dart';
import '../providers/module2_notifier.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_layout.dart';

class StaffProfileScreen extends ConsumerWidget {
  const StaffProfileScreen({super.key, required this.staffId, this.initial});

  final String staffId;
  final StaffAppointmentDto? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    final writeLocked =
        ref.watch(tenantProfileProvider).asData?.value?.isTenantWriteLocked ??
        false;
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final classAsync = ref.watch(schoolClassListProvider);

    if (!rbac.canViewStaffAndJobs) {
      return const AppErrorState(
        title: 'Access denied',
        subtitle: 'Staff profiles are not available for this role.',
      );
    }

    final staff = _resolveStaff(ref);
    if (staff == null) {
      final list = ref.watch(staffListProvider);
      if (list.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (list.hasError) {
        return AppErrorState(
          title: 'Could not load staff',
          subtitle: Module2Feedback.load(list.error, record: 'staff'),
          onRetry: () => ref.invalidate(staffListProvider),
        );
      }
      return const AppErrorState(
        title: 'Staff record not found',
        subtitle: 'Return to the staff list and try again.',
      );
    }

    final canEdit = rbac.canManageStaffAndJobs && !writeLocked;
    final urduName = staff.displayNameUrdu.trim().isNotEmpty
        ? staff.displayNameUrdu.trim()
        : _staffUrduName(
            displayName: staff.displayName,
            teacherFullName: staff.teacherProfileSummary?.fullName,
          );
    final maslak =
        (staff.maslakName ?? staff.teacherProfileSummary?.maslakName ?? '')
            .trim();
    final trackLabel = '${_titleCase(staff.assignedTrack)} Track';
    final subtitle = [trackLabel, if (maslak.isNotEmpty) maslak].join(' · ');

    return ColoredBox(
      color: AppColors.surfaceCanvas,
      child: refsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorState(
          title: 'Reference data unavailable',
          subtitle: Module2Feedback.load(e, record: 'reference data'),
        ),
        data: (refs) {
          final classes = classAsync.asData?.value ?? const <SchoolClassDto>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TenantSubpageHeader(
                fallbackRoute: Routes.tenantStaff,
                titleEn: staff.displayName,
                titleUr: urduName,
                subtitleEn:
                    (staff.teacherProfileSummary?.publicId ?? '').isNotEmpty
                    ? 'Staff ID: ${staff.teacherProfileSummary!.publicId}'
                    : null,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s3,
                    AppSpacing.s4,
                    AppSpacing.s8,
                  ),
                  children: [
                    _StaffHeroCard(
                      staff: staff,
                      urduName: urduName,
                      subtitle: subtitle,
                      onEdit: canEdit
                          ? () => context.go(
                              Routes.tenantStaffEdit(staff.id),
                              extra: staff,
                            )
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _PersonalInfoCard(
                      staff: staff,
                      capableSubjectNames: _resolveSubjectNames(
                        staff.capableSubjectIds,
                        refs.subjects,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _AcademicInfoCard(
                      staff: staff,
                      subjectNames: _resolveSubjectNames(
                        staff.assignedSubjectIds,
                        refs.subjects,
                      ),
                      darjaNames: _resolveDarjaNames(
                        staff.assignedDarjaIds,
                        refs.darjaLevels,
                      ),
                      classNames: _resolveClassNames(
                        staff.assignedClassIds,
                        classes,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  StaffAppointmentDto? _resolveStaff(WidgetRef ref) {
    return null;
  }
}

class _StaffHeroCard extends StatelessWidget {
  const _StaffHeroCard({
    required this.staff,
    required this.urduName,
    required this.subtitle,
    this.onEdit,
  });

  final StaffAppointmentDto staff;
  final String? urduName;
  final String subtitle;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final statusLabel = _titleCase(staff.status);
    final hasPhoto = (staff.photoUrl ?? '').isNotEmpty;

    return Material(
      color: AppColors.surfaceDefault,
      elevation: 4,
      shadowColor: const Color(0x14161B1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s5,
          AppSpacing.s4,
          AppSpacing.s5,
          AppSpacing.s6,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDefault,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.borderDefault),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  statusLabel.toUpperCase(),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            CircleAvatar(
              radius: 56,
              backgroundColor: AppColors.primarySubtle,
              backgroundImage: hasPhoto ? NetworkImage(staff.photoUrl!) : null,
              child: hasPhoto
                  ? null
                  : Text(
                      _initials(staff.displayName),
                      style: AppTypography.h1.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    staff.displayName,
                    style: AppTypography.h2,
                    textAlign: urduName == null
                        ? TextAlign.center
                        : TextAlign.left,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (urduName != null) ...[
                  const SizedBox(width: AppSpacing.s2),
                  Flexible(
                    child: Text(
                      urduName!,
                      style: AppTypography.urduHeading.copyWith(
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                subtitle,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onEdit != null) ...[
              const SizedBox(height: AppSpacing.s4),
              AppOutlineButton(
                primary: true,
                isSmall: true,
                label: 'Edit',
                icon: const Icon(Icons.edit_outlined, size: 16),
                onPressed: onEdit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PersonalInfoCard extends StatelessWidget {
  const _PersonalInfoCard({
    required this.staff,
    required this.capableSubjectNames,
  });

  final StaffAppointmentDto staff;
  final List<String> capableSubjectNames;

  @override
  Widget build(BuildContext context) {
    final teacher = staff.teacherProfileSummary;
    final location =
        (staff.locationLabel ?? teacher?.locationLabel ?? '').trim().isEmpty
        ? 'Not set'
        : (staff.locationLabel ?? teacher!.locationLabel!).trim();
    final maslak =
        (staff.maslakName ?? teacher?.maslakName ?? '').trim().isEmpty
        ? 'Not set'
        : (staff.maslakName ?? teacher!.maslakName!).trim();
    final phone = staff.contactPhone.trim().isEmpty
        ? 'Not set'
        : staff.contactPhone;
    final address = staff.address.trim().isEmpty ? 'Not set' : staff.address;
    final email = staff.contactEmail.trim().isEmpty
        ? 'Not set'
        : staff.contactEmail;
    final quals = staff.qualifications.trim().isEmpty
        ? 'Not set'
        : staff.qualifications;
    final bio = staff.bio.trim().isEmpty ? 'Not set' : staff.bio;
    final years = staff.yearsExperience > 0
        ? '${staff.yearsExperience}'
        : (teacher?.yearsExperience != null
              ? '${teacher!.yearsExperience}'
              : 'Not set');
    final urdu = staff.displayNameUrdu.trim().isEmpty
        ? '—'
        : staff.displayNameUrdu.trim();

    return _InfoCard(
      titleEn: 'Personal Info',
      titleUr:
          '\u{0630}\u{0627}\u{062a}\u{06cc} \u{0645}\u{0639}\u{0644}\u{0648}\u{0645}\u{0627}\u{062a}',
      children: [
        _SummaryRow(label: 'Name', value: staff.displayName),
        _SummaryRow(label: 'Name (Urdu)', value: urdu),
        _SummaryRow(label: 'Phone', value: phone),
        _SummaryRow(label: 'Address', value: address),
        _SummaryRow(label: 'Email', value: email),
        _SummaryRow(label: 'Location', value: location),
        _SummaryRow(label: 'Maslak', value: maslak),
        _SummaryRow(label: 'Qualifications', value: quals),
        _SummaryRow(label: 'Experience (years)', value: years),
        _SummaryRow(label: 'Bio', value: bio),
        _SummaryRow(
          label: 'Can teach',
          urduLabel:
              '\u{0645}\u{0636}\u{0627}\u{0645}\u{06cc}\u{0646} \u{062c}\u{0648} \u{067e}\u{0691}\u{06be}\u{0627} \u{0633}\u{06a9}\u{062a}\u{06d2} \u{06c1}\u{0648}',
          value: capableSubjectNames.isEmpty
              ? 'Not set'
              : capableSubjectNames.join(', '),
        ),
        _SummaryRow(
          label: 'Staff type',
          value: staff.isPlatformLinked
              ? 'Platform-Verified'
              : 'External/Unverified',
        ),
        _SummaryRow(label: 'Status', value: _titleCase(staff.status)),
        _SummaryRow(
          label: 'Joined',
          value: AppDateFormatter.formatDate(staff.startDate),
        ),
        _SummaryRow(
          label: 'Public visibility',
          value: staff.publicVisibility ? 'ON' : 'OFF',
          showDivider: false,
        ),
      ],
    );
  }
}

class _AcademicInfoCard extends StatelessWidget {
  const _AcademicInfoCard({
    required this.staff,
    required this.subjectNames,
    required this.darjaNames,
    required this.classNames,
  });

  final StaffAppointmentDto staff;
  final List<String> subjectNames;
  final List<String> darjaNames;
  final List<String> classNames;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      titleEn: 'Education & Academic',
      titleUr:
          '\u{062a}\u{0639}\u{0644}\u{06cc}\u{0645} \u{0648} \u{062a}\u{062f}\u{0631}\u{06cc}\u{0633}',
      children: [
        _SummaryRow(
          label: 'Track',
          value: '${_titleCase(staff.assignedTrack)} Track',
        ),
        _SummaryRow(
          label: 'Subjects',
          value: subjectNames.isEmpty
              ? 'Not assigned'
              : subjectNames.join(', '),
        ),
        _SummaryRow(
          label: 'Darjaat',
          value: darjaNames.isEmpty ? 'Not assigned' : darjaNames.join(', '),
        ),
        _SummaryRow(
          label: 'Classes',
          value: classNames.isEmpty ? 'Not assigned' : classNames.join(', '),
          showDivider: false,
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.titleEn,
    required this.titleUr,
    required this.children,
  });

  final String titleEn;
  final String titleUr;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      floating: true,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(titleEn, style: AppTypography.h5)),
              Text(
                titleUr,
                style: AppTypography.urduBody.copyWith(
                  color: AppColors.primary,
                ),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          ...children,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.urduLabel,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final String? urduLabel;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (urduLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        urduLabel!,
                        style: AppTypography.urduLabel.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: AppColors.borderDefault),
      ],
    );
  }
}

List<String> _resolveSubjectNames(
  List<String> ids,
  List<ReferenceItemDto> subjects,
) {
  final map = {for (final s in subjects) s.id: s.name};
  return ids.map((id) => map[id] ?? id).toList();
}

List<String> _resolveDarjaNames(
  List<String> ids,
  List<DarjaReferenceDto> darja,
) {
  final map = {for (final d in darja) d.id: d.name};
  return ids.map((id) => map[id] ?? id).toList();
}

List<String> _resolveClassNames(
  List<String> ids,
  List<SchoolClassDto> classes,
) {
  final map = {for (final c in classes) c.id: c.displayName};
  return ids.map((id) => map[id] ?? id).toList();
}

String _initials(String name) =>
    name.trim().isEmpty ? '?' : name.trim().substring(0, 1);

String? _staffUrduName({required String displayName, String? teacherFullName}) {
  final display = displayName.trim();
  if (_containsArabicScript(display)) return display;
  final fullName = (teacherFullName ?? '').trim();
  if (_containsArabicScript(fullName)) return fullName;
  return null;
}

bool _containsArabicScript(String value) =>
    RegExp(r'[\u0600-\u06FF]').hasMatch(value);

String _titleCase(String value) => value
    .split('_')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');
