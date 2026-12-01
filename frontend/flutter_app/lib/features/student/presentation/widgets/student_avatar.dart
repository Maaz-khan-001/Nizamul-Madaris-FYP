import 'package:flutter/material.dart';

import '../../../../theme/app_theme_tokens.dart';

class StudentAvatar extends StatelessWidget {
  const StudentAvatar({
    super.key,
    required this.fullName,
    this.photoUrl,
    this.size = 44,
    this.iconSize,
  });

  final String fullName;
  final String? photoUrl;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final resolvedPhoto = _resolvePhotoUrl(photoUrl);
    if (resolvedPhoto != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primarySubtleBorder),
        ),
        child: ClipOval(
          child: Image.network(
            resolvedPhoto,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _fallback(),
          ),
        ),
      );
    }
    return _fallback();
  }

  String? _resolvePhotoUrl(String? value) {
    return null;
  }

  Widget _fallback() {
    final trimmedName = fullName.trim();
    final initial = trimmedName.isNotEmpty ? trimmedName[0].toUpperCase() : '';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySubtle,
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: initial.isEmpty
          ? Icon(
              Icons.person_rounded,
              color: AppColors.primary,
              size: iconSize ?? size * 0.52,
            )
          : Text(
              initial,
              style: AppTypography.h4.copyWith(
                color: AppColors.primary,
                fontSize: size * 0.44,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
