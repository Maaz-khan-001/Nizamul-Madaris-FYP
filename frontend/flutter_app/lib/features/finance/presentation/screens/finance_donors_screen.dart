import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/finance_dto.dart';
import '../providers/finance_providers.dart';
import '../finance_feedback.dart';
import '../../../../shared/widgets/form_pickers.dart';

class FinanceDonorsScreen extends ConsumerStatefulWidget {
  const FinanceDonorsScreen({super.key});

  @override
  ConsumerState<FinanceDonorsScreen> createState() =>
      _FinanceDonorsScreenState();
}

class _FinanceDonorsScreenState extends ConsumerState<FinanceDonorsScreen> {
  String? _donationType;
  bool? _isRecurring;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = FinanceDonorFilter(
      donationType: _donationType,
      isRecurring: _isRecurring,
      search: _searchQuery.isEmpty ? null : _searchQuery,
    );

    final donorsListAsync = ref.watch(financeDonorsListProvider(filter));
    final dashboardAsync = ref.watch(
      financeDashboardProvider(const FinanceDashboardQuery(period: 'all_time')),
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantFinanceDashboard,
            titleEn: 'Donors & History',
            titleUr: 'عطیات کی تاریخ',
            subtitleEn: 'Private Ledger',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(financeDonorsListProvider);
                ref.invalidate(financeDashboardProvider);
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s4,
                            AppSpacing.s4,
                            AppSpacing.s4,
                            AppSpacing.s2,
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final saved = await AddDonorSheet.show(context);
                              if (saved == true) {
                                ref.invalidate(financeDonorsListProvider);
                              }
                            },
                            icon: const Icon(
                              Icons.person_add_alt_1_outlined,
                              size: 20,
                            ),
                            label: const Text(
                              'Add New Donor',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.textInverse,
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              elevation: 1,
                            ),
                          ),
                        ),

                        dashboardAsync.when(
                          loading: () => const SizedBox.shrink(),
                          error: (_, _) => const SizedBox.shrink(),
                          data: (d) {
                            final s = d.donationsSummary;
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.s4,
                                AppSpacing.s4,
                                AppSpacing.s4,
                                AppSpacing.s2,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.s5),
                                decoration: BoxDecoration(
                                  color: AppColors.accentSubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.xl,
                                  ),
                                  border: Border.all(
                                    color: const Color(0xFFEDD09E),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'OFFLINE DONATIONS · TOTAL LEDGER',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.accentPressed,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s1),
                                    Text(
                                      'PKR ${s.totalDonations.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                                      style: AppTypography.h2.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s1),
                                    Text(
                                      '${s.activeDonorsCount} donors recorded · ${s.recurringDonorsCount} recurring donors',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        Container(
                          color: AppColors.surfaceDefault,
                          margin: const EdgeInsets.only(top: AppSpacing.s2),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s4,
                            AppSpacing.s3,
                            AppSpacing.s4,
                            AppSpacing.s3,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'Search donor name or phone…',
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 20,
                                  ),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() => _searchQuery = '');
                                          },
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: AppColors.surfaceSunken,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 0,
                                    horizontal: 16,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.lg,
                                    ),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                onChanged: (val) =>
                                    setState(() => _searchQuery = val.trim()),
                                onSubmitted: (val) =>
                                    setState(() => _searchQuery = val.trim()),
                              ),
                              const SizedBox(height: AppSpacing.s2),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _FilterChip(
                                      label: 'All Donors',
                                      isSelected:
                                          _donationType == null &&
                                          _isRecurring == null,
                                      onTap: () => setState(() {
                                        _donationType = null;
                                        _isRecurring = null;
                                      }),
                                    ),
                                    const SizedBox(width: AppSpacing.s2),
                                    _FilterChip(
                                      label: 'Zakat · زکوٰۃ',
                                      isSelected: _donationType == 'ZAKAT',
                                      onTap: () => setState(() {
                                        _donationType = _donationType == 'ZAKAT'
                                            ? null
                                            : 'ZAKAT';
                                      }),
                                    ),
                                    const SizedBox(width: AppSpacing.s2),
                                    _FilterChip(
                                      label: 'Sadaqah · صدقہ',
                                      isSelected: _donationType == 'SADAQAH',
                                      onTap: () => setState(() {
                                        _donationType =
                                            _donationType == 'SADAQAH'
                                            ? null
                                            : 'SADAQAH';
                                      }),
                                    ),
                                    const SizedBox(width: AppSpacing.s2),
                                    _FilterChip(
                                      label: 'Building Fund · تعمیراتی فنڈ',
                                      isSelected:
                                          _donationType == 'BUILDING_FUND',
                                      onTap: () => setState(() {
                                        _donationType =
                                            _donationType == 'BUILDING_FUND'
                                            ? null
                                            : 'BUILDING_FUND';
                                      }),
                                    ),
                                    const SizedBox(width: AppSpacing.s2),
                                    _FilterChip(
                                      label: 'Recurring · مستقل',
                                      isSelected: _isRecurring == true,
                                      onTap: () => setState(() {
                                        _isRecurring = _isRecurring == true
                                            ? null
                                            : true;
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(
                          height: 1,
                          color: AppColors.borderDefault,
                        ),
                      ],
                    ),
                  ),

                  donorsListAsync.when(
                    loading: () => const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => SliverFillRemaining(
                      child: Center(
                        child: AppErrorState(
                          title: 'Could not load donors',
                          subtitle: FinanceFeedback.load(e).subtitle,
                          onRetry: () =>
                              ref.invalidate(financeDonorsListProvider),
                        ),
                      ),
                    ),
                    data: (donors) {
                      if (donors.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppEmptyState(
                            title: 'No Donors Yet',
                            subtitle:
                                _searchQuery.isNotEmpty || _donationType != null
                                ? 'No donors match the selected filters.'
                                : 'Add private donor records to track offline contributions (Zakat, Sadaqah, Building Fund).',
                            icon: Icons.favorite_border_rounded,
                            actionLabel:
                                _searchQuery.isNotEmpty || _donationType != null
                                ? 'Clear Filters'
                                : '+ Add Donor',
                            onAction: () {
                              if (_searchQuery.isNotEmpty ||
                                  _donationType != null) {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _donationType = null;
                                  _isRecurring = null;
                                });
                              } else {
                                AddDonorSheet.show(context);
                              }
                            },
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.all(AppSpacing.s4),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final donor = donors[index];
                            return _DonorCard(
                              donor: donor,
                              onTap: () => context.push(
                                Routes.tenantFinanceDonorDetail(donor.id),
                              ),
                              onEdit: () async {
                                final saved = await AddDonorSheet.show(
                                  context,
                                  existingDonor: donor,
                                );
                                if (saved == true) {
                                  ref.invalidate(financeDonorsListProvider);
                                }
                              },
                              onLinkDonation: () async {
                                final saved = await AddIncomeSheet.show(
                                  context,
                                  preselectedDonorId: donor.id,
                                  preselectedCategoryCode: donor.donationType,
                                );
                                if (saved == true) {
                                  ref.invalidate(financeDonorsListProvider);
                                  ref.invalidate(financeIncomeListProvider);
                                }
                              },
                            );
                          }, childCount: donors.length),
                        ),
                      );
                    },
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

