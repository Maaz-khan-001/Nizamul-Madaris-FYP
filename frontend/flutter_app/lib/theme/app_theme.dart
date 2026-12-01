import 'package:flutter/material.dart';
import 'app_theme_tokens.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.textInverse,
      primaryContainer: AppColors.primarySubtle,
      onPrimaryContainer: AppColors.primaryPressed,
      secondary: AppColors.accent,
      onSecondary: AppColors.textInverse,
      secondaryContainer: AppColors.accentSubtle,
      onSecondaryContainer: AppColors.accentPressed,
      error: AppColors.error,
      onError: AppColors.textInverse,
      errorContainer: AppColors.errorSubtle,
      surface: AppColors.surfaceDefault,
      onSurface: AppColors.textPrimary,
      outline: AppColors.borderDefault,
      outlineVariant: AppColors.borderStrong,
      surfaceContainerHighest: AppColors.surfaceSunken,
    ),

    scaffoldBackgroundColor: AppColors.surfaceCanvas,

    textTheme:
        const TextTheme(
          displayLarge: AppTypography.display,
          headlineLarge: AppTypography.h1,
          headlineMedium: AppTypography.h2,
          headlineSmall: AppTypography.h3,
          titleLarge: AppTypography.h4,

          titleMedium: AppTypography.bodySmall,
          titleSmall: AppTypography.h6,
          bodyLarge: AppTypography.bodyLarge,
          bodyMedium: AppTypography.body,
          bodySmall: AppTypography.bodySmall,
          labelLarge: AppTypography.buttonText,
          labelMedium: AppTypography.formLabel,
          labelSmall: AppTypography.caption,
        ).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        disabledBackgroundColor: AppColors.disabledBg,
        disabledForegroundColor: AppColors.disabledText,
        minimumSize: const Size(0, AppDimensions.buttonHeightDefault),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        textStyle: AppTypography.buttonText,
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
        minimumSize: const Size(0, AppDimensions.buttonHeightDefault),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        textStyle: AppTypography.buttonText,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s2,
        ),
        textStyle: AppTypography.buttonText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceDefault,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      constraints: const BoxConstraints(minHeight: AppDimensions.inputHeight),
      labelStyle: AppTypography.formLabel.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w400,
      ),
      hintStyle: AppTypography.body.copyWith(color: AppColors.textTertiary),
      helperStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.textSecondary,
      ),
      errorStyle: AppTypography.bodySmall.copyWith(color: AppColors.error),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(
          color: AppColors.borderDefault,
          width: 1.5,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(
          color: AppColors.borderDefault,
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.disabledBg, width: 1.5),
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.surfaceDefault,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: const BorderSide(color: AppColors.primarySubtleBorder),
      ),
      margin: EdgeInsets.zero,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surfaceDefault,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: AppTypography.h5,
      iconTheme: IconThemeData(color: AppColors.textPrimary, size: 24),
      actionsIconTheme: IconThemeData(color: AppColors.textSecondary, size: 24),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceDefault,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textTertiary,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: AppTypography.caption,
      unselectedLabelStyle: AppTypography.caption,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceSunken,
      selectedColor: AppColors.primary,
      checkmarkColor: AppColors.textInverse,
      showCheckmark: false,
      labelStyle: AppTypography.bodySmall.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.textInverse
              : AppColors.textPrimary,
        ),
      ),
      secondaryLabelStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.textInverse,
        fontWeight: FontWeight.w600,
      ),
      side: const BorderSide(color: AppColors.borderDefault),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
    ),

    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.surfaceDefault,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.textInverse
              : AppColors.textPrimary,
        ),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.borderDefault,
      thickness: 1,
      space: 1,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceDefault,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      titleTextStyle: AppTypography.h4.copyWith(color: AppColors.textPrimary),
      contentTextStyle: AppTypography.body.copyWith(
        color: AppColors.textSecondary,
      ),
      elevation: 0,
      shadowColor: AppColors.modalShadow,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: AppTypography.body.copyWith(
        color: AppColors.textInverse,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
    ),

    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: AppColors.surfaceDefault,
      selectedIconTheme: IconThemeData(color: AppColors.primary, size: 24),
      unselectedIconTheme: IconThemeData(
        color: AppColors.textSecondary,
        size: 24,
      ),
      selectedLabelTextStyle: AppTypography.body,
      unselectedLabelTextStyle: AppTypography.body,
      indicatorColor: AppColors.primarySubtle,
      elevation: 0,
      minWidth: AppDimensions.sidebarCollapsedWeb,
      minExtendedWidth: AppDimensions.sidebarWidthWeb,
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabledControl;
        }
        if (states.contains(WidgetState.selected)) {
          return AppColors.textInverse;
        }
        return AppColors.textTertiary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabledBg;
        }
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.borderDefault;
      }),
    ),
  );
}
