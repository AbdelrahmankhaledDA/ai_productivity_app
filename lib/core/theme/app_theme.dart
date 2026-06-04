import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_sizes.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static const Locale englishLocale = Locale('en');
  static const Locale arabicLocale = Locale('ar');

  static ThemeData light(Locale locale) => _build(
        brightness: Brightness.light,
        locale: locale,
      );

  static ThemeData dark(Locale locale) => _build(
        brightness: Brightness.dark,
        locale: locale,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Locale locale,
  }) {
    final isLight = brightness == Brightness.light;
    final fontFamily = _fontFamilyFor(locale);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isLight ? AppColors.electricBlue : AppColors.neonAccent,
      onPrimary: AppColors.snow,
      secondary: isLight ? AppColors.electricBlueLight : AppColors.neonGlow,
      onSecondary: AppColors.snow,
      surface: isLight ? AppColors.snow : AppColors.graphite,
      onSurface: isLight ? AppColors.textPrimaryLight : AppColors.textPrimaryDark,
      surfaceContainerHighest:
          isLight ? AppColors.mist : AppColors.graphiteRich,
      onSurfaceVariant:
          isLight ? AppColors.textSecondaryLight : AppColors.textSecondaryDark,
      error: AppColors.error,
      onError: AppColors.snow,
      outline: isLight ? AppColors.borderLight : AppColors.borderDark,
    );

    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final textTheme = _buildTextTheme(
      base: baseTextTheme,
      locale: locale,
      onSurface: colorScheme.onSurface,
      onSurfaceVariant: colorScheme.onSurfaceVariant,
    );

    final borderRadius = BorderRadius.circular(AppSizes.radiusMd);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isLight ? AppColors.pearl : AppColors.obsidian,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor:
            isLight ? AppColors.snow : AppColors.obsidianDeep,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isLight ? AppColors.snow : AppColors.graphite,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.45)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? AppColors.mist : AppColors.graphiteRich,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacingMd,
          vertical: AppSizes.spacingMd,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.8),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppColors.error, width: 1.6),
        ),
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingLg,
            vertical: AppSizes.spacingMd,
          ),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingLg,
            vertical: AppSizes.spacingMd,
          ),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.7)),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingLg,
            vertical: AppSizes.spacingMd,
          ),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline.withValues(alpha: 0.35),
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight ? AppColors.graphite : AppColors.graphiteRich,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textPrimaryDark,
        ),
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isLight ? AppColors.snow : AppColors.graphite,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isLight ? AppColors.snow : AppColors.obsidianDeep,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  static String _fontFamilyFor(Locale locale) {
    if (locale.languageCode == arabicLocale.languageCode) {
      return GoogleFonts.cairo().fontFamily ?? 'Cairo';
    }
    return GoogleFonts.poppins().fontFamily ?? 'Poppins';
  }

  static TextTheme _buildTextTheme({
    required TextTheme base,
    required Locale locale,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    final themed = locale.languageCode == arabicLocale.languageCode
        ? GoogleFonts.cairoTextTheme(base)
        : GoogleFonts.poppinsTextTheme(base);

    return themed.copyWith(
      displayLarge: themed.displayLarge?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: themed.displayMedium?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: themed.headlineLarge?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: themed.headlineMedium?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: themed.headlineSmall?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: themed.titleLarge?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: themed.titleMedium?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: themed.bodyLarge?.copyWith(color: onSurface),
      bodyMedium: themed.bodyMedium?.copyWith(color: onSurface),
      bodySmall: themed.bodySmall?.copyWith(color: onSurfaceVariant),
      labelLarge: themed.labelLarge?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: themed.labelMedium?.copyWith(color: onSurfaceVariant),
      labelSmall: themed.labelSmall?.copyWith(color: onSurfaceVariant),
    );
  }
}
