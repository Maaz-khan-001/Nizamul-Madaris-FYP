import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/short_identifier.dart';
import '../../../../services/auth/auth_models.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../portfolio/data/models/portfolio_dto.dart';
import '../../../portfolio/presentation/providers/portfolio_providers.dart';
import '../../../student/presentation/widgets/student_avatar.dart';
import '../../../teacher/presentation/providers/teacher_providers.dart';
import '../../../teacher/presentation/widgets/teacher_avatar.dart';
import '../providers/auth_notifier.dart';

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StudentAccountHomeScreen();
  }
}

class TeacherHomeScreen extends ConsumerWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _AccountHomeScreen(
      title: 'Teacher',
      subtitle: 'Track account approval, notifications, and security.',
      primaryActionLabel: 'View Notifications',
      primaryActionIcon: Icons.notifications_outlined,
      onPrimaryAction: () => context.go(Routes.teacherNotifications),
    );
  }
}

class _StudentAccountHomeScreen extends ConsumerWidget {
  // ignore: unused_element
  const _StudentAccountHomeScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final user = auth is Authenticated ? auth.user : null;
    final portfolio = ref.watch(myPortfolioHomeProvider).asData?.value;
    final personalInfo = portfolio?.personalInfo;
    final linkedName = personalInfo?.fullName.trim() ?? '';
    final accountName = user?.fullName.trim() ?? '';
    final displayName = linkedName.isNotEmpty
        ? linkedName
        : accountName.isNotEmpty
        ? accountName
        : 'Student Account';
    final linkedUrduName = personalInfo?.fullNameUrdu?.trim() ?? '';
    final accountUrduName = user?.fullNameUrdu.trim() ?? '';
    final displayUrduName = linkedUrduName.isNotEmpty
        ? linkedUrduName
        : accountUrduName;
    final isLinked = personalInfo?.platformAccountLinked ?? false;

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myPortfolioHomeProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s6,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryHover, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: AppElevation.restingCard,
              ),
              child: Stack(
                children: [
                  PositionedDirectional(
                    end: -4,
                    top: -4,
                    child: Icon(
                      Icons.auto_stories_rounded,
                      size: 84,
                      color: AppColors.textInverse.withValues(alpha: 0.12),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final details = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textInverse.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s1),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.h4.copyWith(
                                    color: AppColors.textInverse,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (displayUrduName.isNotEmpty) ...[
                                const SizedBox(width: AppSpacing.s2),
                                Flexible(
                                  child: Text(
                                    displayUrduName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    textDirection: TextDirection.rtl,
                                    style: AppTypography.urduBody.copyWith(
                                      color: AppColors.textInverse,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.textInverse,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Text(
                              isLinked
                                  ? 'Student ID: ${(user?.publicId != null && user!.publicId.isNotEmpty) ? user.publicId : shortAccountIdentifier(user?.id ?? '', kind: 'STD')}'
                                  : 'Complete your student record link',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      );
                      final avatar = StudentAvatar(
                        fullName: displayName,
                        photoUrl: personalInfo?.photoUrl,
                        size: 68,
                      );
                      final stats = _heroStats(portfolio, isLinked);
                      final Widget top = constraints.maxWidth < 340
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                avatar,
                                const SizedBox(height: AppSpacing.s3),
                                details,
                              ],
                            )
                          : Row(
                              children: [
                                avatar,
                                const SizedBox(width: AppSpacing.s4),
                                Expanded(child: details),
                              ],
                            );
                      if (stats.isEmpty) return top;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          top,
                          const SizedBox(height: AppSpacing.s4),
                          Row(
                            children: [
                              for (var i = 0; i < stats.length; i++) ...[
                                if (i > 0) const SizedBox(width: AppSpacing.s2),
                                Expanded(child: _HeroStat(stat: stats[i])),
                              ],
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            if (!isLinked) ...[
              const SizedBox(height: AppSpacing.s4),
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.link_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Link your student record',
                            style: AppTypography.h5,
                          ),
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            'Use the CNIC/B-Form and date of birth saved by your institution to show your academic information here.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          AppOutlineButton(
                            label: 'Link record',
                            isSmall: true,
                            onPressed: () =>
                                context.go(Routes.studentRecordLink),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s4),
            _StatusCard(user: user),
            const SizedBox(height: AppSpacing.s5),
            Text('Continue learning', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.s1),
            Text(
              'Your study, discovery, and account tools in one place.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            ResponsiveCardGrid(
              phoneColumns: 2,
              tabletColumns: 3,
              desktopColumns: 3,
              minItemWidth: 140,
              spacing: AppSpacing.s3,
              runSpacing: AppSpacing.s3,
              children: [
                _StudentQuickAction(
                  icon: Icons.travel_explore_rounded,
                  title: 'Explore Madaris',
                  subtitle: 'Find institutions',
                  onTap: () => context.go(Routes.studentExplore),
                ),
                _StudentQuickAction(
                  icon: Icons.person_pin_rounded,
                  title: 'My Portfolio',
                  subtitle: 'Academic record',
                  onTap: () => context.go(Routes.studentPortfolio),
                ),
                _StudentQuickAction(
                  icon: Icons.menu_book_rounded,
                  title: 'Digital Library',
                  subtitle: 'Books and resources',
                  onTap: () => context.go(Routes.studentLibrary),
                ),
                _StudentQuickAction(
                  icon: Icons.event_note_rounded,
                  title: 'Events',
                  subtitle: 'Announcements',
                  onTap: () => context.go(Routes.studentEvents),
                ),
                _StudentQuickAction(
                  icon: Icons.bookmark_rounded,
                  title: 'Saved Madaris',
                  subtitle: 'Your favourites',
                  onTap: () => context.go(Routes.studentSavedMadaris),
                ),
                _StudentQuickAction(
                  icon: Icons.manage_accounts_outlined,
                  title: 'Account settings',
                  subtitle: 'Privacy and security',
                  onTap: () => context.go(Routes.studentSettings),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s5),
            AppCard(
              onTap: () => context.go(Routes.studentSettings),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySubtle,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.devices_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Keep your account secure',
                          style: AppTypography.h5,
                        ),
                        const SizedBox(height: AppSpacing.s1),
                        Text(
                          'Review active sessions and update your sign-in settings.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Account settings',
                    onPressed: () => context.go(Routes.studentSettings),
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<_HeroStatData> _heroStats(
  StudentPortfolioHomeDto? portfolio,
  bool linked,
) {
  return [];
}

class _HeroStatData {
  const _HeroStatData(this.label, this.value);
  final String label;
  final String value;
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.stat});

  final _HeroStatData stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: AppColors.textInverse.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stat.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.h5.copyWith(
              color: AppColors.textInverse,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: AppColors.textInverse.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentQuickAction extends StatelessWidget {
  const _StudentQuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceDefault,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          constraints: const BoxConstraints(minHeight: 124),
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s2),
                decoration: const BoxDecoration(
                  color: AppColors.primarySubtle,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountHomeScreen extends ConsumerWidget {
  const _AccountHomeScreen({
    required this.title,
    required this.subtitle,
    required this.primaryActionLabel,
    required this.primaryActionIcon,
    required this.onPrimaryAction,
  });

  final String title;
  final String subtitle;
  final String primaryActionLabel;
  final IconData primaryActionIcon;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final user = auth is Authenticated ? auth.user : null;
    final teacherProfile = ref.watch(teacherProfileProvider).asData?.value;
    final profileName = teacherProfile?.fullName.trim() ?? '';
    final accountName = user?.fullName.trim() ?? '';
    final displayName = profileName.isNotEmpty
        ? profileName
        : accountName.isNotEmpty
        ? accountName
        : (user?.email ?? title);
    final displayNameUr = teacherProfile?.fullNameUr.trim() ?? '';

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s4,
          AppSpacing.s4,
          AppSpacing.s6,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s5),
            decoration: BoxDecoration(
              color: AppColors.surfaceDefault,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.55),
                width: 1.5,
              ),
              boxShadow: AppElevation.restingCard,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TeacherAvatar(profile: teacherProfile, size: 72, iconSize: 34),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Teacher home',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.h4.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (displayNameUr.isNotEmpty) ...[
                            const SizedBox(width: AppSpacing.s2),
                            Flexible(
                              child: Text(
                                displayNameUr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                textDirection: TextDirection.rtl,
                                style: AppTypography.urduBody.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Teacher ID: ${(user?.publicId != null && user!.publicId.isNotEmpty) ? user.publicId : shortAccountIdentifier(user?.id ?? '', kind: 'TECH')}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          _StatusCard(user: user),
          const SizedBox(height: AppSpacing.s5),
          Wrap(
            spacing: AppSpacing.s3,
            runSpacing: AppSpacing.s3,
            children: [
              AppPrimaryButton(
                label: primaryActionLabel,
                icon: Icon(primaryActionIcon, size: 18),
                onPressed: onPrimaryAction,
              ),
              AppOutlineButton(
                label: 'My Profile',
                icon: const Icon(Icons.person_pin_rounded, size: 18),
                onPressed: () => context.go(Routes.teacherProfile),
              ),
              AppOutlineButton(
                label: 'Digital Library',
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                onPressed: () => context.go(Routes.teacherLibrary),
              ),
              AppOutlineButton(
                label: 'Account Settings',
                icon: const Icon(Icons.manage_accounts_outlined, size: 18),
                onPressed: () => context.go(Routes.teacherSettings),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Security', style: AppTypography.h5),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  'Review active sessions and notification preferences from Account Settings.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                AppDangerButton(
                  label: 'Log Out',
                  isSmall: true,
                  onPressed: () async {
                    final router = GoRouter.of(context);
                    final logout = ref
                        .read(authStateProvider.notifier)
                        .logout();
                    router.go(Routes.login);
                    await logout;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.user});

  final AuthUser? user;

  @override
  Widget build(BuildContext context) {
    final accountStatus = UserStatus.fromString(user?.status ?? 'active');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Account Status', style: AppTypography.h5)),
              AppStatusBadge(
                label: _accountStatusLabel(accountStatus),
                type: _accountBadge(accountStatus),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          _StatusLine(
            icon: Icons.verified_user_outlined,
            label: 'Email',
            value: user?.emailVerified == true
                ? 'Verified'
                : 'Verification required',
            color: user?.emailVerified == true
                ? AppColors.success
                : AppColors.warning,
          ),
        ],
      ),
    );
  }

  String _accountStatusLabel(UserStatus status) {
    return '';
  }

  BadgeType _accountBadge(UserStatus status) => switch (status) {
    UserStatus.active => BadgeType.success,
    UserStatus.pendingVerification ||
    UserStatus.pendingApproval => BadgeType.warning,
    UserStatus.suspended ||
    UserStatus.frozen ||
    UserStatus.inactive => BadgeType.error,
  };
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.s2),
        Text(
          '$label: ',
          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
