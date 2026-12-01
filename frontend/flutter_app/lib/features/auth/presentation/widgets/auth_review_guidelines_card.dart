import 'package:flutter/material.dart';

import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import 'auth_registration_feedback.dart';

class AuthReviewGuidelinesCard extends StatelessWidget {
  const AuthReviewGuidelinesCard({super.key});

  static const _items = [
    AuthRegistrationMessages.reviewGuidelineAccurate,
    AuthRegistrationMessages.reviewGuidelineNoMisuse,
    AuthRegistrationMessages.reviewGuidelineThreeDays,
    AuthRegistrationMessages.reviewGuidelineApproval,
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AuthRegistrationMessages.reviewGuidelinesTitle,
              style: AppTypography.h6.copyWith(
                fontFamily: AppTypography.fontUrdu,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: AppSpacing.s3),
            for (final item in _items) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: AppTypography.urduLabel),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.urduLabel,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s2),
            ],
          ],
        ),
      ),
    );
  }
}
