import 'package:flutter/material.dart';

import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/portfolio_dto.dart';

class DarjaProgressionTimeline extends StatelessWidget {
  const DarjaProgressionTimeline({super.key, required this.nodes});

  final List<DarjaProgressionNodeDto> nodes;

  @override
  Widget build(BuildContext context) {
    if (nodes.isEmpty) {
      return const SizedBox.shrink();
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DARJA PROGRESSION',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                'درجوں میں ترقی',
                style: AppTypography.urduBody.copyWith(
                  color: AppColors.textSecondary,
                ),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < nodes.length; i++) ...[
                  _ProgressionNodeItem(
                    node: nodes[i],
                    isFirst: i == 0,
                    isLast: i == nodes.length - 1,
                  ),
                  if (i < nodes.length - 1)
                    Container(
                      width: 28,
                      height: 2,
                      margin: const EdgeInsets.only(top: 20),
                      color:
                          nodes[i].status == 'completed' &&
                              nodes[i + 1].status != 'pending'
                          ? AppColors.primary
                          : AppColors.borderDefault,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressionNodeItem extends StatelessWidget {
  const _ProgressionNodeItem({
    required this.node,
    required this.isFirst,
    required this.isLast,
  });

  final DarjaProgressionNodeDto node;
  final bool isFirst;
  final bool isLast;

  Color _getCircleColor() {
    switch (node.status) {
      case 'completed':
        return AppColors.success;
      case 'current':
        return AppColors.primary;
      default:
        return AppColors.surfaceSunken;
    }
  }

  Color _getTextColor() {
    switch (node.status) {
      case 'completed':
      case 'current':
        return Colors.white;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final circleColor = _getCircleColor();
    final textColor = _getTextColor();

    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: circleColor,
              shape: BoxShape.circle,
              boxShadow: node.status == 'current'
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: node.status == 'completed'
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : Text(
                      '${node.darjaNumber}',
                      style: AppTypography.h4.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),

          Text(
            node.darjaName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: node.status == 'pending'
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),

          if (node.session != null && node.session!.isNotEmpty)
            Text(
              node.session!,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            )
          else if (node.status == 'current')
            Text(
              'Current',
              style: AppTypography.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),

          if (node.percentage != null) ...[
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.successSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${node.percentage!.toStringAsFixed(0)}% · ${node.division ?? ''}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ),
          ],

          if (node.isOtherMadrasa && node.madrasaName != null) ...[
            const SizedBox(height: 2),
            Text(
              'From ${node.madrasaName}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 9,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
