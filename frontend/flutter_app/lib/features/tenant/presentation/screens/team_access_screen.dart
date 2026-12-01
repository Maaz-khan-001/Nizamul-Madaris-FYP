import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../localization/app_strings.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/repositories/team_access_repository.dart';
import '../providers/module2_notifier.dart';
import '../module2_feedback.dart';
import '../providers/team_access_providers.dart';
import '../widgets/tenant_layout.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/utils/urdu_error_message.dart';

class TeamAccessScreen extends ConsumerWidget {
  const TeamAccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    final auth = ref.watch(authStateProvider).asData?.value;
    final isOwner =
        rbac.isOwnerAdmin ||
        (auth is Authenticated &&
            (auth.user.isInstitutionOwner ||
                auth.user.tenantRole == 'owner_admin'));
    if (!isOwner) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Team Access',
            titleUr: 'عملے کی رسائی',
          ),
          Expanded(
            child: AppEmptyState(
              title: 'Owner access required',
              subtitle: 'Only the institution owner can manage team access.',
              icon: Icons.admin_panel_settings_outlined,
            ),
          ),
        ],
      );
    }
    final data = ref.watch(teamAccessProvider);
    final darjas =
        ref
            .watch(registrationReferenceDataProvider)
            .asData
            ?.value
            .darjaLevels ??
        const <DarjaReferenceDto>[];
    final programmes =
        ref.watch(registrationReferenceDataProvider).asData?.value.programmes ??
        const <ReferenceItemDto>[];
    final classes =
        ref.watch(schoolClassListProvider).asData?.value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Team Access',
          titleUr: 'عملے کی رسائی',
        ),
        Expanded(
          child: TenantScrollBody(
            onRefresh: () async => ref.invalidate(teamAccessProvider),
            child: data.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.s8),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => AppErrorState(
                title: 'Could not load team access',
                subtitle: Module2Feedback.load(error, record: 'team access'),
                onRetry: () => ref.invalidate(teamAccessProvider),
              ),
              data: (access) {
                final owners = access.members
                    .where((m) => m.activeRole == 'owner_admin')
                    .toList();
                final members = access.members
                    .where((m) => m.activeRole != 'owner_admin')
                    .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _IntroCard(onInvite: () => _showInvite(context, ref)),
                    const SizedBox(height: AppSpacing.s5),
                    if (owners.isNotEmpty) ...[
                      Text('OWNER', style: AppTypography.h5),
                      const SizedBox(height: AppSpacing.s2),
                      ...owners.map((member) {
                        final grants = access.grants
                            .where((grant) => grant.subjectId == member.userId)
                            .toList();
                        return _MemberCard(
                          member: member,
                          grants: grants,
                          darjas: darjas,
                          programmes: programmes,
                          schoolClasses: classes,
                          onManage: () => _showManage(
                            context,
                            ref,
                            member: member,
                            grants: grants,
                            darjas: darjas,
                            programmes: programmes,
                            schoolClasses: classes,
                          ),
                        );
                      }),
                      const SizedBox(height: AppSpacing.s5),
                    ],
                    Text('TEAM MEMBERS', style: AppTypography.h5),
                    const SizedBox(height: AppSpacing.s2),
                    ...members.map((member) {
                      final grants = access.grants
                          .where((grant) => grant.subjectId == member.userId)
                          .toList();
                      return _MemberCard(
                        member: member,
                        grants: grants,
                        darjas: darjas,
                        programmes: programmes,
                        schoolClasses: classes,
                        onManage: () => _showManage(
                          context,
                          ref,
                          member: member,
                          grants: grants,
                          darjas: darjas,
                          programmes: programmes,
                          schoolClasses: classes,
                        ),
                      );
                    }),
                    if (members.isEmpty)
                      const AppEmptyState(
                        title: 'No team members yet',
                        subtitle:
                            'Invite a teacher using their registered email address.',
                        icon: Icons.group_add_outlined,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showInvite(BuildContext context, WidgetRef ref) async {}

  Future<void> _showManage(
    BuildContext context,
    WidgetRef ref, {
    required TeamMemberAccessDto member,
    required List<TeamPermissionGrantDto> grants,
    required List<DarjaReferenceDto> darjas,
    required List<ReferenceItemDto> programmes,
    required List<dynamic> schoolClasses,
  }) async {}
}

class _TransferOwnershipDialog extends StatefulWidget {
  const _TransferOwnershipDialog();

  @override
  State<_TransferOwnershipDialog> createState() =>
      _TransferOwnershipDialogState();
}

class _TransferOwnershipDialogState extends State<_TransferOwnershipDialog> {
  final _password = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.teamTransferConfirmTitle.en),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.teamTransferPrompt.ur,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: AppSpacing.s3),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(
              labelText: AppStrings.teamYourPassword.en,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          TextField(
            controller: _reason,
            decoration: InputDecoration(labelText: AppStrings.teamReason.en),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.teamCancel.en),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, (_password.text, _reason.text)),
          child: Text(AppStrings.teamTransferTitle.en),
        ),
      ],
    );
  }
}

