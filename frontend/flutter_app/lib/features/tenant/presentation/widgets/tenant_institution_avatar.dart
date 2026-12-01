import 'package:flutter/material.dart';

import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/madrasa_profile_dto.dart';

class TenantInstitutionAvatar extends StatelessWidget {
  const TenantInstitutionAvatar({
    super.key,
    this.profile,
    this.size = 40,
    this.iconSize,
  });

  final MadrasaProfileDto? profile;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final logoUrl = profile?.logoUrl;
    final hasLogo = logoUrl != null && logoUrl.isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySubtle,
        border: Border.all(color: AppColors.primarySubtleBorder),
        image: hasLogo
            ? DecorationImage(image: NetworkImage(logoUrl), fit: BoxFit.cover)
            : null,
      ),
      child: hasLogo
          ? null
          : Icon(
              Icons.mosque_outlined,
              color: AppColors.primary,
              size: iconSize ?? size * 0.52,
            ),
    );
  }
}
