import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';

class AppStepper extends StatelessWidget {
  const AppStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
    this.showLabels = true,
  });

  final List<String> steps;
  final int currentIndex;

  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step ${currentIndex + 1} of ${steps.length}',
          style: AppTypography.formLabel.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (showLabels) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(steps[currentIndex], style: AppTypography.h5),
        ],
        const SizedBox(height: AppSpacing.s3),

        Row(
          children: steps.asMap().entries.map((entry) {
            final i = entry.key;
            final isFirst = i == 0;
            final isFilled = i <= currentIndex;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: isFirst ? 0 : AppSpacing.s1),
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: isFilled
                        ? AppColors.primary
                        : AppColors.borderDefault,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
