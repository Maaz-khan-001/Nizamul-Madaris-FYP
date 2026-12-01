import 'package:flutter/material.dart';
import '../../../../theme/app_theme_tokens.dart';
import 'auth_bilingual_widgets.dart';

class AuthFormScaffold extends StatelessWidget {
  const AuthFormScaffold({
    super.key,
    required this.title,
    this.urduTitle,
    this.urduSubtitle,
    this.onBack,
    this.showBackButton = true,
    this.hideAppBarTitle = false,
    this.scrollController,
    required this.child,
    this.footer,
  });

  final String title;
  final String? urduTitle;
  final String? urduSubtitle;
  final VoidCallback? onBack;
  final bool showBackButton;

  final bool hideAppBarTitle;
  final ScrollController? scrollController;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width < 360 ? AppSpacing.s4 : AppSpacing.s6;
    final scaffold = Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(
        toolbarHeight: urduTitle != null ? 80 : null,
        backgroundColor: AppColors.surfaceCanvas,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: showBackButton
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              )
            : null,
        title: hideAppBarTitle
            ? null
            : urduTitle != null
            ? BilingualRow(
                english: title,
                urdu: urduTitle,
                englishStyle: AppTypography.h3,
                urduStyle: AppTypography.h3.copyWith(
                  fontFamily: AppTypography.fontUrdu,
                  fontSize: 18,
                  height: 28 / 18,
                ),
              )
            : Text(title, style: AppTypography.h3),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: AppSpacing.s4,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (urduSubtitle != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        urduSubtitle!,
                        style: AppTypography.body.copyWith(
                          fontFamily: AppTypography.fontUrdu,
                          height: 24 / 14,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  if (urduSubtitle != null)
                    const SizedBox(height: AppSpacing.s4),
                  child,
                  if (footer != null) ...[
                    const SizedBox(height: AppSpacing.s6),
                    footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (onBack == null) return scaffold;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack!();
      },
      child: scaffold,
    );
  }
}

class RoleSelectionCard extends StatefulWidget {
  const RoleSelectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.urduSubtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? urduSubtitle;
  final VoidCallback onTap;

  @override
  State<RoleSelectionCard> createState() => _RoleSelectionCardState();
}

class _RoleSelectionCardState extends State<RoleSelectionCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = _pressed
        ? AppColors.primarySubtleBorder
        : AppColors.borderDefault;
    final backgroundColor = _hovered && !_pressed
        ? AppColors.surfaceSunken
        : AppColors.surfaceDefault;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: borderColor),
          ),
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Row(
            children: [
              if (_pressed)
                Container(
                  width: 4,
                  height: 48,
                  margin: const EdgeInsets.only(right: AppSpacing.s3),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(widget.icon, color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: AppTypography.h5),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      widget.subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (widget.urduSubtitle != null) ...[
                      const SizedBox(height: AppSpacing.s1),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          widget.urduSubtitle!,
                          style: AppTypography.bodySmall.copyWith(
                            fontFamily: AppTypography.fontUrdu,
                            fontSize: 18,
                            height: 22 / 13,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
