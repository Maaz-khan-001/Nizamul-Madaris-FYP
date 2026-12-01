import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../providers/panel_context_provider.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/auth_notifier.dart';

class WorkspaceChooserScreen extends ConsumerWidget {
  const WorkspaceChooserScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final user = auth is Authenticated ? auth.user : null;
    final primary = user?.isTeacher == true ? 'Teacher' : 'Account';
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Login',
          onPressed: () {
            ref.read(authStateProvider.notifier).logout();
            context.go(Routes.login);
          },
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Choose workspace', style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Select the workspace you want to use for this session.',
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  FilledButton.icon(
                    onPressed: () async {
                      final mode = user?.isTeacher == true
                          ? AppPanelMode.teacher
                          : AppPanelMode.tenant;
                      await ref.read(panelModeProvider.notifier).setMode(mode);
                      if (!context.mounted || user == null) return;
                      context.go(homeRouteForUser(user));
                    },
                    icon: const Icon(Icons.school_outlined),
                    label: Text('Continue as $primary'),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ref
                          .read(panelModeProvider.notifier)
                          .setMode(AppPanelMode.admin);
                      if (!context.mounted) return;
                      context.go(Routes.adminDashboard);
                    },
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    label: const Text('Continue as Admin'),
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
