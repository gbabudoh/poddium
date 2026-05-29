import 'package:flutter/material.dart';

class AppColors {
  // Light base. The scaffold itself is transparent so the [backgroundGradient]
  // shows through app-wide; this solid value is the fallback / gradient anchor.
  static const Color background = Color(0xFFE8EDF2); // light grey-blue
  static const Color surface = Color(0xFFFFFFFF); // white cards
  static const Color surfaceAlt = Color(0xFFF1F4F8); // subtle inset / track

  static const Color primary = Color(0xFF8B5CF6); // Electric Violet
  static const Color secondary = Color(0xFFD4A017); // Gold (readable on light)
  static const Color accent = Color(0xFF3B82F6); // Royal Blue

  static const Color textPrimary = Color(0xFF1A1A20); // near-black
  static const Color textSecondary = Color(0xFF64748B); // slate

  // Subtle separators for light surfaces (replaces old white hairlines).
  static const Color border = Color(0x141A1A20); // ~8% dark
  static const Color divider = Color(0x1F1A1A20); // ~12% dark

  /// Soft light grey -> light gold contrast blend used as the global backdrop.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE8EDF2), // light grey
      Color(0xFFFFFFFF), // white
      Color(0xFFF4EAD2), // light gold
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8B5CF6),
      Color(0xFFD946EF),
    ],
  );

  static const LinearGradient pedestalGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.transparent,
      Color(0x99000000),
    ],
  );
}
