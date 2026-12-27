import 'package:flutter/material.dart';

const Color kAccent = Color(0xFF0E7C86);
const Color kAccentDark = Color(0xFF4FC6CC);

ThemeData buildLightTheme() {
  const ink = Color(0xFF0F1F1E);
  final scheme = ColorScheme.fromSeed(seedColor: kAccent).copyWith(
    primary: kAccent,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFD3EAEC),
    onPrimaryContainer: const Color(0xFF073B41),
    secondary: const Color(0xFF3C7A6B),
    surface: Colors.white,
    onSurface: ink,
    surfaceContainerHighest: const Color(0xFFEAF1F1),
    outline: const Color(0xFFD2DEDD),
    outlineVariant: const Color(0xFFE6EEEE),
  );
  return _build(scheme, const Color(0xFFF3F7F7), Brightness.light);
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kAccent, brightness: Brightness.dark).copyWith(
    primary: kAccentDark,
    onPrimary: const Color(0xFF04211F),
    primaryContainer: const Color(0xFF10484D),
    onPrimaryContainer: const Color(0xFFCDEDEF),
    secondary: const Color(0xFF7FC9B6),
    surface: const Color(0xFF141F21),
    onSurface: const Color(0xFFE7F1F0),
    surfaceContainerHighest: const Color(0xFF1D2B2D),
    outline: const Color(0xFF33474A),
    outlineVariant: const Color(0xFF243438),
  );
  return _build(scheme, const Color(0xFF0A1213), Brightness.dark);
}

ThemeData _build(ColorScheme scheme, Color scaffold, Brightness brightness) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: 'Almarai',
    scaffoldBackgroundColor: scaffold,
  );
  final text = base.textTheme;
  return base.copyWith(
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      bodyMedium: text.bodyMedium?.copyWith(height: 1.5),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scaffold,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => base.textTheme.labelMedium?.copyWith(
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w400,
          color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: brightness == Brightness.dark ? 0.6 : 0.55),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.onSurface,
      contentTextStyle: base.textTheme.bodyMedium?.copyWith(color: scheme.surface),
    ),
  );
}