class _InviteTeacherDialog extends ConsumerStatefulWidget {
  const _InviteTeacherDialog({required this.choices});
  final List<TeamRoleDto> choices;

  @override
  ConsumerState<_InviteTeacherDialog> createState() =>
      _InviteTeacherDialogState();
}

class _InviteTeacherDialogState extends ConsumerState<_InviteTeacherDialog> {
  final _email = TextEditingController();
  String _role = 'teacher';

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {}

  @override
  Widget build(BuildContext context) {
    final choices = widget.choices;
    return AlertDialog(
      title: const Text('Invite team member'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Use the teacher's registered email. Their name and phone are shown after they join.",
          ),
          const SizedBox(height: AppSpacing.s3),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Registered email'),
          ),
          const SizedBox(height: AppSpacing.s3),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Base role'),
            items: choices.isEmpty
                ? const [
                    DropdownMenuItem(value: 'teacher', child: Text('Teacher')),
                  ]
                : [
                    for (final r in choices)
                      DropdownMenuItem(value: r.code, child: Text(r.name)),
                  ],
            onChanged: (value) => setState(() => _role = value ?? _role),
          ),
          for (final r in choices.where((r) => r.code == _role)) ...[
            const SizedBox(height: AppSpacing.s2),
            Text(
              r.description,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              r.nameUr,
              textDirection: TextDirection.rtl,
              style: AppTypography.urduLabel,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _send, child: const Text('Send invite')),
      ],
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.onInvite});
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s4),
    decoration: BoxDecoration(
      color: AppColors.primarySubtle,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.primarySubtleBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            'عملے کی رسائی',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppTypography.urduBody.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          'اساتذہ کو صرف ضروری ذمہ داریوں کی رسائی دیں، مثلاً حاضری لگانا، نتائج درج کرنا یا فیس وصول کرنا۔ امتحان کی ترتیب، فیس میں تبدیلی، ریکارڈ منسوخ کرنا اور رپورٹس صرف ادارے کا منتظم سنبھالے گا۔',
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: AppTypography.urduLabel.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        FilledButton.icon(
          onPressed: onInvite,
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: const Text('Invite teacher'),
        ),
      ],
    ),
  );
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({
    required this.displayName,
    this.photoUrl,
    this.size = 52,
  });

  final String displayName;
  final String? photoUrl;
  final double size;

  String? get _resolvedUrl {
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final url = _resolvedUrl;
    if (url != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primarySubtleBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildFallback(),
          ),
        ),
      );
    }
    return _buildFallback();
  }

  Widget _buildFallback() {
    final trimmed = displayName.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySubtle,
        border: Border.all(color: AppColors.primarySubtleBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: initial.isNotEmpty
          ? Text(
              initial,
              style: AppTypography.h4.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.42,
              ),
            )
          : Icon(
              Icons.person_outline_rounded,
              color: AppColors.primary,
              size: size * 0.52,
            ),
    );
  }
}

String _formatScope({
  required String scopeType,
  required String? scopeId,
  required List<DarjaReferenceDto> darjas,
  required List<ReferenceItemDto> programmes,
  required List<dynamic> schoolClasses,
}) {
  return '';
}