class _DonorCard extends StatelessWidget {
  const _DonorCard({
    required this.donor,
    required this.onTap,
    required this.onEdit,
    required this.onLinkDonation,
  });

  final FinanceDonorDto donor;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onLinkDonation;

  @override
  Widget build(BuildContext context) {
    final isRecurring = donor.isRecurring;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 4,
                    color: isRecurring ? AppColors.accent : AppColors.primary,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isRecurring
                                      ? AppColors.accentSubtle
                                      : AppColors.primarySubtle,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.favorite,
                                  color: isRecurring
                                      ? AppColors.accentPressed
                                      : AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      donor.isAnonymous
                                          ? 'Anonymous · گمنام'
                                          : donor.name,
                                      style: AppTypography.h5,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      donor.phone.isNotEmpty
                                          ? 'Phone: ${donor.phone}'
                                          : (donor.email.isNotEmpty
                                                ? 'Email: ${donor.email}'
                                                : 'No contact recorded'),
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (isRecurring) ...[
                            const SizedBox(height: AppSpacing.s2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentSubtle,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: Text(
                                'Recurring',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.accentPressed,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                          if (donor.purpose.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.s2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSunken,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: Text(
                                '${donor.donationType} · ${donor.purpose}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.s3),
                          Divider(color: AppColors.borderDefault, height: 1),
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s1,
                            children: [
                              Text(
                                '${donor.donationCount} donations · Last: ${donor.lastDonationDate ?? "None"}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              Text(
                                'PKR ${donor.totalDonated.toStringAsFixed(0)}',
                                style: AppTypography.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onSelected: (val) {
                      if (val == 'view') {
                        onTap();
                      } else if (val == 'edit') {
                        onEdit();
                      } else if (val == 'link') {
                        onLinkDonation();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Text('View Details'),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit Donor'),
                      ),
                      const PopupMenuItem(
                        value: 'link',
                        child: Text('Link New Donation'),
                      ),
                    ],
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      label: label,
      selected: isSelected,
      onSelected: onTap,
    );
  }
}
