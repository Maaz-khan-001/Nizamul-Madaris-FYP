import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/route_guards.dart';
import '../../../../../shared/widgets/ui/ui.dart';
import '../../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/subscription_dto.dart';
import '../providers/subscription_providers.dart';
import '../widgets/subscription_widgets.dart';

class PaymentReceiptScreen extends ConsumerStatefulWidget {
  const PaymentReceiptScreen({
    super.key,
    required this.invoiceId,
    this.fallbackRoute,
    this.invoice,
    this.accountLabel,
  });

  final String invoiceId;
  final String? fallbackRoute;
  final BillingInvoiceDto? invoice;
  final String? accountLabel;

  @override
  ConsumerState<PaymentReceiptScreen> createState() =>
      _PaymentReceiptScreenState();
}

class _PaymentReceiptScreenState extends ConsumerState<PaymentReceiptScreen> {
  bool _downloading = false;

  Future<void> _fetchReceipt({required bool share}) async {}

  @override
  Widget build(BuildContext context) {
    final invoicesAsync = widget.invoice == null
        ? ref.watch(tenantInvoicesProvider)
        : null;
    final fetchedInvoices =
        invoicesAsync?.asData?.value ?? const <BillingInvoiceDto>[];
    final matchedInvoices = fetchedInvoices
        .where((item) => item.id == widget.invoiceId)
        .toList();
    final invoice =
        widget.invoice ??
        (matchedInvoices.isEmpty ? null : matchedInvoices.first);
    final fallback = widget.fallbackRoute ?? Routes.tenantSubscription;

    return TenantSubpageScaffold(
      header: TenantSubpageHeader(
        fallbackRoute: fallback,
        titleEn: 'Payment Receipt',
        titleUr: 'ادائیگی کی رسید',
        subtitleEn: invoice == null
            ? widget.invoiceId
            : formatReceiptNumber(invoice.invoiceNumber),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s4),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ReceiptHero(
                    invoice: invoice,
                    accountLabel: widget.accountLabel,
                  ),
                  if (invoice != null) ...[
                    const SizedBox(height: AppSpacing.s4),
                    _ReceiptDetailsCard(
                      invoice: invoice,
                      accountLabel: widget.accountLabel,
                      isDownloading: _downloading,
                      onDownload: () => _fetchReceipt(share: false),
                      onShare: () => _fetchReceipt(share: true),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s4),
                  AppOutlineButton(
                    label: 'View Subscription',
                    onPressed: () => context.go(fallback),
                    primary: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptHero extends StatelessWidget {
  const _ReceiptHero({required this.invoice, this.accountLabel});

  final BillingInvoiceDto? invoice;
  final String? accountLabel;

  @override
  Widget build(BuildContext context) {
    final confirmed = invoice?.canDownloadReceipt == true;
    final amount = invoice == null
        ? null
        : formatPkr(
            invoice!.amountPaid > 0 ? invoice!.amountPaid : invoice!.amountDue,
          );
    final heading = confirmed ? 'Payment confirmed' : 'Receipt';
    final urduHeading = confirmed ? 'ادائیگی تصدیق شدہ' : 'رسید';

    return Container(
      constraints: BoxConstraints(
        minHeight: invoice == null ? 304 : (accountLabel == null ? 426 : 478),
      ),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.info, Color(0xFF0891B2), AppColors.primary],
        ),
        boxShadow: AppElevation.floatingCard,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -40,
            right: -24,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -48,
            left: -32,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: const Color(0xFF06B6D4).withValues(alpha: 0.20),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s6,
              AppSpacing.s6,
              AppSpacing.s6,
              AppSpacing.s5,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: confirmed ? 96 : 72,
                  height: confirmed ? 96 : 72,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x240D3148),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    confirmed
                        ? Icons.check_rounded
                        : Icons.receipt_long_rounded,
                    color: confirmed ? AppColors.success : AppColors.info,
                    size: confirmed ? 58 : 36,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  heading,
                  textAlign: TextAlign.center,
                  style: AppTypography.h2.copyWith(
                    color: AppColors.textInverse,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  urduHeading,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduBody.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                if (amount != null)
                  Text(
                    amount,
                    textAlign: TextAlign.center,
                    style: AppTypography.display.copyWith(
                      color: AppColors.textInverse,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                else
                  Text(
                    'Open the secure PDF receipt for the complete payment record.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      height: 1.45,
                    ),
                  ),
                if (invoice != null) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Text(
                      subscriptionStatusLabel(invoice!.status),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textInverse,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (confirmed && accountLabel != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      'Your $accountLabel account is active.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptDetailsCard extends StatelessWidget {
  const _ReceiptDetailsCard({
    required this.invoice,
    this.accountLabel,
    required this.isDownloading,
    required this.onDownload,
    required this.onShare,
  });

  final BillingInvoiceDto invoice;
  final String? accountLabel;
  final bool isDownloading;
  final VoidCallback onDownload;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final paid = invoice.status == 'paid';
    return AppCard(
      floating: true,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Stack(
        children: [
          if (paid)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: IgnorePointer(
                child: Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: AppColors.successSubtle,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified_rounded,
                    size: 54,
                    color: AppColors.success.withValues(alpha: 0.22),
                  ),
                ),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.successSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      paid
                          ? Icons.verified_rounded
                          : Icons.receipt_long_rounded,
                      color: paid ? AppColors.success : AppColors.info,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Receipt details', style: AppTypography.h5),
                        Text(
                          'رسید کی تفصیل',
                          textDirection: TextDirection.rtl,
                          style: AppTypography.urduBody.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s3),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.primarySubtleBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.tag_rounded, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Receipt number',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatReceiptNumber(invoice.invoiceNumber),
                            style: AppTypography.h5.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: AppSpacing.s1,
                      ),
                      decoration: BoxDecoration(
                        color: paid
                            ? AppColors.successSubtle
                            : AppColors.warningSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        paid ? 'Paid' : 'Issued',
                        style: AppTypography.caption.copyWith(
                          color: paid ? AppColors.success : AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.s3),
                child: Divider(height: 1),
              ),
              BillingFactRow(
                icon: Icons.calendar_month_rounded,
                label: 'Billing period',
                value:
                    '${formatBillingDate(invoice.periodStart)} – ${formatBillingDate(invoice.periodEnd)}',
              ),
              BillingFactRow(
                icon: Icons.event_available_rounded,
                label: 'Issued',
                value: formatBillingDate(invoice.issuedAt),
              ),
              if (paid)
                BillingFactRow(
                  icon: Icons.verified_rounded,
                  label: 'Paid',
                  value: formatBillingDate(invoice.paidAt),
                ),
              BillingFactRow(
                icon: Icons.payments_rounded,
                label: 'Amount',
                value: formatPkr(invoice.amountDue),
                emphasized: true,
              ),
              if (accountLabel != null && paid)
                BillingFactRow(
                  icon: Icons.verified_user_rounded,
                  label: 'Account status',
                  value: '$accountLabel account active',
                  emphasized: true,
                ),
              if (invoice.lineItems.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.s3),
                  child: Divider(height: 1),
                ),
                for (final line in invoice.lineItems)
                  BillingFactRow(
                    icon: Icons.subdirectory_arrow_right_rounded,
                    label: line.description,
                    value: formatPkr(line.amount),
                  ),
              ],
              const SizedBox(height: AppSpacing.s4),
              AppPrimaryButton(
                label: 'Download receipt',
                urduLabel: 'رسید ڈاؤن لوڈ کریں',
                icon: const Icon(Icons.download_rounded, size: 18),
                isLoading: isDownloading,
                onPressed: onDownload,
              ),
              const SizedBox(height: AppSpacing.s2),
              AppOutlineButton(
                label: 'Share receipt',
                onPressed: isDownloading ? null : onShare,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
