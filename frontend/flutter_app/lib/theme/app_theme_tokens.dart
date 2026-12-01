import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFF0E7C66);
  static const background = Color(0xFFFFFFFF);
  static const accent = Color(0xFFF9A826);
  static const primaryHover = Color(0xFF0C6B58);
  static const primaryPressed = Color(0xFF09584A);
  static const primarySubtle = Color(0xFFE6F3EF);
  static const primarySubtleBorder = Color(0xFFBFE0D6);

  static const accentHover = Color(0xFFE0951A);
  static const accentPressed = Color(0xFFC57F12);
  static const accentSubtle = Color(0xFFFEF3DF);

  static const success = Color(0xFF1F9254);
  static const successSubtle = Color(0xFFE7F6EC);
  static const warning = Color(0xFFB8740A);
  static const warningSubtle = Color(0xFFFEF3DF);
  static const error = Color(0xFFD5392E);
  static const errorSubtle = Color(0xFFFBEAE8);
  static const info = Color(0xFF2563A8);
  static const infoSubtle = Color(0xFFE8F1FA);

  static const textPrimary = Color(0xFF161B1A);
  static const textSecondary = Color(0xFF47524F);
  static const textTertiary = Color(0xFF626E6B);
  static const textInverse = Color(0xFFFFFFFF);
  static const borderDefault = Color(0xFFE3E7E5);
  static const borderStrong = Color(0xFFC7CECC);
  static const surfaceDefault = Color(0xFFFFFFFF);

  static const surfaceCanvas = Color(0xFFF2F8F6);
  static const surfaceSunken = Color(0xFFE4EBE8);
  static const disabledBg = Color(0xFFF1F3F2);

  static const disabledText = Color(0xFFA7B0AE);

  static const disabledControl = Color(0xFFC7CECC);
  static const overlay = Color(0x7A161B1A);
  static const modalShadow = Color(0x29161B1A);
}

class AppRadius {
  AppRadius._();

  static const sm = 8.0;
  static const md = 10.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const xxl = 20.0;

  static const pill = 10.0;
}

class AppSpacing {
  AppSpacing._();

  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 20.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
  static const s10 = 40.0;
  static const s12 = 48.0;
  static const s16 = 64.0;
}

class AppElevation {
  AppElevation._();

  static const restingCard = [
    BoxShadow(color: Color(0x0D161B1A), blurRadius: 10, offset: Offset(0, 3)),
  ];

  static const floatingCardExtra = [
    BoxShadow(color: Color(0x14161B1A), blurRadius: 16, offset: Offset(0, 5)),
  ];

  static List<BoxShadow> get floatingCard => [
    ...restingCard,
    ...floatingCardExtra,
  ];

  static const modal = [
    BoxShadow(color: Color(0x29161B1A), blurRadius: 48, offset: Offset(0, 16)),
  ];
}

class AppSurfaces {
  AppSurfaces._();

  static List<BoxShadow> cardShadows({bool emphasized = false}) {
    if (!emphasized) return AppElevation.restingCard;
    return AppElevation.floatingCard;
  }

  static BoxDecoration card({bool emphasized = false}) => BoxDecoration(
    color: AppColors.surfaceDefault,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    border: Border.all(color: AppColors.primarySubtleBorder),
    boxShadow: cardShadows(emphasized: emphasized),
  );
}

class AppDimensions {
  AppDimensions._();

  static const buttonHeightDefault = 48.0;
  static const buttonHeightSmall = 40.0;
  static const inputHeight = 48.0;
  static const touchTargetMin = 44.0;
  static const bottomNavHeight = 64.0;
  static const topBarHeightWeb = 72.0;
  static const sidebarWidthWeb = 260.0;
  static const sidebarCollapsedWeb = 72.0;
  static const fabSize = 56.0;
}

class AppTypography {
  AppTypography._();

  static const fontEnglishHeading = 'Poppins';
  static const fontEnglishBody = 'Inter';
  static const fontUrdu = 'JameelNoori';

  static const display = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
  );
  static const h1 = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
  );
  static const h2 = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
  );
  static const h3 = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
  );
  static const h4 = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w600,
  );
  static const h5 = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
  );
  static const h6 = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );
  static const bodyLarge = TextStyle(
    fontFamily: fontEnglishBody,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );
  static const body = TextStyle(
    fontFamily: fontEnglishBody,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );
  static const bodySmall = TextStyle(
    fontFamily: fontEnglishBody,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );
  static const formLabel = TextStyle(
    fontFamily: fontEnglishBody,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
  );
  static const buttonText = TextStyle(
    fontFamily: fontEnglishHeading,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
  );
  static const caption = TextStyle(
    fontFamily: fontEnglishBody,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
  );

  static const urduHeading = TextStyle(
    fontFamily: fontUrdu,
    fontSize: 21,
    height: 34 / 21,
    fontWeight: FontWeight.w600,
  );
  static const urduBody = TextStyle(
    fontFamily: fontUrdu,
    fontSize: 19,
    height: 34 / 19,
    fontWeight: FontWeight.w400,
  );
  static const urduLabel = TextStyle(
    fontFamily: fontUrdu,
    fontSize: 18,
    height: 32 / 18,
    fontWeight: FontWeight.w400,
  );

  static TextStyle adminUrdu(TextStyle base) => base.copyWith(
    fontFamily: fontUrdu,
    fontSize: (base.fontSize ?? urduBody.fontSize!) + 2,
  );
}
