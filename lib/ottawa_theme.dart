// Keep the framework’s Material imports during the Ottawa V2 update.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

// Mes Km · palette, Inter, échelle d’espacement et rayons.
const pageLight = Color(0xFFFBFCFE);
const pageDark = Color(0xFF111318);
const cardRadius = 16.0;
const controlRadius = 12.0;
const panelPadding = 16.0;
const touchHeight = 48.0;

ThemeData ottawaTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF1D5BD8),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFF7AA7FF) : const Color(0xFF1D5BD8),
        onPrimary: dark ? const Color(0xFF0A2A66) : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF1E3A74)
            : const Color(0xFFDCE7FB),
        onPrimaryContainer: dark
            ? const Color(0xFFD6E2FF)
            : const Color(0xFF10316F),
        surface: dark ? const Color(0xFF1A1D23) : Colors.white,
        onSurface: dark ? const Color(0xFFE8EAEF) : const Color(0xFF1A1C20),
        surfaceContainerHighest: dark
            ? const Color(0xFF242832)
            : const Color(0xFFEAEEF6),
        onSurfaceVariant: dark
            ? const Color(0xFFA7AFBC)
            : const Color(0xFF545C68),
        outline: dark ? const Color(0xFF8C93A0) : const Color(0xFF6E7684),
        outlineVariant: dark
            ? const Color(0xFF3A4048)
            : const Color(0xFFD9DEE8),
      );
  final background = dark ? pageDark : pageLight;
  final button = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(controlRadius),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Inter',
    visualDensity: VisualDensity.standard,
    splashFactory: InkRipple.splashFactory,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, touchHeight),
        shape: button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, touchHeight),
        shape: button,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
      ),
    ),
  );
}
