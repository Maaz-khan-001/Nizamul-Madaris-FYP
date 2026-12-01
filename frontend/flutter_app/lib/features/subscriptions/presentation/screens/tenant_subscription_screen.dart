import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/route_guards.dart';
import '../../../../../providers/platform_providers.dart';
import '../../../../../shared/widgets/ui/ui.dart';
import '../../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/subscription_dto.dart';
import '../providers/subscription_providers.dart';
import '../widgets/subscription_widgets.dart';
import '../subscription_feedback.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/widgets/form_pickers.dart';

class TenantSubscriptionScreen extends ConsumerStatefulWidget {
  const TenantSubscriptionScreen({super.key});

  @override
  ConsumerState<TenantSubscriptionScreen> createState() =>
      _TenantSubscriptionScreenState();
}

class _TenantSubscriptionScreenState
    extends ConsumerState<TenantSubscriptionScreen> {
  String _paymentMethod = 'safepay';

  Future<void> _refresh() async {}

  void _openCheckout(TenantSubscriptionDto subscription) {}

  @override
  Widget build(BuildContext context) {
    final subscriptionAsync = ref.watch(tenantSubscriptionProvider);
    final canPay = ref.watch(rbacProvider).isOwnerAdmin;

    if (subscriptionAsync.hasError) {
      final error = subscriptionAsync.error!;
      if (error is ApiException &&
          (error.statusCode == 401 || error.statusCode == 403)) {
        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            elevation: 0,
            backgroundColor: Colors.transparent,
          ),
          body: AppErrorState(
            title: SubscriptionFeedback.load(error).title,
            subtitle: SubscriptionFeedback.load(error).subtitle,
            onRetry: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(Routes.tenantDashboard);
              }
            },
          ),
        );
      }
    }

    return TenantSubpageScaffold(
      header: const TenantSubpageHeader(
        fallbackRoute: Routes.tenantDashboard,
        titleEn: 'Subscription & Billing',
        titleUr: 'رکنیت اور بلنگ',
      ),
      onRefresh: _refresh,
      body: subscriptionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AppErrorState(
          title: SubscriptionFeedback.load(error).title,
          subtitle: SubscriptionFeedback.load(error).subtitle,
          onRetry: () => ref.invalidate(tenantSubscriptionProvider),
        ),
        data: (subscription) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(
            left: AppSpacing.s4,
            right: AppSpacing.s4,
            top: AppSpacing.s4,
            bottom: 100.0,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatusHero(subscription: subscription),
                    const SizedBox(height: AppSpacing.s4),
                    if (subscription.status == 'grace_period' ||
                        subscription.status == 'suspended' ||
                        subscription.status == 'inactive') ...[
                      _AccessNotice(status: subscription.status),
                      const SizedBox(height: AppSpacing.s4),
                    ],
                    _SnapshotCard(
                      snapshot:
                          subscription.upcomingBillingPreview ??
                          subscription.lastSnapshot,
                      isPreview: subscription.upcomingBillingPreview != null,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _PaymentCard(
                      canPay: canPay,
                      selectedMethod: _paymentMethod,
                      onMethodChanged: (value) =>
                          setState(() => _paymentMethod = value),
                      onPay: () => _openCheckout(subscription),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    const _InvoiceHistory(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.subscription});

  final TenantSubscriptionDto subscription;

  @override
  Widget build(BuildContext context) {
    final amount = subscription.upcomingFee;
    final date = subscription.status == 'trial'
        ? subscription.trialEndsAt
        : subscription.nextBillingAt ?? subscription.currentPeriodEnd;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryPressed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppElevation.floatingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  subscription.planName,
                  style: AppTypography.h5.copyWith(color: Colors.white),
                ),
              ),
              AppStatusBadge(
                label: subscriptionStatusLabel(subscription.status),
                type: subscriptionStatusType(subscription.status),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          Text(
            amount == null ? 'No fee calculated yet' : formatPkr(amount),
            style: AppTypography.h2.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            subscription.status == 'trial'
                ? 'Trial ends ${formatBillingDate(date)}'
                : 'Next billing ${formatBillingDate(date)}',
            style: AppTypography.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessNotice extends StatelessWidget {
  const _AccessNotice({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final suspended = status != 'grace_period';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: suspended ? AppColors.errorSubtle : AppColors.warningSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: suspended ? AppColors.error : AppColors.warning,
        ),
      ),
      child: Row(
        children: [
          Icon(
            suspended ? Icons.lock_outline : Icons.schedule_rounded,
            color: suspended ? AppColors.error : AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              suspended
                  ? 'Write access is restricted. Complete payment to restore the subscription.'
                  : 'Payment is overdue, but full access remains available during the grace period.',
              style: AppTypography.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({required this.snapshot, this.isPreview = false});
  final BillingSnapshotDto? snapshot;
  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SubscriptionSectionTitle(
            title: 'Billing calculation',
            subtitle: isPreview
                ? 'Live estimate for the next billing cycle'
                : 'Immutable snapshot used for the current billing cycle',
          ),
          const SizedBox(height: AppSpacing.s3),
          if (snapshot == null)
            Text(
              'The first billing snapshot has not been generated yet.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          else ...[
            BillingFactRow(
              label: 'Active students',
              value: '${snapshot!.activeStudentCount}',
              icon: Icons.groups_outlined,
            ),
            BillingFactRow(
              label: 'Base rate per student/day',
              value: formatPkr(snapshot!.baseRatePkr),
              icon: Icons.currency_exchange_rounded,
            ),
            BillingFactRow(
              label: 'Cycle days',
              value: '${snapshot!.daysInCycle}',
              icon: Icons.calendar_month_outlined,
            ),
            BillingFactRow(
              label: 'Computed fee',
              value: formatPkr(snapshot!.computedMonthlyFee),
              emphasized: snapshot!.manualAdjustmentPkr == 0,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              '${snapshot!.activeStudentCount} × ${snapshot!.daysInCycle} × PKR ${snapshot!.baseRatePkr.toStringAsFixed(2)}',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (snapshot!.manualAdjustmentPkr != 0) ...[
              const Divider(height: AppSpacing.s4),
              BillingFactRow(
                label:
                    'Adjustment (${snapshot!.manualAdjustmentReason.isNotEmpty ? snapshot!.manualAdjustmentReason : 'Manual'})',
                value: formatPkr(snapshot!.manualAdjustmentPkr),
                icon: Icons.tune_rounded,
              ),
              const Divider(height: AppSpacing.s4),
              BillingFactRow(
                label: 'Final fee',
                value: formatPkr(snapshot!.finalFee),
                emphasized: true,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.canPay,
    required this.selectedMethod,
    required this.onMethodChanged,
    required this.onPay,
  });

  final bool canPay;
  final String selectedMethod;
  final ValueChanged<String> onMethodChanged;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SubscriptionSectionTitle(
            title: 'Pay subscription',
            subtitle: 'Payment is completed securely through Safepay',
          ),
          const SizedBox(height: AppSpacing.s3),
          PaymentMethodPicker(
            selectedMethod: selectedMethod,
            onChanged: onMethodChanged,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppPrimaryButton(
            label: 'Continue to secure payment',
            urduLabel: 'محفوظ ادائیگی جاری رکھیں',
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            onPressed: canPay ? onPay : null,
          ),

          if (!canPay) ...[
            const SizedBox(height: AppSpacing.s2),
            Text(
              'Only the institution Owner Admin can initiate payment.',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvoiceHistory extends ConsumerStatefulWidget {
  const _InvoiceHistory();

  @override
  ConsumerState<_InvoiceHistory> createState() => _InvoiceHistoryState();
}

class _InvoiceHistoryState extends ConsumerState<_InvoiceHistory> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final invoicesAsync = ref.watch(tenantInvoicesProvider);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Row(
              children: [
                const Expanded(
                  child: SubscriptionSectionTitle(
                    title: 'Payment history',
                    subtitle: 'Invoices and downloadable receipts',
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          if (_expanded) const SizedBox(height: AppSpacing.s3),
          if (_expanded)
            invoicesAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.s4),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => AppErrorState(
                title: SubscriptionFeedback.load(error).title,
                subtitle: SubscriptionFeedback.load(error).subtitle,
                onRetry: () => ref.invalidate(tenantInvoicesProvider),
              ),
              data: (invoices) {
                if (invoices.isEmpty) {
                  return const AppEmptyState(
                    title: 'No Payment History',
                    subtitle:
                        'Invoices and receipts will appear here after the first billing cycle.',
                    icon: Icons.receipt_long_outlined,
                  );
                }
                return Column(
                  children: [
                    for (var index = 0; index < invoices.length; index++) ...[
                      _InvoiceRow(invoice: invoices[index]),
                      if (index != invoices.length - 1)
                        const Divider(height: AppSpacing.s4),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.invoice});
  final BillingInvoiceDto invoice;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          context.go(Routes.tenantPaymentReceipt(invoice.id), extra: invoice),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(invoice.invoiceNumber, style: AppTypography.h6),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    '${formatBillingDate(invoice.periodStart)} – ${formatBillingDate(invoice.periodEnd)}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatPkr(invoice.amountDue), style: AppTypography.h6),
                const SizedBox(height: AppSpacing.s1),
                AppStatusBadge(
                  label: subscriptionStatusLabel(invoice.status),
                  type: invoice.status == 'paid'
                      ? BadgeType.success
                      : invoice.status == 'void'
                      ? BadgeType.inactive
                      : BadgeType.warning,
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.s1),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
