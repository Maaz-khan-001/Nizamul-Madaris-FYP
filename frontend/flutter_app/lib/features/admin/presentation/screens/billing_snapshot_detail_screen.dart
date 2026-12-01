import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../providers/platform_providers.dart';
import '../../data/models/admin_subscription_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_subscription_providers.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class BillingSnapshotDetailScreen extends ConsumerStatefulWidget {
  const BillingSnapshotDetailScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  ConsumerState<BillingSnapshotDetailScreen> createState() =>
      _BillingSnapshotDetailScreenState();
}

class _BillingSnapshotDetailScreenState
    extends ConsumerState<BillingSnapshotDetailScreen> {
  final _currencyFormat = NumberFormat('#,##0', 'en_US');

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final snapshotAsync = ref.watch(
      adminBillingSnapshotProvider(widget.invoiceId),
    );

    if (!access.canViewSubscriptions) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'Billing Snapshot Unavailable',
          subtitle:
              'Your platform role does not have access to view billing snapshots.',
          icon: Icons.lock_outline,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminPageHeader(
                  title: 'Billing Snapshot ${widget.invoiceId}',
                  urduTitle: 'بلنگ اسنیپ شاٹ',
                  breadcrumb: 'Dashboard > Subscriptions > Snapshot',
                  trailing: AppOutlineButton(
                    label: '← Back to Subscriptions',
                    onPressed: () => context.go(Routes.adminSubscriptions),
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                const SizedBox(height: AppSpacing.s4),

                Container(
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(
                        child: Text(
                          'Manual adjustments are dispute-only. They preserve the original snapshot and require a logged reason.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s5),

                snapshotAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(64),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.all(32),
                    child: AppErrorState(
                      title: AdminFeedback.load(
                        err,
                        resourceEn: 'billing snapshot',
                        resourceUr: 'بلنگ سنیپ شاٹ',
                      ).title,
                      subtitle: AdminFeedback.load(
                        err,
                        resourceEn: 'billing snapshot',
                        resourceUr: 'بلنگ سنیپ شاٹ',
                      ).subtitle,
                      onRetry: () => ref.invalidate(
                        adminBillingSnapshotProvider(widget.invoiceId),
                      ),
                    ),
                  ),
                  data: (snapshot) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.s5),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceDefault,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.borderDefault,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Snapshot fields',
                                          style: AppTypography.h4.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.s2),
                                        Text(
                                          '/ بلنگ تفصیل',
                                          style:
                                              AppTypography.adminUrdu(
                                                AppTypography.body,
                                              ).copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.s4),

                                    Wrap(
                                      spacing: AppSpacing.s5,
                                      runSpacing: AppSpacing.s4,
                                      children: [
                                        _SnapshotFactItem(
                                          width: 220,
                                          label: 'Institution',
                                          value: snapshot.institutionName,
                                        ),
                                        _SnapshotFactItem(
                                          width: 220,
                                          label: 'Billing period',
                                          value: snapshot.billingPeriod,
                                        ),
                                        _SnapshotFactItem(
                                          width: 220,
                                          label: 'Active billable students',
                                          value: _currencyFormat.format(
                                            snapshot.activeBillableStudents,
                                          ),
                                        ),
                                        _SnapshotFactItem(
                                          width: 220,
                                          label: 'Daily per-student rate',
                                          value:
                                              '₨ ${snapshot.dailyRate.toStringAsFixed(2)}',
                                        ),
                                        _SnapshotFactItem(
                                          width: 220,
                                          label: 'Original snapshot fee',
                                          value:
                                              '₨ ${_currencyFormat.format(snapshot.snapshotFee.round())}',
                                          isHighlight: true,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s4),

                            Expanded(
                              flex: 1,
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.s5),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceDefault,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.borderDefault,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Payment linkage',
                                      style: AppTypography.h4.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s3),

                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: snapshot.isPaid
                                            ? AppColors.success.withValues(
                                                alpha: 0.15,
                                              )
                                            : AppColors.warning.withValues(
                                                alpha: 0.15,
                                              ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        snapshot.isPaid
                                            ? 'Payment received'
                                            : 'Payment pending',
                                        style: AppTypography.caption.copyWith(
                                          color: snapshot.isPaid
                                              ? AppColors.success
                                              : AppColors.warning,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s4),

                                    _SnapshotFactItem(
                                      width: double.infinity,
                                      label: 'Invoice ID',
                                      value: snapshot.invoiceId,
                                    ),
                                    const SizedBox(height: AppSpacing.s3),
                                    _SnapshotFactItem(
                                      width: double.infinity,
                                      label: 'Due date',
                                      value: AppDateFormatter.formatDate(
                                        snapshot.dueDate,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s3),
                                    _SnapshotFactItem(
                                      width: double.infinity,
                                      label: 'Received',
                                      value:
                                          snapshot.isPaid &&
                                              snapshot.paidAt != null
                                          ? AppDateFormatter.formatDate(
                                              snapshot.paidAt,
                                            )
                                          : 'No payment received',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s5),

                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s5),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDefault,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.borderDefault),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Adjustment history',
                                    style: AppTypography.h4.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (access.canManageSubscriptions)
                                    AppPrimaryButton(
                                      label: '+ New adjustment',
                                      urduLabel: 'ترمیم',
                                      isSmall: true,
                                      onPressed: () => _openNewAdjustmentModal(
                                        context,
                                        snapshot,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s4),

                              if (snapshot.adjustments.isEmpty)
                                Container(
                                  height: 96,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSunken,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'No prior billing adjustments. The original snapshot remains unchanged.',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                )
                              else
                                Table(
                                  border: TableBorder(
                                    horizontalInside: BorderSide(
                                      color: AppColors.borderDefault,
                                    ),
                                  ),
                                  children: [
                                    TableRow(
                                      decoration: const BoxDecoration(
                                        color: AppColors.surfaceSunken,
                                      ),
                                      children: const [
                                        _TableCell(
                                          text: 'Date',
                                          isHeader: true,
                                        ),
                                        _TableCell(
                                          text: 'Adjusted by',
                                          isHeader: true,
                                        ),
                                        _TableCell(
                                          text: 'Original fee',
                                          isHeader: true,
                                        ),
                                        _TableCell(
                                          text: 'Adjusted fee',
                                          isHeader: true,
                                        ),
                                        _TableCell(
                                          text: 'Reason',
                                          isHeader: true,
                                        ),
                                      ],
                                    ),
                                    ...snapshot.adjustments.map(
                                      (adj) => TableRow(
                                        children: [
                                          _TableCell(
                                            text: AppDateFormatter.formatDate(
                                              adj.date,
                                            ),
                                          ),
                                          _TableCell(text: adj.adjustedBy),
                                          _TableCell(
                                            text:
                                                '₨ ${_currencyFormat.format(adj.originalFee.round())}',
                                          ),
                                          _TableCell(
                                            text:
                                                '₨ ${_currencyFormat.format(adj.adjustedFee.round())}',
                                            isBold: true,
                                          ),
                                          _TableCell(text: adj.reason),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openNewAdjustmentModal(
    BuildContext context,
    AdminBillingSnapshotDto snapshot,
  ) async {}
}

class _SnapshotFactItem extends StatelessWidget {
  const _SnapshotFactItem({
    required this.width,
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  final double width;
  final String label;
  final String value;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.body.copyWith(
              fontWeight: FontWeight.bold,
              color: isHighlight ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell({
    required this.text,
    this.isHeader = false,
    this.isBold = false,
  });

  final String text;
  final bool isHeader;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s3,
      ),
      child: Text(
        text,
        style: isHeader
            ? AppTypography.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              )
            : AppTypography.bodySmall.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: AppColors.textPrimary,
              ),
      ),
    );
  }
}
