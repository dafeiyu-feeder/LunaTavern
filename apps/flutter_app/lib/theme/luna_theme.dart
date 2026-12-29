import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/theme_pack.dart';

/// Builds a cohesive flagship MaoBox/Xingye Material 3 theme from a [ThemePack].
class LunaTheme {
  LunaTheme._();

  static ThemeData buildTheme(ThemePack pack) {
    final isDark = pack.isDark;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: pack.accent,
      brightness: brightness,
      primary: pack.accent,
      secondary: pack.accentSecondary,
      surface: pack.bgSurface,
    );

    final baseTextTheme = isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    final scale = pack.fontScale.clamp(0.85, 1.35);

    TextStyle? scaleStyle(TextStyle? style, {double? height}) {
      if (style == null) return null;
      return style.copyWith(
        fontSize: style.fontSize != null ? style.fontSize! * scale : null,
        color: pack.textPrimary,
        height: height ?? style.height,
      );
    }

    final textTheme = baseTextTheme.copyWith(
      headlineLarge: scaleStyle(baseTextTheme.headlineLarge),
      headlineMedium: scaleStyle(baseTextTheme.headlineMedium),
      headlineSmall: scaleStyle(baseTextTheme.headlineSmall),
      titleLarge: scaleStyle(baseTextTheme.titleLarge),
      titleMedium: scaleStyle(baseTextTheme.titleMedium),
      titleSmall: scaleStyle(baseTextTheme.titleSmall),
      bodyLarge: scaleStyle(baseTextTheme.bodyLarge, height: 1.55),
      bodyMedium: scaleStyle(baseTextTheme.bodyMedium, height: 1.5),
      bodySmall: scaleStyle(baseTextTheme.bodySmall)?.copyWith(color: pack.textSecondary),
      labelLarge: scaleStyle(baseTextTheme.labelLarge),
      labelMedium: scaleStyle(baseTextTheme.labelMedium),
      labelSmall: scaleStyle(baseTextTheme.labelSmall)?.copyWith(color: pack.textSecondary),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pack.bgPrimary,
      canvasColor: pack.bgPrimary,
      cardColor: pack.bgSurface,
      dividerColor: isDark
          ? Colors.white.withValues(alpha: 0.09)
          : Colors.black.withValues(alpha: 0.08),
      splashFactory: InkSparkle.splashFactory,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: pack.textPrimary,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: systemOverlayStyle(pack),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: pack.bgSurface.withValues(alpha: isDark ? 0.94 : 0.97),
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: pack.bgSurface.withValues(alpha: isDark ? 0.96 : 0.98),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xEE181D30)
            : const Color(0xEE1E293B),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.07)
            : Colors.black.withValues(alpha: 0.045),
        hintStyle: TextStyle(color: pack.textSecondary.withValues(alpha: 0.78)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: glassBorderColor(pack)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: glassBorderColor(pack)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: pack.accent.withValues(alpha: 0.85), width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: pack.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: pack.textPrimary,
          side: BorderSide(color: glassBorderColor(pack)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static SystemUiOverlayStyle systemOverlayStyle(ThemePack pack) {
    final lightIcons = pack.isDark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: lightIcons ? Brightness.light : Brightness.dark,
      systemNavigationBarIconBrightness: lightIcons ? Brightness.light : Brightness.dark,
      statusBarBrightness: lightIcons ? Brightness.dark : Brightness.light,
    );
  }

  static Color glassFillColor(ThemePack pack, {double? alpha}) {
    final a = alpha ?? (pack.isDark ? 0.62 : 0.78);
    return pack.bgSurface.withValues(alpha: a);
  }

  static Color glassBorderColor(ThemePack pack, {double? alpha}) {
    final a = alpha ?? (pack.isDark ? 0.14 : 0.12);
    return (pack.isDark ? Colors.white : Colors.black).withValues(alpha: a);
  }

  static LinearGradient accentGradient(ThemePack pack) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [pack.accent, pack.accentSecondary],
    );
  }

  static LinearGradient backgroundAmbientGradient(ThemePack pack) {
    if (pack.isDark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(pack.bgPrimary, pack.accent, 0.08) ?? pack.bgPrimary,
          pack.bgPrimary,
          Color.lerp(pack.bgPrimary, pack.accentSecondary, 0.06) ?? pack.bgPrimary,
        ],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(pack.bgPrimary, pack.accent, 0.06) ?? pack.bgPrimary,
        pack.bgPrimary,
        Color.lerp(pack.bgPrimary, pack.accentSecondary, 0.05) ?? pack.bgPrimary,
      ],
    );
  }

  /// Parses an optional hex string (like `#7dd3fc`) from character extensions.
  static Color? parseHexColor(Object? raw) {
    if (raw is! String) return null;
    final cleaned = raw.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final v = int.tryParse('FF$cleaned', radix: 16);
      return v != null ? Color(v) : null;
    }
    if (cleaned.length == 8) {
      final v = int.tryParse(cleaned, radix: 16);
      return v != null ? Color(v) : null;
    }
    return null;
  }
}
