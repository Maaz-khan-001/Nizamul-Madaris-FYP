import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../features/settings/presentation/reauth_flow.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/auth_dto.dart';

typedef _S = AccountSecurityStrings;

Text _urdu(String text, {Color? color, TextStyle? style}) => Text(
  text,
  style: (style ?? AppTypography.urduBody).copyWith(color: color),
  textAlign: TextAlign.right,
  textDirection: TextDirection.rtl,
);

class ActiveSessionsPanel extends ConsumerStatefulWidget {
  const ActiveSessionsPanel({super.key, required this.onLogoutCurrent});

  final VoidCallback onLogoutCurrent;

  @override
  ConsumerState<ActiveSessionsPanel> createState() =>
      _ActiveSessionsPanelState();
}

class _ActiveSessionsPanelState extends ConsumerState<ActiveSessionsPanel> {
  bool _revokingOthers = false;

  Future<void> _revokeOthers() async {}

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(sessionsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _urdu(
          _S.periodHint.ur,
          color: AppColors.textSecondary,
          style: AppTypography.urduLabel,
        ),
        const SizedBox(height: AppSpacing.s3),
        sessionsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.s4),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Column(
            children: [
              _urdu(_S.sessionsLoadFailed.ur, color: AppColors.error),
              AppTextButton(
                label: _S.retry.en,
                onPressed: () => ref.invalidate(sessionsProvider),
              ),
            ],
          ),
          data: (sessions) {
            if (sessions.isEmpty) {
              return _urdu(_S.noSessions.ur, color: AppColors.textSecondary);
            }
            final hasOtherActive = sessions.any(
              (s) => s.isActive && !s.isCurrent,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < sessions.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.s3),
                  SessionTile(
                    session: sessions[i],
                    onLogoutCurrent: widget.onLogoutCurrent,
                  ),
                ],
                if (hasOtherActive) ...[
                  const SizedBox(height: AppSpacing.s4),
                  AppOutlineButton(
                    key: const Key('revoke-other-sessions'),
                    label: _S.signOutAllOthers.en,
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    onPressed: _revokingOthers ? null : _revokeOthers,
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class SessionTile extends ConsumerStatefulWidget {
  const SessionTile({
    super.key,
    required this.session,
    required this.onLogoutCurrent,
  });

  final SessionDto session;
  final VoidCallback onLogoutCurrent;

  @override
  ConsumerState<SessionTile> createState() => _SessionTileState();
}

class _SessionTileState extends ConsumerState<SessionTile> {
  bool _revoking = false;

  Future<void> _revoke() async {}

  IconData get _icon {
    final label = (widget.session.deviceLabel ?? '').toLowerCase();
    if (widget.session.deviceUnknown) return Icons.help_outline_rounded;
    if (label.contains('android') ||
        label.contains('ios') ||
        label.contains('app')) {
      return Icons.smartphone_outlined;
    }
    return Icons.laptop_outlined;
  }

  (String, BadgeType)? get _badge {
    final s = widget.session;
    if (s.isCurrent) return (_S.thisDevice.en, BadgeType.info);
    return switch (s.status) {
      'active' => (_S.statusActive.en, BadgeType.success),
      'signed_out' => (_S.statusSignedOut.en, BadgeType.inactive),
      'revoked' => (_S.statusRevoked.en, BadgeType.inactive),
      'expired' => (_S.statusExpired.en, BadgeType.inactive),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final label = s.deviceLabel ?? _S.unknownDevice.en;
    final badge = _badge;
    final caption = AppTypography.caption.copyWith(
      color: AppColors.textSecondary,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: s.deviceUnknown && s.isActive
            ? AppColors.warningSubtle
            : AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: s.isCurrent ? AppColors.primary : AppColors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_icon, color: AppColors.primary, size: 24),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          label,
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (badge != null)
                          AppStatusBadge(label: badge.$1, type: badge.$2),
                      ],
                    ),
                    if (s.deviceUnknown)
                      _urdu(
                        _S.unknownDeviceWarning.ur,
                        color: AppColors.warning,
                        style: AppTypography.urduLabel,
                      ),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      _S
                          .signedIn(
                            AppDateFormatter.formatDateTime(s.signedInAt),
                          )
                          .en,
                      style: caption,
                    ),
                    if (s.isActive)
                      Text(
                        s.isCurrent
                            ? _S.activeNow.en
                            : _S
                                  .lastActive(
                                    AppDateFormatter.timeAgo(s.lastActiveAt),
                                  )
                                  .en,
                        style: caption,
                      )
                    else if (s.endedAt != null)
                      Text(
                        _S.ended(AppDateFormatter.formatDateTime(s.endedAt)).en,
                        style: caption,
                      ),
                    if (s.ipAddress != null && s.ipAddress!.isNotEmpty)
                      Text(_S.ip(s.ipAddress!).en, style: caption),
                  ],
                ),
              ),
            ],
          ),
          if (s.isActive) ...[
            const SizedBox(height: AppSpacing.s3),
            if (s.isCurrent)
              AppOutlineButton(
                label: _S.logOut.en,
                isSmall: true,
                onPressed: widget.onLogoutCurrent,
              )
            else
              AppDangerButton(
                key: Key('revoke-session-${s.id}'),
                label: _S.revoke.en,
                isSmall: true,
                isLoading: _revoking,
                onPressed: _revoking ? null : _revoke,
              ),
          ],
        ],
      ),
    );
  }
}
