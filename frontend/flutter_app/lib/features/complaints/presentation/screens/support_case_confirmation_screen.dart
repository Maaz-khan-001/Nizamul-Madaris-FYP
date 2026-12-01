import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/support_case_dto.dart';
import '../widgets/support_case_widgets.dart';

class SupportCaseConfirmationScreen extends StatelessWidget {
  const SupportCaseConfirmationScreen({
    super.key,
    required this.receipt,
    required this.casesRoute,
    required this.newSubmissionRoute,
    required this.dashboardRoute,
  });

  final SupportCaseReceipt? receipt;
  final String casesRoute;
  final String newSubmissionRoute;
  final String dashboardRoute;

  @override
  Widget build(BuildContext context) {
    final data = receipt;
    if (data == null) {
      return SupportScrollBody(
        child: AppErrorState(
          title: 'Submission confirmation unavailable',
          subtitle: 'Open My Cases to view your submitted requests.',
          onRetry: () => context.go(casesRoute),
        ),
      );
    }
    return SupportScrollBody(
      maxWidth: 720,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SupportPageHeader(
            title: 'Submission Received',
            urduTitle: 'درخواست موصول ہو گئی',
          ),
          const SizedBox(height: AppSpacing.s5),
          AppCard(
            floating: true,
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: AppColors.successSubtle,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 52,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text('Submission Received', style: AppTypography.h4),
                Text(
                  'درخواست موصول ہو گئی',
                  style: AppTypography.urduHeading.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: AppSpacing.s3),
                Text(
                  'Your ${data.type.label.toLowerCase()} was submitted successfully. We will respond in the case thread and notify you when its status changes.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s5),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.primarySubtleBorder),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Reference Number / حوالہ نمبر',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      SelectableText(
                        data.referenceNumber,
                        key: const Key('support-confirmation-reference'),
                        style: AppTypography.h2.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      AppOutlineButton(
                        label: 'Copy',
                        urduLabel: 'کاپی کریں',
                        isSmall: true,
                        icon: const Icon(Icons.copy_rounded, size: 17),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: data.referenceNumber),
                          );
                          if (context.mounted) {
                            AppToast.show(
                              context,
                              'Reference number copied. / ریفرنس نمبر کاپی ہو گیا۔',
                              type: ToastType.success,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Submission Summary', style: AppTypography.h6),
                ),
                const SizedBox(height: AppSpacing.s2),
                SupportInfoRow(label: 'Type', value: data.type.label),
                SupportInfoRow(label: 'Subject', value: data.subject),
                SupportInfoRow(
                  label: 'Attachments',
                  value: '${data.attachmentCount}',
                ),
                SupportInfoRow(
                  label: 'Submitted',
                  value: AppDateFormatter.formatDateTime(data.submittedAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppPrimaryButton(
            key: const Key('support-view-my-cases'),
            label: 'View My Cases',
            urduLabel: 'میرے کیسز دیکھیں',
            onPressed: () => context.go(casesRoute),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppOutlineButton(
            label: 'Submit Another',
            urduLabel: 'دوسری درخواست جمع کریں',
            primary: true,
            onPressed: () => context.go(newSubmissionRoute),
          ),
          AppTextButton(
            label: 'Back to Dashboard',
            urduLabel: 'ڈیش بورڈ پر واپس',
            onPressed: () => context.go(dashboardRoute),
          ),
        ],
      ),
    );
  }
}
