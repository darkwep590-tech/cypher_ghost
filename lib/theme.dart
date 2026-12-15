import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFF0A0E1A);
  static const neon = Color(0xFF00E5A0);
  static const purple = Color(0xFF7B61FF);
  static const text = Color(0xFFE8EAF0);
  static const danger = Color(0xFFFF4D6D);
  static const card = Color(0xFF121827);
  static const card2 = Color(0xFF0F1422);
  static const muted = Color(0xFF8A93A6);
  static const line = Color(0xFF1E2638);
}

TextStyle mono({
  double size = 14,
  Color color = C.text,
  FontWeight weight = FontWeight.w600,
  double spacing = 0.4,
}) {
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: size,
    color: color,
    fontWeight: weight,
    letterSpacing: spacing,
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: C.neon,
    brightness: Brightness.dark,
  ).copyWith(
    primary: C.neon,
    secondary: C.purple,
    surface: C.card,
    error: C.danger,
    onPrimary: C.bg,
    onSurface: C.text,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
  );

  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: C.text),
      titleTextStyle: TextStyle(
        color: C.text,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        fontFamily: 'monospace',
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.neon,
        foregroundColor: C.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    ),
    dividerTheme: const DividerThemeData(color: C.line, thickness: 1),
  );
}
