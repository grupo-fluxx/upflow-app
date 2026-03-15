import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const EdgeInsets paddingSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingMd = EdgeInsets.all(md);
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);
  static const EdgeInsets horizontalMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets verticalMd = EdgeInsets.symmetric(vertical: md);
}

class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 26;
}

class AppBrandColors {
  static const tealPrimary = Color(0xFF00879A);

  static const sleepDeepBlue = Color(0xFF0E2A47);
  static const mindDeepPurple = Color(0xFF2A1E4A);
  static const ambientSlate = Color(0xFF22333B);

  static LinearGradient heroGradient(ColorScheme cs) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [cs.primary, cs.tertiary],
      );

  static LinearGradient sleepGradient(ColorScheme cs) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [sleepDeepBlue, cs.primary.withValues(alpha: 0.85)],
      );

  static LinearGradient mindGradient(ColorScheme cs) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [mindDeepPurple, cs.primary.withValues(alpha: 0.85)],
      );

  static LinearGradient ambientGradient(ColorScheme cs) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [ambientSlate, cs.primary.withValues(alpha: 0.75)],
      );
}

class LightModeColors {
  static const surface = Color(0xFFFCFDFD);
  static const background = Color(0xFFF6F9FA);
  static const onSurface = Color(0xFF101418);
  static const onSurfaceVariant = Color(0xFF3E4A53);

  static const secondary = Color(0xFF3A5C63);
  static const tertiary = Color(0xFF4B6BDB);

  static const outline = Color(0xFF82919C);
  static const outlineVariant = Color(0xFFDDE6EA);

  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
}

class DarkModeColors {
  static const surface = Color(0xFF0F1418);
  static const background = Color(0xFF0B1014);
  static const onSurface = Color(0xFFE6EEF2);
  static const onSurfaceVariant = Color(0xFFB8C7D0);

  static const secondary = Color(0xFF86AEB5);
  static const tertiary = Color(0xFF9FB0FF);

  static const outline = Color(0xFF8A98A3);
  static const outlineVariant = Color(0xFF2A353C);

  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);
}

ThemeData get lightTheme {
  final scheme = ColorScheme.light(
    primary: AppBrandColors.tealPrimary,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFB7EEF2),
    onPrimaryContainer: const Color(0xFF00363D),
    secondary: LightModeColors.secondary,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFCFE8EA),
    onSecondaryContainer: const Color(0xFF0E2E33),
    tertiary: LightModeColors.tertiary,
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFFDDE3FF),
    onTertiaryContainer: const Color(0xFF101B3F),
    error: LightModeColors.error,
    onError: LightModeColors.onError,
    surface: LightModeColors.surface,
    onSurface: LightModeColors.onSurface,
    surfaceContainerHighest: const Color(0xFFF0F4F6),
    onSurfaceVariant: LightModeColors.onSurfaceVariant,
    outline: LightModeColors.outline,
    outlineVariant: LightModeColors.outlineVariant,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: Brightness.light,
    scaffoldBackgroundColor: LightModeColors.background,
    textTheme: _textTheme(scheme),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: _textTheme(scheme).titleMedium,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.9)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.4)),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape:
            WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
        textStyle: WidgetStatePropertyAll(_textTheme(scheme).labelLarge),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape:
            WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
        textStyle: WidgetStatePropertyAll(_textTheme(scheme).labelLarge),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.outlineVariant,
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
      trackHeight: 4,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(_textTheme(scheme).labelSmall),
    ),
  );
}

ThemeData get darkTheme {
  final scheme = ColorScheme.dark(
    primary: AppBrandColors.tealPrimary,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFF004F5A),
    onPrimaryContainer: const Color(0xFFB7EEF2),
    secondary: DarkModeColors.secondary,
    onSecondary: const Color(0xFF0B1F23),
    secondaryContainer: const Color(0xFF16343A),
    onSecondaryContainer: const Color(0xFFCFE8EA),
    tertiary: DarkModeColors.tertiary,
    onTertiary: const Color(0xFF151A38),
    tertiaryContainer: const Color(0xFF242A54),
    onTertiaryContainer: const Color(0xFFDDE3FF),
    error: DarkModeColors.error,
    onError: DarkModeColors.onError,
    surface: DarkModeColors.surface,
    onSurface: DarkModeColors.onSurface,
    surfaceContainerHighest: const Color(0xFF151D22),
    onSurfaceVariant: DarkModeColors.onSurfaceVariant,
    outline: DarkModeColors.outline,
    outlineVariant: DarkModeColors.outlineVariant,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: DarkModeColors.background,
    textTheme: _textTheme(scheme),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: _textTheme(scheme).titleMedium,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.9)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.4)),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape:
            WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
        textStyle: WidgetStatePropertyAll(_textTheme(scheme).labelLarge),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape:
            WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
        textStyle: WidgetStatePropertyAll(_textTheme(scheme).labelLarge),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.outlineVariant,
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
      trackHeight: 4,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(_textTheme(scheme).labelSmall),
    ),
  );
}

TextTheme _textTheme(ColorScheme scheme) {
  final base = GoogleFonts.interTextTheme();
  return base.copyWith(
    headlineSmall: base.headlineSmall
        ?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface, height: 1.15),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
    titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
    bodyLarge: base.bodyLarge?.copyWith(color: scheme.onSurface, height: 1.5),
    bodyMedium: base.bodyMedium?.copyWith(color: scheme.onSurface, height: 1.5),
    bodySmall: base.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
    labelSmall:
        base.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant),
  );
}
