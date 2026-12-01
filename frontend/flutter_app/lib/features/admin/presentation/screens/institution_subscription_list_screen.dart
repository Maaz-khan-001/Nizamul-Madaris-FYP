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

class InstitutionSubscriptionListScreen extends ConsumerStatefulWidget {
  const InstitutionSubscriptionListScreen({super.key});

  @override
  ConsumerState<InstitutionSubscriptionListScreen> createState() =>
      _InstitutionSubscriptionListScreenState();
}

class _InstitutionSubscriptionListScreenState
    extends ConsumerState<InstitutionSubscriptionListScreen> {
  final _searchCtrl = TextEditingController();
  final _currencyFormat = NumberFormat('#,##0', 'en_US');

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final filter = ref.watch(adminSubscriptionFilterProvider);
    final subscriptionsAsync = ref.watch(adminSubscriptionListProvider);

    if (!access.canViewSubscriptions) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'Subscriptions Unavailable',
          subtitle:
              'Your platform role does not have access to view institution subscriptions.',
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
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminPageHeader(
                  title: 'Institution Subscription Management',
                  urduTitle: 'ادارہ سبسکرپشن',
                  breadcrumb: 'Dashboard > Platform > Subscriptions',
                ),
                const SizedBox(height: AppSpacing.s3),
                const SizedBox(height: AppSpacing.s5),

                subscriptionsAsync.maybeWhen(
                  data: (subs) {
                    final activeCount = subs.where((s) => s.isActive).length;
                    final trialCount = subs.where((s) => s.isTrial).length;
                    final overdueCount = subs
                        .where((s) => s.isGracePeriod || s.isSuspended)
                        .length;

                    return Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            badgeText: 'Active',
                            badgeColor: AppColors.success,
                            count: '$activeCount',
                            label: 'Active subscriptions',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(
                          child: _SummaryCard(
                            badgeText: 'Trial',
                            badgeColor: AppColors.info,
                            count: '$trialCount',
                            label: 'Trial institutions',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(
                          child: _SummaryCard(
                            badgeText: 'Overdue',
                            badgeColor: AppColors.error,
                            count: '$overdueCount',
                            label: 'Need billing action',
                          ),
                        ),
                      ],
                    );
                  },
                  orElse: () => Row(
                    children: const [
                      Expanded(
                        child: _SummaryCard(
                          badgeText: 'Active',
                          badgeColor: AppColors.success,
                          count: '—',
                          label: 'Active subscriptions',
                        ),
                      ),
                      SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: _SummaryCard(
                          badgeText: 'Trial',
                          badgeColor: AppColors.info,
                          count: '—',
                          label: 'Trial institutions',
                        ),
                      ),
                      SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: _SummaryCard(
                          badgeText: 'Overdue',
                          badgeColor: AppColors.error,
                          count: '—',
                          label: 'Need billing action',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s5),

                AdminCollapsibleFilterPanel(
                  title: 'Subscription Filters & Search',
                  urduTitle: 'سبسکرپشن کے فلٹرز اور تلاش',
                  summary:
                      'Filtered by: ${filter.status ?? 'All status'}${filter.searchQuery.isNotEmpty ? ' · "${filter.searchQuery}"' : ''}',
                  activeCount:
                      (filter.status != null ? 1 : 0) +
                      (filter.searchQuery.isNotEmpty ? 1 : 0),
                  onReset: () {
                    _searchCtrl.clear();
                    ref
                        .read(adminSubscriptionFilterProvider.notifier)
                        .update(
                          (s) => s.copyWith(clearStatus: true, searchQuery: ''),
                        );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s2,
                        children: [
                          _FilterChip(
                            label: 'All',
                            isSelected: filter.status == null,
                            onSelected: () => ref
                                .read(adminSubscriptionFilterProvider.notifier)
                                .update((s) => s.copyWith(clearStatus: true)),
                          ),
                          _FilterChip(
                            label: 'Trial',
                            isSelected: filter.status == 'trial',
                            onSelected: () => ref
                                .read(adminSubscriptionFilterProvider.notifier)
                                .update((s) => s.copyWith(status: 'trial')),
                          ),
                          _FilterChip(
                            label: 'Active',
                            isSelected: filter.status == 'active',
                            onSelected: () => ref
                                .read(adminSubscriptionFilterProvider.notifier)
                                .update((s) => s.copyWith(status: 'active')),
                          ),
                          _FilterChip(
                            label: 'Grace period',
                            isSelected: filter.status == 'grace_period',
                            onSelected: () => ref
                                .read(adminSubscriptionFilterProvider.notifier)
                                .update(
                                  (s) => s.copyWith(status: 'grace_period'),
                                ),
                          ),
                          _FilterChip(
                            label: 'Suspended',
                            isSelected: filter.status == 'suspended',
                            onSelected: () => ref
                                .read(adminSubscriptionFilterProvider.notifier)
                                .update((s) => s.copyWith(status: 'suspended')),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s3),

                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: AppTextField(
                          label: 'Search',
                          urduLabel: 'تلاش کریں',
                          hint: 'Search institution or invoice…',
                          controller: _searchCtrl,
                          textInputAction: TextInputAction.search,
                          onChanged: (val) {
                            if (val.trim().isEmpty &&
                                filter.searchQuery.isNotEmpty) {
                              ref
                                  .read(
                                    adminSubscriptionFilterProvider.notifier,
                                  )
                                  .update((s) => s.copyWith(searchQuery: ''));
                            }
                          },
                          leadingIcon: const Icon(Icons.search, size: 20),
                          onFieldSubmitted: (val) {
                            ref
                                .read(adminSubscriptionFilterProvider.notifier)
                                .update(
                                  (s) => s.copyWith(searchQuery: val.trim()),
                                );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),

                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDefault,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      subscriptionsAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (err, _) => Padding(
                          padding: const EdgeInsets.all(32),
                          child: AppErrorState(
                            title: AdminFeedback.load(
                              err,
                              resourceEn: 'subscriptions',
                              resourceUr: 'سبسکرپشنز',
                            ).title,
                            subtitle: AdminFeedback.load(
                              err,
                              resourceEn: 'subscriptions',
                              resourceUr: 'سبسکرپشنز',
                            ).subtitle,
                            onRetry: () =>
                                ref.invalidate(adminSubscriptionListProvider),
                          ),
                        ),
                        data: (subs) {
                          if (subs.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(48),
                              child: AppEmptyState(
                                icon: Icons.receipt_long_outlined,
                                title: 'No subscriptions found',
                                subtitle:
                                    'No institutions matched the active filters.',
                              ),
                            );
                          }

                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final tableWidth = constraints.maxWidth > 900
                                  ? constraints.maxWidth
                                  : 900.0;
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: tableWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                        color: AppColors.surfaceSunken,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s4,
                                          vertical: AppSpacing.s3,
                                        ),
                                        child: Row(
                                          children: const [
                                            Expanded(
                                              flex: 3,
                                              child: _TableHeaderText(
                                                'Institution',
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: _TableHeaderText(
                                                'Type / City',
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: _TableHeaderText('Status'),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: _TableHeaderText(
                                                'Active Students',
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: _TableHeaderText(
                                                'Next Billing',
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: _TableHeaderText('Amount'),
                                            ),
                                            SizedBox(
                                              width: 140,
                                              child: _TableHeaderText('Action'),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Divider(
                                        height: 1,
                                        color: AppColors.borderDefault,
                                      ),

                                      ListView.separated(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: subs.length,
                                        separatorBuilder: (_, _) =>
                                            const Divider(
                                              height: 1,
                                              color: AppColors.borderDefault,
                                            ),
                                        itemBuilder: (context, index) {
                                          final sub = subs[index];
                                          return _SubscriptionRow(
                                            sub: sub,
                                            currencyFormat: _currencyFormat,
                                            canManage:
                                                access.canManageSubscriptions,
                                            onViewDetail: () =>
                                                _openSubscriptionDrawer(
                                                  context,
                                                  sub,
                                                  access.canManageSubscriptions,
                                                ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSubscriptionDrawer(
    BuildContext context,
    AdminSubscriptionDto sub,
    bool canManage,
  ) async {
    await Future<dynamic>.value();
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.badgeText,
    required this.badgeColor,
    required this.count,
    required this.label,
  });

  final String badgeText;
  final Color badgeColor;
  final String count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badgeText,
              style: AppTypography.caption.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            count,
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      compact: true,
      label: label,
      selected: isSelected,
      onSelected: onSelected,
    );
  }
}

class _TableHeaderText extends StatelessWidget {
  const _TableHeaderText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.caption.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.sub,
    required this.currencyFormat,
    required this.canManage,
    required this.onViewDetail,
  });

  final AdminSubscriptionDto sub;
  final NumberFormat currencyFormat;
  final bool canManage;
  final VoidCallback onViewDetail;

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    switch (sub.status) {
      case 'active':
        badgeColor = AppColors.success;
        break;
      case 'trial':
        badgeColor = AppColors.info;
        break;
      case 'grace_period':
        badgeColor = AppColors.warning;
        break;
      case 'suspended':
      case 'cancelled':
        badgeColor = AppColors.error;
        break;
      default:
        badgeColor = AppColors.textSecondary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.institutionName,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sub.tenantId.isNotEmpty ? sub.tenantId : '—',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              '${sub.isHybrid ? "Hybrid" : "Madrasa Only"} · ${sub.city}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  sub.statusLabel,
                  style: AppTypography.caption.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              currencyFormat.format(sub.activeStudents),
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              sub.isGracePeriod
                  ? 'Overdue grace period'
                  : AppDateFormatter.formatDate(sub.nextBillingDate),
              style: AppTypography.bodySmall.copyWith(
                color: sub.isGracePeriod
                    ? AppColors.warning
                    : AppColors.textPrimary,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              '₨ ${currencyFormat.format(sub.monthlyEstimate.round())}',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SizedBox(
            width: 140,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppTextButton(
                label: 'View detail ›',
                onPressed: onViewDetail,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionActionModal extends StatefulWidget {
  const _SubscriptionActionModal({
    required this.sub,
    required this.canManage,
    required this.onApplyAction,
  });

  final AdminSubscriptionDto sub;
  final bool canManage;
  final Future<void> Function(
    String action,
    String reason,
    DateTime? newPeriodEnd,
  )
  onApplyAction;

  @override
  State<_SubscriptionActionModal> createState() =>
      _SubscriptionActionModalState();
}

class _SubscriptionActionModalState extends State<_SubscriptionActionModal> {
  String _selectedAction = 'extend';
  final _reasonCtrl = TextEditingController();
  final _currencyFormat = NumberFormat('#,##0', 'en_US');
  bool _submitting = false;
  late DateTime _newPeriodEnd;

  DateTime get _minimumPeriodEnd {
    throw UnimplementedError();
  }

  @override
  void initState() {
    super.initState();
    _newPeriodEnd = _minimumPeriodEnd.add(const Duration(days: 29));
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReasonValid = _reasonCtrl.text.trim().length >= 15;

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: AppTypography.h4.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      const TextSpan(text: 'Subscription detail / '),
                      TextSpan(
                        text: 'سبسکرپشن تفصیل',
                        style: AppTypography.adminUrdu(
                          AppTypography.h4,
                        ).copyWith(fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.sub.institutionName,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSunken,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderDefault),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _FactItem(
                            label: 'Active students',
                            value: _currencyFormat.format(
                              widget.sub.activeStudents,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _FactItem(
                            label: 'Daily rate',
                            value:
                                '₨ ${widget.sub.dailyRate.toStringAsFixed(2)}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    Row(
                      children: [
                        Expanded(
                          child: _FactItem(
                            label: 'Monthly estimate',
                            value:
                                '₨ ${_currencyFormat.format(widget.sub.monthlyEstimate.round())}',
                          ),
                        ),
                        Expanded(
                          child: _FactItem(
                            label: 'Billing date',
                            value: AppDateFormatter.formatDate(
                              widget.sub.nextBillingDate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),

              if (widget.sub.latestInvoiceId != null) ...[
                OutlinedButton.icon(
                  icon: const Icon(Icons.receipt_outlined, size: 18),
                  label: Text(
                    'Open Billing Snapshot (${widget.sub.latestInvoiceId}) ›',
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.go(
                      Routes.adminBillingSnapshot(widget.sub.latestInvoiceId!),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s4),
              ],

              if (widget.canManage) ...[
                Text(
                  'Admin Billing Action',
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _selectedAction,
                  decoration: const InputDecoration(
                    labelText: 'Select Action',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'extend',
                      child: Text('Extend Subscription'),
                    ),
                    DropdownMenuItem(
                      value: 'activate',
                      child: Text('Activate Subscription'),
                    ),
                    DropdownMenuItem(
                      value: 'suspend',
                      child: Text('Suspend Subscription'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedAction = val);
                  },
                ),
                if (_selectedAction == 'extend') ...[
                  const SizedBox(height: AppSpacing.s3),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('New period end'),
                    subtitle: Text(AppDateFormatter.formatDate(_newPeriodEnd)),
                    trailing: const Icon(Icons.calendar_month_outlined),
                    onTap: () async {
                      final selected = await Future<dynamic>.value();
                      if (selected != null) {
                        setState(
                          () => _newPeriodEnd = DateTime(
                            selected.year,
                            selected.month,
                            selected.day,
                            23,
                            59,
                            59,
                          ),
                        );
                      }
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.s3),
                AppTextField(
                  label: 'Logged Reason',
                  urduLabel: 'وجہ درج کریں',
                  hint:
                      'Enter the mandatory audit explanation (min 15 chars)...',
                  controller: _reasonCtrl,
                  maxLines: 3,
                  onChanged: (_) => setState(() {}),
                ),
              ] else
                Text(
                  'Your platform role has read-only access to this subscription.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        AppTextButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppPrimaryButton(
          label: 'Apply Action',
          isLoading: _submitting,
          isSmall: true,
          onPressed: widget.canManage && isReasonValid && !_submitting
              ? () async {
                  setState(() => _submitting = true);
                  try {
                    await widget.onApplyAction(
                      _selectedAction,
                      _reasonCtrl.text.trim(),
                      _selectedAction == 'extend' ? _newPeriodEnd : null,
                    );
                    if (mounted) Navigator.of(this.context).pop();
                  } catch (error) {
                    if (!mounted) return;
                    setState(() => _submitting = false);
                    AppToast.show(
                      this.context,
                      AdminFeedback.actionFailure(
                        error,
                        actionUr: 'سبسکرپشن تبدیل کرنے',
                      ),
                      type: ToastType.error,
                    );
                  }
                }
              : null,
        ),
      ],
    );
  }
}

class _FactItem extends StatelessWidget {
  const _FactItem({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.body.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
