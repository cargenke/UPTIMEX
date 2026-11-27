import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_colors.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final background = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final brand = isDark ? BrandColors.dark : BrandColors.light;
    final status = isDark ? StatusColors.dark() : StatusColors.light();

    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.brandRed,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.primaryRed,
          onPrimary: AppColors.white,
          error: isDark ? AppColors.crimsonOnDark : AppColors.crimson,
          onError: isDark ? AppColors.darkBackground : AppColors.white,
          errorContainer: status.danger.container,
          onErrorContainer: status.danger.foreground,
          surface: surface,
          onSurface: text,
          onSurfaceVariant: muted,
          outline: border,
          outlineVariant: border,
        );

    final textTheme = _textTheme(text, muted);

    final roundedInput = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input),
      borderSide: BorderSide(color: border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: kFontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerColor: border,
      extensions: [brand, status],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? surface : AppColors.navTintLight,
        indicatorColor: isDark ? AppColors.navIndicatorDark : AppColors.navIndicatorLight,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? brand.accent : muted),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => textTheme.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected) ? brand.accent : muted,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? surface : AppColors.navTintLight,
        indicatorColor: isDark ? AppColors.navIndicatorDark : AppColors.navIndicatorLight,
        selectedIconTheme: IconThemeData(color: brand.accent),
        unselectedIconTheme: IconThemeData(color: muted),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: brand.accent, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: muted),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: brand.accent,
        unselectedLabelColor: muted,
        indicatorColor: brand.accent,
        labelStyle: textTheme.titleSmall,
        unselectedLabelStyle: textTheme.titleSmall,
        dividerColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(bottom: BorderSide(color: border)),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: border),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: border),
        labelStyle: textTheme.labelMedium,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          foregroundColor: AppColors.white,
          minimumSize: const Size(AppSizes.minTap * 2, AppSizes.minTap),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          minimumSize: const Size(AppSizes.minTap * 2, AppSizes.minTap),
          side: BorderSide(color: border),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brand.accent,
          minimumSize: const Size(AppSizes.minTap, AppSizes.minTap),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(AppSizes.minTap, AppSizes.minTap),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        border: roundedInput,
        enabledBorder: roundedInput,
        focusedBorder: roundedInput.copyWith(
          borderSide: BorderSide(color: brand.accent, width: 2),
        ),
        errorBorder: roundedInput.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: roundedInput.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: muted),
        hintStyle: textTheme.bodyMedium?.copyWith(color: muted),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        errorMaxLines: 3,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(AppSizes.minTap, AppSizes.minTap),
          side: BorderSide(color: border),
          selectedBackgroundColor: status.neutral.container,
          selectedForegroundColor: text,
        ),
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: AppSpacing.md,
        iconColor: muted,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: muted),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: brand.accent),
    );
  }

  /// Inter at 12 / 14 / 16 / 20 / 28.
  static TextTheme _textTheme(Color text, Color muted) {
    TextStyle s(
      double size,
      FontWeight w, {
      Color? color,
      double height = 1.35,
    }) => TextStyle(
      fontFamily: kFontFamily,
      fontSize: size,
      fontWeight: w,
      height: height,
      color: color ?? text,
    );
    return TextTheme(
      displaySmall: s(AppTypeScale.xl, FontWeight.w700, height: 1.2),
      headlineMedium: s(AppTypeScale.xl, FontWeight.w700, height: 1.2),
      headlineSmall: s(AppTypeScale.lg, FontWeight.w700, height: 1.25),
      titleLarge: s(AppTypeScale.lg, FontWeight.w600, height: 1.25),
      titleMedium: s(AppTypeScale.md, FontWeight.w600),
      titleSmall: s(AppTypeScale.sm, FontWeight.w600),
      bodyLarge: s(AppTypeScale.md, FontWeight.w400, height: 1.45),
      bodyMedium: s(AppTypeScale.sm, FontWeight.w400, height: 1.45),
      bodySmall: s(AppTypeScale.xs, FontWeight.w400, color: muted),
      labelLarge: s(AppTypeScale.md, FontWeight.w600, height: 1.2),
      labelMedium: s(AppTypeScale.xs, FontWeight.w600, height: 1.2),
      labelSmall: s(AppTypeScale.xs, FontWeight.w500, height: 1.2),
    );
  }
}
