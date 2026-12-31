import 'package:flutter/material.dart';

/// Design tokens. Colours map onto the Material roles named here:
/// canvas = surface, surface = surfaceContainer, ink = onSurface,
/// inkMuted = onSurfaceVariant, primary (Open only) = primary.
abstract final class Tokens {
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space24 = 24.0;
  static const radiusPill = 50.0;
  static const radiusTile = 25.0;
}

ThemeData _theme(
  Brightness brightness, {
  required Color canvas,
  required Color surface,
  required Color ink,
  required Color inkMuted,
}) {
  final text = TextStyle(color: ink, letterSpacing: 0);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF25D366),
      brightness: brightness,
      primary: const Color(0xFF25D366),
      onPrimary: const Color(0xFF1C1E21),
      surface: canvas,
      surfaceContainer: surface,
      onSurface: ink,
      onSurfaceVariant: inkMuted,
    ),
    textTheme: TextTheme(
      bodyLarge: text.copyWith(fontSize: 18),
      bodyMedium: text.copyWith(fontSize: 16, height: 22 / 16),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: ink,
      selectionHandleColor: ink,
    ),
  );
}

final lightTheme = _theme(
  Brightness.light,
  canvas: const Color(0xFFFCF5EB),
  surface: const Color(0xFFFFFFFF),
  ink: const Color(0xFF1C1E21),
  inkMuted: const Color(0xFF5E5E5E),
);

final darkTheme = _theme(
  Brightness.dark,
  canvas: const Color(0xFF000000),
  surface: const Color(0xFF1C1E21),
  ink: const Color(0xFFFFFFFF),
  inkMuted: const Color(0xFFB0B0B0),
);
