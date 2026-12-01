import 'package:flutter/material.dart';
import 'package:flutter_app/theme/app_theme_tokens.dart';

class TenantRecordCard extends StatefulWidget {
  const TenantRecordCard({
    super.key,
    required this.name,
    this.urduName,
    this.photoUrl,
    required this.statusColor,
    required this.actions,
    required this.expandedBody,
    this.globalExpand,
    this.onTapCard,
  });

  final String name;
  final String? urduName;
  final String? photoUrl;
  final Color statusColor;
  final List<Widget> actions;
  final Widget expandedBody;
  final bool? globalExpand;
  final VoidCallback? onTapCard;

  @override
  State<TenantRecordCard> createState() => _TenantRecordCardState();
}

class _TenantRecordCardState extends State<TenantRecordCard>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late final AnimationController _ctrl;
  late final Animation<double> _heightFactor;
  bool? _lastGlobal;

  @override
  void initState() {
    super.initState();
    _expanded = widget.globalExpand ?? true;
    _lastGlobal = widget.globalExpand;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: _expanded ? 1.0 : 0.0,
    );
    _heightFactor = _ctrl.drive(CurveTween(curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(TenantRecordCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.globalExpand != _lastGlobal && widget.globalExpand != null) {
      _lastGlobal = widget.globalExpand;
      _setExpanded(widget.globalExpand!);
    }
  }

  void _setExpanded(bool value) {
    if (_expanded == value) return;
    setState(() => _expanded = value);
    value ? _ctrl.forward() : _ctrl.reverse();
  }

  void _toggleExpanded() => _setExpanded(!_expanded);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = widget.photoUrl != null && widget.photoUrl!.isNotEmpty;
    final initials = widget.name.trim().isEmpty
        ? '?'
        : widget.name.trim().characters.first;

    return Material(
      color: AppColors.surfaceDefault,
      elevation: 1,
      shadowColor: AppColors.textPrimary.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: widget.statusColor),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: widget.onTapCard ?? _toggleExpanded,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s3,
                        AppSpacing.s3,
                        AppSpacing.s2,
                        AppSpacing.s3,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primarySubtle,
                            backgroundImage: hasPhoto
                                ? NetworkImage(widget.photoUrl!)
                                : null,
                            child: hasPhoto
                                ? null
                                : Text(
                                    initials,
                                    style: AppTypography.h5.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.name,
                                  style: AppTypography.body.copyWith(
                                    fontWeight: FontWeight.w400,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (widget.urduName != null &&
                                    widget.urduName!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.urduName!,
                                    style: AppTypography.urduBody.copyWith(
                                      color: AppColors.primary,
                                    ),
                                    textDirection: TextDirection.rtl,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          AnimatedRotation(
                            turns: _expanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 240),
                            child: IconButton(
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 22,
                                color: AppColors.textTertiary,
                              ),
                              onPressed: _toggleExpanded,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s1),
                          ...widget.actions,
                        ],
                      ),
                    ),
                  ),
                  ClipRect(
                    child: AnimatedBuilder(
                      animation: _heightFactor,
                      builder: (context, child) => Align(
                        heightFactor: _heightFactor.value,
                        child: child,
                      ),
                      child: widget.expandedBody,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
