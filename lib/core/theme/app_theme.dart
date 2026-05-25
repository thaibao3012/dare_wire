import 'package:flutter/material.dart';

/// App-wide Dark Mode + Neon Red/Orange theme.
///
/// Follows the Constitution's UI/UX Design principle:
/// - Dark mode with Neon colors (red/orange) for extremely high contrast
/// - Gen Z aesthetic with soft rounded corners
/// - Large interactive elements for one-handed use
class AppTheme {
  AppTheme._();

  // --- Color Palette ---
  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color backgroundNavy = Color(0xFF0C0C1E);
  static const Color surfaceNavy = Color(0xFF151530);
  static const Color neonRed = Color(0xFFFF4500);
  static const Color neonOrange = Color(0xFFFF8C00);
  static const Color explosionRed = Color(0xFFFF0000);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0x80FFFFFF);

  // --- Shape ---
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 20.0;
  static const double radiusLarge = 24.0;

  // --- Button Style ---
  static final ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: neonRed,
    foregroundColor: textPrimary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusLarge),
    ),
    elevation: 8,
    shadowColor: neonRed.withValues(alpha: 0.5),
    textStyle: const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      letterSpacing: 2,
    ),
  );

  /// Full ThemeData for the MaterialApp (dark mode — default).
  static ThemeData get darkTheme => ThemeData.dark().copyWith(
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: neonRed,
      secondary: neonOrange,
      surface: surface,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
  );

  // --- Light Mode Colors ---
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color lightSurface = Colors.white;
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0x80000000);
  static const Color lightSurfaceNavy = Color(0xFFE8E8F0);
  static const Color lightExplosionBg = Color(0xFFFFF0F0);

  /// Full ThemeData for light mode — preserves neon accents.
  static ThemeData get lightTheme => ThemeData.light().copyWith(
    scaffoldBackgroundColor: lightBackground,
    colorScheme: const ColorScheme.light(
      primary: neonRed,
      secondary: neonOrange,
      surface: lightSurface,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
  );
}
