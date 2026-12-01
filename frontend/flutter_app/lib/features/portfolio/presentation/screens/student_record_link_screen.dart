import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/urdu_error_message.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';

class StudentRecordLinkScreen extends ConsumerStatefulWidget {
  const StudentRecordLinkScreen({super.key});

  @override
  ConsumerState<StudentRecordLinkScreen> createState() =>
      _StudentRecordLinkScreenState();
}

class _StudentRecordLinkScreenState
    extends ConsumerState<StudentRecordLinkScreen> {
  String? _busyId;

  Future<void> _decide(StudentLinkRequestDto request, bool approve) async {}

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(myStudentLinkRequestsProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        children: [
          TenantSubpageHeader(
            fallbackRoute: Routes.studentPortfolio,
            titleEn: AppStrings.myLinkTitle.en,
            titleUr: AppStrings.myLinkTitle.ur,
          ),
          Expanded(
            child: TenantScrollBody(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s4,
                AppSpacing.s4,
                AppSpacing.s4,
                AppSpacing.s8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: requests.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(AppSpacing.s8),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => AppCard(
                      child: Text(
                        urduErrorMessage(e),
                        textDirection: TextDirection.rtl,
                        style: AppTypography.urduBody.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                    data: (rows) => rows.isEmpty
                        ? AppCard(
                            key: const ValueKey('my-link-empty'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.myLinkEmpty.en,
                                  style: AppTypography.body,
                                ),
                                Text(
                                  AppStrings.myLinkEmpty.ur,
                                  textDirection: TextDirection.rtl,
                                  style: AppTypography.urduBody,
                                ),
                              ],
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final r in rows)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    bottom: AppSpacing.s3,
                                  ),
                                  child: _RequestCard(
                                    request: r,
                                    busy: _busyId == r.id,
                                    onApprove: () => _decide(r, true),
                                    onDecline: () => _decide(r, false),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.busy,
    required this.onApprove,
    required this.onDecline,
  });

  final StudentLinkRequestDto request;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(request.madrasaName, style: AppTypography.h5),
          const SizedBox(height: AppSpacing.s1),
          Text(
            '${AppStrings.myLinkStudentRecord.en}: ${request.studentName}',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            AppStrings.myLinkBodyUr,
            textDirection: TextDirection.rtl,
            style: AppTypography.urduBody,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppPrimaryButton(
            key: const ValueKey('my-link-approve'),
            label: AppStrings.myLinkApprove.en,
            isLoading: busy,
            onPressed: busy ? null : onApprove,
          ),
          const SizedBox(height: AppSpacing.s2),
          AppOutlineButton(
            key: const ValueKey('my-link-decline'),
            label: AppStrings.myLinkDecline.en,
            onPressed: busy ? null : onDecline,
          ),
        ],
      ),
    );
  }
}
