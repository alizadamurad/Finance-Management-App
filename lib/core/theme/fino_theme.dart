import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'fino_colors.dart';
import 'fino_design_tokens.dart';
import 'fino_theme_type.dart';

abstract final class FinoTheme {
  static ThemeData build(FinoThemeType type) {
    final colors = FinoColors.fromType(type);
    final isDark = type.isDark;

    final baseTextTheme =
        (isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme)
            .apply(
              fontFamily: 'PlusJakartaSans',
              bodyColor: colors.textPrimary,
              displayColor: colors.textPrimary,
            );

    final colorScheme = ColorScheme(
      brightness: type.brightness,
      primary: colors.safe,
      onPrimary: Colors.white,
      secondary: colors.ai,
      onSecondary: Colors.white,
      error: colors.danger,
      onError: Colors.white,
      surface: colors.cardBg,
      onSurface: colors.textPrimary,
      surfaceContainerHighest: colors.subtleBg,
      outline: colors.cardBorder,
      outlineVariant: colors.cardBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: type.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.bg,
      textTheme: baseTextTheme.copyWith(
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        titleSmall: baseTextTheme.titleSmall?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: colors.textSecondary,
        ),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        labelMedium: baseTextTheme.labelMedium?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        labelSmall: baseTextTheme.labelSmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: colors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: FinoRadius.all(FinoRadius.card),
          side: BorderSide(color: colors.cardBorder, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.subtleBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        hintStyle: TextStyle(
          color: colors.textSecondary.withValues(alpha: 0.75),
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: FinoRadius.all(FinoRadius.input),
          borderSide: BorderSide(color: colors.cardBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: FinoRadius.all(FinoRadius.input),
          borderSide: BorderSide(color: colors.safe, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: FinoRadius.all(FinoRadius.input),
          borderSide: BorderSide(color: colors.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: FinoRadius.all(FinoRadius.input),
          borderSide: BorderSide(color: colors.danger, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.safe,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: FinoRadius.all(FinoRadius.buttonPrimary),
          ),
          textStyle: baseTextTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.cardBg,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: colors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: FinoRadius.top(FinoRadius.sheet),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.toastBg,
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: colors.safe,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: FinoRadius.all(FinoRadius.toast),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.safe;
          return colors.cardBorder;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      extensions: [colors],
    );
  }
}

/// Herhangi bir widget içinde hızlı erişim: `context.finoColors.safe`
extension FinoThemeContext on BuildContext {
  FinoColors get finoColors => Theme.of(this).extension<FinoColors>()!;
  TextTheme get finoText => Theme.of(this).textTheme;
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;
}
