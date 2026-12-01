import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/discovery_dto.dart';

class PublicMadrasaCard extends ConsumerWidget {
  const PublicMadrasaCard({super.key, required this.madrasa, this.onTap});

  final PublicMadrasaDto madrasa;
  final VoidCallback? onTap;

  void _handleFavouriteTap(BuildContext context, WidgetRef ref) {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationText =
        madrasa.location?.displayLocation ??
        madrasa.fullAddress ??
        'Location on request';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap:
              onTap ??
              () => context.push(
                Routes.publicInstitutionProfile(madrasa.tenantId),
              ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: AppColors.primarySubtleBorder,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child:
                          madrasa.logoUrl != null && madrasa.logoUrl!.isNotEmpty
                          ? Image.network(
                              madrasa.logoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.account_balance_rounded,
                                color: AppColors.primary,
                                size: 26,
                              ),
                            )
                          : const Icon(
                              Icons.account_balance_rounded,
                              color: AppColors.primary,
                              size: 26,
                            ),
                    ),
                    const SizedBox(width: AppSpacing.s3),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  madrasa.publicName,
                                  style: AppTypography.body.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (madrasa.descriptionUr != null &&
                                  madrasa.descriptionUr!.trim().isNotEmpty) ...[
                                const SizedBox(width: AppSpacing.s2),
                                Flexible(
                                  child: Text(
                                    madrasa.descriptionUr!,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontFamily: AppTypography.fontUrdu,
                                      fontSize: 18,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s2),

                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s1,
                            children: [
                              Wrap(
                                spacing: AppSpacing.s2,
                                runSpacing: AppSpacing.s1,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (madrasa.identityVerified)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.s2,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.successSubtle,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        border: Border.all(
                                          color: AppColors.success.withValues(
                                            alpha: 0.2,
                                          ),
                                        ),
                                      ),
                                      child: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 3,
                                        children: [
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 12,
                                            color: AppColors.success,
                                          ),
                                          Text(
                                            'Verified',
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: AppColors.success,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 10.5,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (madrasa.availabilityOpen)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.successSubtle,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        border: Border.all(
                                          color: AppColors.success.withValues(
                                            alpha: 0.25,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'Admissions open',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              InkWell(
                                onTap: () => _handleFavouriteTap(context, ref),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    madrasa.isFavourited
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    color: madrasa.isFavourited
                                        ? AppColors.error
                                        : AppColors.textSecondary,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.s3),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        locationText,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s2),
                      child: Text(
                        '•',
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        madrasa.institutionTypeLabel,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.s3),

                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (madrasa.maslak != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s2,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(
                            color: AppColors.primarySubtleBorder,
                          ),
                        ),
                        child: Text(
                          madrasa.maslak!.name,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ),

                    ...madrasa.categories
                        .take(5)
                        .map(
                          (cat) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCanvas,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Text(
                              cat.name,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
