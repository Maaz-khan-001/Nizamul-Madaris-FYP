import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/teacher_dto.dart';
import '../providers/teacher_providers.dart';
import '../widgets/teacher_avatar.dart';
import '../widgets/teacher_subpage_header.dart';

class TeacherViewProfileScreen extends ConsumerWidget {
  const TeacherViewProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(teacherProfileProvider);

    return TeacherSubpageScaffold(
      header: const TeacherSubpageHeader(
        fallbackRoute: Routes.teacherDashboard,
        titleEn: 'My Profile',
        titleUr: 'میرا پروفائل',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: profileAsync.when(
          data: (profile) => _ProfileBody(profile: profile),
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 120),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 80),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    'Failed to load profile',
                    style: AppTypography.h4.copyWith(color: AppColors.error),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'پروفائل لوڈ نہیں ہو سکا',
                    style: AppTypography.urduBody.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  ElevatedButton.icon(
                    onPressed: () => ref.invalidate(teacherProfileProvider),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile});
  final TeacherProfileDto? profile;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final isApproved = p?.status == 'approved';
    final isFrozen = p?.status == 'frozen';
    final isAvailable = p?.availability ?? true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.s6),
          decoration: BoxDecoration(
            color: AppColors.surfaceCanvas,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderDefault),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  _StatusBadge(
                    label: isFrozen
                        ? 'Frozen'
                        : isApproved
                        ? 'Approved'
                        : 'Pending Review',
                    icon: isFrozen
                        ? Icons.lock
                        : isApproved
                        ? Icons.verified
                        : Icons.hourglass_top,
                    color: isFrozen
                        ? AppColors.error
                        : isApproved
                        ? AppColors.success
                        : AppColors.warning,
                    bgColor: isFrozen
                        ? AppColors.errorSubtle
                        : isApproved
                        ? AppColors.successSubtle
                        : AppColors.warningSubtle,
                  ),
                  _StatusBadge(
                    label: isAvailable ? 'Available' : 'Unavailable',
                    color: isAvailable
                        ? AppColors.info
                        : AppColors.textSecondary,
                    bgColor: isAvailable
                        ? AppColors.infoSubtle
                        : AppColors.surfaceSunken,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TeacherAvatar(profile: p, size: 64),
                  const SizedBox(width: AppSpacing.s4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p?.fullName ?? 'Teacher',
                          style: AppTypography.h2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if ((p?.fullNameUr ?? '').isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            p!.fullNameUr,
                            style: AppTypography.h4.copyWith(
                              color: AppColors.primary,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                        if ((p?.publicId ?? '').isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            'Teacher ID: ${p!.publicId}',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),

              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  if ((p?.locationLabel ?? '').isNotEmpty)
                    _MetaPill(
                      icon: Icons.location_on_outlined,
                      label: p!.locationLabel!,
                    ),
                  if ((p?.maslakName ?? '').isNotEmpty)
                    _MetaPill(
                      icon: Icons.mosque_outlined,
                      label: p!.maslakName!.toUpperCase(),
                    ),
                  _MetaPill(
                    icon: Icons.work_history_outlined,
                    label: '${p?.yearsExperience ?? 0} years exp',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.go(Routes.teacherProfileEdit),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profile'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s6),

        _SectionCard(
          titleEn: 'Identity & Location',
          titleUr: 'شناخت اور مقام',
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _InfoRow(
                    label: 'Full Name',
                    value: p?.fullName ?? '—',
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                if ((p?.fullNameUr ?? '').isNotEmpty)
                  Expanded(
                    child: _InfoRow(
                      label: 'Name (Urdu)',
                      value: p!.fullNameUr,
                      isUrdu: true,
                    ),
                  )
                else
                  const Spacer(),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _InfoRow(
                    label: 'Location',
                    value: p?.locationLabel ?? '—',
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: _InfoRow(label: 'Maslak', value: p?.maslakName ?? '—'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),

        _SectionCard(
          titleEn: 'Professional Details',
          titleUr: 'پیشہ ورانہ تفصیلات',
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _InfoRow(
                    label: 'Qualifications',
                    value: p?.qualifications ?? '—',
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: _InfoRow(
                    label: 'Years of Experience',
                    value: '${p?.yearsExperience ?? 0}',
                  ),
                ),
              ],
            ),
            if ((p?.subjectNames ?? []).isNotEmpty)
              _ChipRow(label: 'Subjects', values: p!.subjectNames),
            if ((p?.bio ?? '').isNotEmpty)
              _InfoRow(label: 'Bio', value: p!.bio, isMultiLine: true),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),

        _SectionCard(
          titleEn: 'Availability & Visibility',
          titleUr: 'دستیابی اور نمائش',
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _InfoRow(
                    label: 'Available for positions',
                    value: isAvailable ? 'Yes ✓' : 'No',
                    valueColor: isAvailable
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: _InfoRow(
                    label: 'Profile Status',
                    value: p?.status.toUpperCase() ?? 'PENDING',
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),

        _SectionCard(
          titleEn: 'Credential Documents',
          titleUr: 'اسناد و دستاویزات',
          trailing: TextButton(
            onPressed: () => context.go(Routes.teacherCredentials),
            child: const Text('View all →'),
          ),
          children: [
            if (p?.credentials.isEmpty ?? true)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                child: Center(
                  child: Text(
                    'No credentials uploaded yet',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              ...p!.credentials.map(
                (cred) => _CredentialTile(credential: cred),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.bgColor,
    this.icon,
  });
  final String label;
  final Color color;
  final Color bgColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.s1),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.s1),
          Flexible(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.titleEn,
    required this.titleUr,
    required this.children,
    this.trailing,
  });
  final String titleEn;
  final String titleUr;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tr = trailing;
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titleEn, style: AppTypography.h4),
                    Text(
                      titleUr,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
                // ignore: use_null_aware_elements
                if (tr != null) tr,
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isUrdu = false,
    this.isMultiLine = false,
    this.valueColor,
  });
  final String label;
  final String value;
  final bool isUrdu;
  final bool isMultiLine;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            value,
            style: AppTypography.body.copyWith(
              color: valueColor ?? AppColors.textPrimary,
            ),
            textDirection: isUrdu ? TextDirection.rtl : null,
            maxLines: isMultiLine ? 10 : 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.label, required this.values});
  final String label;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: values
                .map(
                  (v) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      v,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _CredentialTile extends StatelessWidget {
  const _CredentialTile({required this.credential});
  final TeacherCredentialDto credential;

  @override
  Widget build(BuildContext context) {
    final isApproved = credential.status == 'approved';
    final isPending =
        credential.status == 'pending_review' || credential.status == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s2),
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: Icon(
              Icons.description_outlined,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  credential.credentialType.isNotEmpty
                      ? credential.credentialType
                      : 'Document',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Version ${credential.versionNumber} · ${credential.status}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isApproved
                ? Icons.check_circle
                : isPending
                ? Icons.hourglass_top
                : Icons.cancel,
            color: isApproved
                ? AppColors.success
                : isPending
                ? AppColors.warning
                : AppColors.error,
            size: 18,
          ),
        ],
      ),
    );
  }
}