({String title, IconData icon, Color color}) _permissionMeta(String code) {
  switch (code) {
    case 'attendance.mark':
      return (
        title: 'Mark Attendance',
        icon: Icons.how_to_reg_rounded,
        color: AppColors.primary,
      );
    case 'academic.results.submit':
      return (
        title: 'Darja Results',
        icon: Icons.workspace_premium_rounded,
        color: AppColors.info,
      );
    case 'school.result.submit':
      return (
        title: 'School Results',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF0D9488),
      );
    case 'fee.collection.manage':
      return (
        title: 'Fee Collection',
        icon: Icons.payments_rounded,
        color: AppColors.warning,
      );
    default:
      final clean = code.replaceAll('.', ' ').replaceAll('_', ' ');
      return (
        title: clean.isNotEmpty
            ? clean.substring(0, 1).toUpperCase() + clean.substring(1)
            : code,
        icon: Icons.verified_user_outlined,
        color: AppColors.primary,
      );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.grants,
    required this.darjas,
    required this.programmes,
    required this.schoolClasses,
    required this.onManage,
  });

  final TeamMemberAccessDto member;
  final List<TeamPermissionGrantDto> grants;
  final List<DarjaReferenceDto> darjas;
  final List<ReferenceItemDto> programmes;
  final List<dynamic> schoolClasses;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final isActive = member.status.toLowerCase() == 'active';
    final roleLabel = (member.activeRole ?? 'teacher')
        .replaceAll('_', ' ')
        .toUpperCase();

    final Map<String, List<TeamPermissionGrantDto>> groupedGrants = {};
    for (final grant in grants) {
      groupedGrants.putIfAbsent(grant.permissionCode, () => []).add(grant);
    }

    String computeConsolidatedScope(List<TeamPermissionGrantDto> groupGrants) {
      final hasAll = groupGrants.any(
        (g) => g.scopeType == 'ALL' || g.scopeId == null || g.scopeId!.isEmpty,
      );
      if (hasAll) {
        return 'All permitted levels';
      }
      final distinctScopes = <String>{};
      for (final g in groupGrants) {
        final text = _formatScope(
          scopeType: g.scopeType,
          scopeId: g.scopeId,
          darjas: darjas,
          programmes: programmes,
          schoolClasses: schoolClasses,
        );
        distinctScopes.add(text);
      }
      return distinctScopes.isNotEmpty
          ? distinctScopes.join(', ')
          : 'All permitted levels';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MemberAvatar(
                  displayName: member.displayName.isNotEmpty
                      ? member.displayName
                      : member.email,
                  photoUrl: member.photoUrl,
                  size: 52,
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.displayName.isNotEmpty
                            ? member.displayName
                            : member.email,
                        style: AppTypography.h5.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (member.activeRole != 'owner_admin')
                        Row(
                          children: [
                            const Icon(
                              Icons.email_outlined,
                              size: 13,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                member.email,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      if (member.phone.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.phone_outlined,
                              size: 13,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              member.phone,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 6),

                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySubtle,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: AppColors.primarySubtleBorder,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  size: 12,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  roleLabel,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.successSubtle
                                  : AppColors.warningSubtle,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: isActive
                                    ? AppColors.success.withValues(alpha: 0.3)
                                    : AppColors.warning.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isActive
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isActive
                                      ? 'Active'
                                      : (member.status.isNotEmpty
                                            ? member.status
                                            : 'Pending'),
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isActive
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),

                if (member.activeRole != 'owner_admin')
                  OutlinedButton.icon(
                    onPressed: onManage,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      visualDensity: VisualDensity.compact,
                      side: const BorderSide(
                        color: AppColors.primarySubtleBorder,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(
                      Icons.tune_rounded,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      'Manage',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: AppSpacing.s3),
            Divider(
              height: 1,
              color: AppColors.borderDefault.withValues(alpha: 0.8),
            ),
            const SizedBox(height: AppSpacing.s3),

            Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  'GRANTED PERMISSIONS',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: groupedGrants.isNotEmpty
                        ? AppColors.primarySubtle
                        : AppColors.disabledBg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '${groupedGrants.length}',
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: groupedGrants.isNotEmpty
                          ? AppColors.primary
                          : AppColors.disabledText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),

            if (groupedGrants.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCanvas,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.borderDefault),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No custom permissions granted. Default role permissions apply.',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: groupedGrants.entries.map((entry) {
                  final permissionCode = entry.key;
                  final groupGrants = entry.value;
                  final meta = _permissionMeta(permissionCode);
                  final scopeText = computeConsolidatedScope(groupGrants);

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: AppSpacing.s2),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: meta.color.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: meta.color.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: meta.color.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(meta.icon, size: 15, color: meta.color),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                meta.title,
                                style: AppTypography.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                scopeText,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: meta.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: meta.color.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: meta.color,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Granted',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: meta.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _MemberAccessSheet extends ConsumerStatefulWidget {
  const _MemberAccessSheet({
    required this.member,
    required this.grants,
    required this.darjas,
    required this.programmes,
    required this.schoolClasses,
    required this.onChanged,
  });
  final TeamMemberAccessDto member;
  final List<TeamPermissionGrantDto> grants;
  final List<DarjaReferenceDto> darjas;
  final List<ReferenceItemDto> programmes;
  final List<dynamic> schoolClasses;
  final VoidCallback onChanged;

  @override
  ConsumerState<_MemberAccessSheet> createState() => _MemberAccessSheetState();
}

class _MemberAccessSheetState extends ConsumerState<_MemberAccessSheet> {
  late String _role;
  late String _permission;
  final Set<String> _scopes = {'ALL'};
  final _reason = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  List<TeamRoleDto> get _roleDefs =>
      ref.watch(teamRoleMatrixProvider).asData?.value ?? const [];

  TeamRoleDto? get _roleDef {
    for (final r in _roleDefs) {
      if (r.code == _role) return r;
    }
    return null;
  }

  List<(String, String)> get _availableTasks {
    final def = _roleDef;
    if (def == null) return _taskOptions;
    final codes = def.tasks.map((t) => t.code).toSet();
    return _taskOptions.where((t) => codes.contains(t.$1)).toList();
  }

  String get _perm {
    final tasks = _availableTasks;
    if (tasks.any((t) => t.$1 == _permission)) return _permission;
    return tasks.isEmpty ? _permission : tasks.first.$1;
  }

  String? _reasonOrToast() {
    return null;
  }

  TeamMemberAccessDto get _currentMember {
    return TeamMemberAccessDto.fromJson(const <String, dynamic>{});
  }

  static const _taskOptions = [
    ('attendance.mark', 'Mark attendance'),
    ('academic.results.submit', 'Enter results (Darja)'),
    ('school.result.submit', 'Enter results (school classes)'),
    ('fee.collection.manage', 'Collect fees'),
  ];

  Set<String> get _assignedPermissions =>
      _currentGrants.map((grant) => grant.permissionCode).toSet();

  bool get _roleChanged => _role != (_currentMember.activeRole ?? 'teacher');
  bool get _taskAlreadyAssigned => _assignedPermissions.contains(_perm);

  @override
  void initState() {
    super.initState();
    _role = widget.member.activeRole ?? 'teacher';
    _permission = _taskOptions
        .firstWhere(
          (task) => !_assignedPermissions.contains(task.$1),
          orElse: () => _taskOptions.first,
        )
        .$1;
  }

  List<TeamPermissionGrantDto> get _currentGrants {
    final teamAccess = ref.watch(teamAccessProvider).value;
    return teamAccess?.grants
            .where((g) => g.subjectId == widget.member.userId)
            .toList() ??
        widget.grants;
  }

  List<(String, String)> get _scopeOptions {
    return [];
  }

  Future<void> _addGrant() async {}

  Future<void> _saveRoleAndClose() async {}

  Future<void> _transferOwnership() async {}

  @override
  Widget build(BuildContext context) {
    final assignedPermissions = _currentGrants
        .map((grant) => grant.permissionCode)
        .toSet();
    final isOwner = _currentMember.activeRole == 'owner_admin';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s4,
          AppSpacing.s4,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.s4,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Manage ${widget.member.displayName.isEmpty ? widget.member.email : widget.member.displayName}',
                style: AppTypography.h3,
              ),
              const SizedBox(height: AppSpacing.s3),
              if (isOwner)
                const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.s3),
                  child: Row(
                    children: [
                      Icon(
                        Icons.admin_panel_settings,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: AppSpacing.s2),
                      Expanded(
                        child: Text(
                          'Institution Owner (Cannot change role here)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'Base role'),
                  items: [
                    for (final r in _roleDefs)
                      if (r.assignable || r.code == _currentMember.activeRole)
                        DropdownMenuItem(value: r.code, child: Text(r.name)),
                    if (_roleDefs.isEmpty)
                      DropdownMenuItem(
                        value: _role,
                        child: Text(_role.replaceAll('_', ' ')),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value != null) setState(() => _role = value);
                        },
                ),
              if (!isOwner && _roleDef != null) ...[
                const SizedBox(height: AppSpacing.s2),
                Text(
                  _roleDef!.nameUr,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduLabel,
                ),
                Text(
                  _roleDef!.description,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s3),
              TextField(
                controller: _reason,
                enabled: !_saving,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Reason for the change',
                ),
              ),
              if (_roleChanged) ...[
                const SizedBox(height: AppSpacing.s2),
                FilledButton.icon(
                  onPressed: _saving ? null : _saveRoleAndClose,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save role'),
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              Text('Add access', style: AppTypography.h5),
              const SizedBox(height: AppSpacing.s2),
              if (isOwner || _availableTasks.isEmpty)
                Text(
                  isOwner
                      ? AppStrings.teamOwnerFullAccess.ur
                      : AppStrings.teamRoleNeedsNoTasks.ur,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduLabel,
                )
              else ...[
                DropdownButtonFormField<String>(
                  key: ValueKey('task-$_role'),
                  initialValue: _perm,
                  decoration: const InputDecoration(labelText: 'Task'),
                  items: _availableTasks
                      .map(
                        (task) => DropdownMenuItem(
                          value: task.$1,
                          enabled: !assignedPermissions.contains(task.$1),
                          child: Text(
                            assignedPermissions.contains(task.$1)
                                ? '${task.$2} (already assigned)'
                                : task.$2,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                          _permission = value!;
                          _scopes
                            ..clear()
                            ..add('ALL');
                        }),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text('Applies to', style: AppTypography.caption),
                const SizedBox(height: AppSpacing.s1),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s1,
                  children: [
                    for (final option in _scopeOptions)
                      FilterChip(
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        label: Text(option.$2),
                        selected: _scopes.contains(option.$1),
                        onSelected: _saving
                            ? null
                            : (on) => setState(() {
                                if (option.$1 == 'ALL') {
                                  _scopes
                                    ..clear()
                                    ..add('ALL');
                                } else {
                                  _scopes.remove('ALL');
                                  on
                                      ? _scopes.add(option.$1)
                                      : _scopes.remove(option.$1);
                                  if (_scopes.isEmpty) _scopes.add('ALL');
                                }
                              }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s2),
                FilledButton.icon(
                  onPressed: _saving ? null : _addGrant,
                  icon: const Icon(Icons.add_task_outlined),
                  label: Text(_taskAlreadyAssigned ? 'Close' : 'Grant access'),
                ),
              ],
              if (!isOwner) ...[
                const SizedBox(height: AppSpacing.s4),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _transferOwnership,
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(AppStrings.teamTransferTitle.en),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              Text('Current access', style: AppTypography.h5),
              const SizedBox(height: AppSpacing.s2),
              ..._currentGrants.map((grant) {
                final meta = _permissionMeta(grant.permissionCode);
                final scopeText = _formatScope(
                  scopeType: grant.scopeType,
                  scopeId: grant.scopeId,
                  darjas: widget.darjas,
                  programmes: widget.programmes,
                  schoolClasses: widget.schoolClasses,
                );
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: meta.color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(meta.icon, size: 18, color: meta.color),
                  ),
                  title: Text(
                    meta.title,
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    scopeText,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove access',
                    icon: const Icon(
                      Icons.remove_circle_outline_rounded,
                      color: AppColors.error,
                    ),
                    onPressed: _saving
                        ? null
                        : () async {
                            final reason = _reasonOrToast();
                            if (reason == null) return;
                            setState(() => _saving = true);
                            try {
                              await ref
                                  .read(teamAccessRepositoryProvider)
                                  .revoke(grant.id, reason: reason);
                              ref.invalidate(teamAccessProvider);
                              widget.onChanged();
                            } on AppException catch (e) {
                              if (context.mounted) {
                                AppToast.show(
                                  context,
                                  urduErrorMessage(e),
                                  type: ToastType.error,
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                AppToast.show(
                                  context,
                                  urduErrorMessage(e),
                                  type: ToastType.error,
                                );
                              }
                            } finally {
                              if (mounted) setState(() => _saving = false);
                            }
                          },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
