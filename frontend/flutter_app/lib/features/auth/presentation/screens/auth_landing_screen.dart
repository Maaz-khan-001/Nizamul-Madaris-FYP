import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_form_scaffold.dart';

class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  static const _roleCards = [
    _RoleCardData(
      icon: Icons.account_balance_outlined,
      title: 'Madrasa / Hybrid Institution',
      subtitle:
          'Register a Madrasa Only or Madrasa + School (Hybrid) institution',
      urduSubtitle:
          '\u{0645}\u{062f}\u{0631}\u{0633}\u{06c1} \u{06cc}\u{0627} \u{06c1}\u{0627}\u{0626}\u{0628}\u{0631}\u{0688} \u{0627}\u{062f}\u{0627}\u{0631}\u{06c1} \u{0631}\u{062c}\u{0633}\u{0679}\u{0631} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
      route: Routes.registerInstitution,
    ),
    _RoleCardData(
      icon: Icons.school_outlined,
      title: 'Teacher / Aalim-Qari',
      subtitle: 'Build a professional profile and apply to madrasa postings',
      urduSubtitle:
          '\u{0627}\u{0633}\u{062a}\u{0627}\u{062f}\u{060c} \u{0639}\u{0627}\u{0644}\u{0645} \u{06cc}\u{0627} \u{0642}\u{0627}\u{0631}\u{06cc} \u{06a9}\u{06d2} \u{0637}\u{0648}\u{0631} \u{067e}\u{0631} \u{0631}\u{062c}\u{0633}\u{0679}\u{0631} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
      route: Routes.registerTeacher,
    ),
    _RoleCardData(
      icon: Icons.groups_outlined,
      title: 'Student / Public',
      subtitle: 'Discover madrasas, save favourites, access the library',
      urduSubtitle:
          '\u{0637}\u{0644}\u{0628}\u{06c1} \u{06cc}\u{0627} \u{0639}\u{0627}\u{0645} \u{0635}\u{0627}\u{0631}\u{0641}',
      route: Routes.registerStudent,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            final contentMaxWidth = isWide ? 960.0 : 640.0;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s6),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: contentMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthBrandingHeader(),
                      const SizedBox(height: AppSpacing.s6),
                      Text(
                        'Landing / Role Selection',
                        style: AppTypography.h2,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Select your role to get started',
                        style: AppTypography.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '\u{0627}\u{067e}\u{0646}\u{0627} \u{06a9}\u{0631}\u{062f}\u{0627}\u{0631} \u{0645}\u{0646}\u{062a}\u{062e}\u{0628} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                          style: AppTypography.body.copyWith(
                            fontFamily: AppTypography.fontUrdu,
                            height: 24 / 14,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < _roleCards.length; i++) ...[
                              if (i > 0) const SizedBox(width: AppSpacing.s4),
                              Expanded(
                                child: _buildRoleCard(context, _roleCards[i]),
                              ),
                            ],
                          ],
                        )
                      else ...[
                        for (var i = 0; i < _roleCards.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.s4),
                          _buildRoleCard(context, _roleCards[i]),
                        ],
                      ],
                      const SizedBox(height: AppSpacing.s8),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Already have an account?',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            AppTextButton(
                              label: 'Log In',
                              onPressed: () => context.push(
                                '${Routes.login}?audience=student',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRoleCard(BuildContext context, _RoleCardData data) {
    return RoleSelectionCard(
      icon: data.icon,
      title: data.title,
      subtitle: data.subtitle,
      urduSubtitle: data.urduSubtitle,
      onTap: () => context.push(data.route),
    );
  }
}

class _RoleCardData {
  const _RoleCardData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.urduSubtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String urduSubtitle;
  final String route;
}
