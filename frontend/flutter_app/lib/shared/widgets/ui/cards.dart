import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';
import 'badges.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s6),
    this.floating = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  final bool floating;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cardContent = Material(
      color: Colors.transparent,
      child: Ink(
        decoration: AppSurfaces.card(emphasized: floating),
        child: Padding(padding: padding, child: child),
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: cardContent,
      );
    }
    return cardContent;
  }
}

class AppDashboardCard extends StatelessWidget {
  const AppDashboardCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor = AppColors.primary,
    this.trend,
    this.trendUp,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final String? trend;
  final bool? trendUp;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(value, style: AppTypography.h3),
          if (trend != null) ...[
            const SizedBox(height: AppSpacing.s2),
            _TrendChip(label: trend!, up: trendUp ?? true),
          ],
        ],
      ),
    );
  }
}

class _TrendChip extends StatelessWidget {
  const _TrendChip({required this.label, required this.up});

  final String label;
  final bool up;

  @override
  Widget build(BuildContext context) {
    final bg = up ? AppColors.successSubtle : AppColors.errorSubtle;
    final fg = up ? AppColors.success : AppColors.error;
    final icon = up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 2),
          Text(label, style: AppTypography.caption.copyWith(color: fg)),
        ],
      ),
    );
  }
}

class AppProfileCard extends StatelessWidget {
  const AppProfileCard({
    super.key,
    required this.name,
    this.avatarUrl,
    this.initials,
    this.subtitle,
    this.statusLabel,
    this.statusType,
    this.stats,
  });

  final String name;
  final String? avatarUrl;
  final String? initials;
  final String? subtitle;
  final String? statusLabel;
  final BadgeType? statusType;
  final List<ProfileStat>? stats;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              _Avatar(
                url: avatarUrl,
                initials: initials ?? name.substring(0, 1),
                size: 64,
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTypography.h5),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (statusLabel != null && statusType != null) ...[
                      const SizedBox(height: AppSpacing.s2),
                      AppStatusBadge(label: statusLabel!, type: statusType!),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (stats != null && stats!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            Divider(color: AppColors.borderDefault, height: 1),
            const SizedBox(height: AppSpacing.s4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: stats!.map((s) => _ProfileStatWidget(stat: s)).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class ProfileStat {
  const ProfileStat({required this.label, required this.value});

  final String label;
  final String value;
}

class _ProfileStatWidget extends StatelessWidget {
  const _ProfileStatWidget({required this.stat});

  final ProfileStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(stat.value, style: AppTypography.h4),
        Text(
          stat.label,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class AppListingCard extends StatelessWidget {
  const AppListingCard({
    super.key,
    required this.title,
    this.subtitle,
    this.meta,
    this.avatarUrl,
    this.initials,
    this.leadingIcon,
    this.statusLabel,
    this.statusType,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? meta;
  final String? avatarUrl;
  final String? initials;
  final IconData? leadingIcon;
  final String? statusLabel;
  final BadgeType? statusType;
  final VoidCallback? onTap;

  Color get _accentColor {
    switch (statusType) {
      case BadgeType.success:
        return AppColors.success;
      case BadgeType.warning:
        return AppColors.warning;
      case BadgeType.error:
        return AppColors.error;
      case BadgeType.info:
        return AppColors.info;
      default:
        return AppColors.borderDefault;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppSurfaces.card(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(width: 4, color: _accentColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    child: Row(
                      children: [
                        if (avatarUrl != null || initials != null)
                          _Avatar(
                            url: avatarUrl,
                            initials: initials ?? title.substring(0, 1),
                            size: 44,
                          )
                        else if (leadingIcon != null)
                          Icon(leadingIcon, size: 24, color: AppColors.primary),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: AppTypography.h5),
                              if (subtitle != null) ...[
                                const SizedBox(height: AppSpacing.s1),
                                Text(
                                  subtitle!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                              if (meta != null) ...[
                                const SizedBox(height: AppSpacing.s1),
                                Text(
                                  meta!,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (statusLabel != null && statusType != null)
                          AppStatusBadge(
                            label: statusLabel!,
                            type: statusType!,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, this.url, required this.size});

  final String? url;
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (url != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: NetworkImage(url!),
      );
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primarySubtle,
      child: Text(
        initials.substring(0, 1).toUpperCase(),
        style: AppTypography.h5.copyWith(color: AppColors.primary),
      ),
    );
  }
}
