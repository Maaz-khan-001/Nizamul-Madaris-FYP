import '../../../../core/config/env_config.dart';
import 'package:flutter/material.dart';

import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/teacher_dto.dart';

class TeacherAvatar extends StatelessWidget {
  const TeacherAvatar({super.key, this.profile, this.size = 40, this.iconSize});

  final TeacherProfileDto? profile;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    String? photo = profile?.photoUrl?.trim();
    if (photo != null && photo.isNotEmpty) {
      if (!photo.startsWith('http://') && !photo.startsWith('https://')) {
        final baseUrl = EnvConfig.apiBaseUrl.replaceAll(
          RegExp(r'/api/v1/?$'),
          '',
        );
        final cleanPath = photo.startsWith('/') ? photo : '/$photo';
        photo = '$baseUrl$cleanPath';
      }
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primarySubtleBorder),
        ),
        child: ClipOval(
          child: Image.network(
            photo,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildFallback(),
          ),
        ),
      );
    }
    return _buildFallback();
  }

  Widget _buildFallback() {
    final name = profile?.fullName.trim() ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySubtle,
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      alignment: Alignment.center,
      child: initial.isNotEmpty
          ? Text(
              initial,
              style: AppTypography.h4.copyWith(
                color: AppColors.primary,
                fontSize: size * 0.44,
                fontWeight: FontWeight.w700,
              ),
            )
          : Icon(
              Icons.person_rounded,
              color: AppColors.primary,
              size: iconSize ?? size * 0.52,
            ),
    );
  }
}
