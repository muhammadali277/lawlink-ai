import 'package:flutter/material.dart';

class AppTheme {
  // =========================
  // COLORS
  // =========================

  static const Color primary = Color(0xFF1E3A8A);

  static const Color accent = Color(0xFF3B82F6);

  static const Color background = Color(0xFFF4F7FB);

  static const Color darkText = Color(0xFF111827);

  static const Color lightText = Color(0xFF6B7280);

  static const Color cardColor = Colors.white;

  // =========================
  // TOKENS (interim, replaced by the Phase 7 design system)
  // New widgets read colours from here or from Theme.of(context), never
  // from `Colors.*` or inline hex values.
  // =========================

  /// Headings and strong text on light surfaces.
  static const Color ink = Color(0xFF0F172A);

  /// Secondary text and icons.
  static const Color muted = Color(0xFF64748B);

  /// Text and icons on [primary] / [heroGradient].
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF8FAFC);

  /// Tinted background for primary-coloured icons and chips.
  static const Color primarySoft = Color(0xFFDBEAFE);

  static const Color border = Color(0xFFE2E8F0);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);

  /// Soft card shadow colour (black at ~4%).
  static const Color shadow = Color(0x0A000000);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [ink, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: shadow, blurRadius: 16, offset: Offset(0, 8)),
  ];

  // Dark auth screens (login / signup).
  static const Color authPanel = Color(0xFF020617);
  static const Color authText = Color(0xFFCBD5E1);
  static const Color authHint = Color(0xFF94A3B8);

  // =========================
  // LIGHT THEME
  // =========================

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    fontFamily: 'Roboto',

    scaffoldBackgroundColor: background,

    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ),

    // =========================
    // APP BAR THEME
    // =========================
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,

      backgroundColor: Colors.transparent,

      foregroundColor: darkText,

      surfaceTintColor: Colors.transparent,

      titleTextStyle: TextStyle(
        color: darkText,
        fontSize: 26,
        fontWeight: FontWeight.bold,
      ),

      iconTheme: IconThemeData(color: darkText, size: 26),
    ),

    // =========================
    // CARD THEME
    // =========================
    cardTheme: CardThemeData(
      elevation: 0,

      color: cardColor,

      shadowColor: Colors.black12,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),

      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),

    // =========================
    // ELEVATED BUTTON THEME
    // =========================
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,

        foregroundColor: Colors.white,

        elevation: 0,

        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),

    // =========================
    // INPUT THEME
    // =========================
    inputDecorationTheme: InputDecorationTheme(
      filled: true,

      fillColor: Colors.white,

      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),

      hintStyle: const TextStyle(color: lightText),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),

        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),

        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),

        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
    ),

    // =========================
    // CHIP THEME
    // =========================
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,

      selectedColor: accent,

      disabledColor: Colors.grey.shade300,

      labelStyle: const TextStyle(color: darkText, fontWeight: FontWeight.w500),

      secondaryLabelStyle: const TextStyle(color: Colors.white),

      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    // =========================
    // DIVIDER THEME
    // =========================
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE5E7EB),
      thickness: 1,
      space: 1,
    ),

    // =========================
    // ICON THEME
    // =========================
    iconTheme: const IconThemeData(color: darkText, size: 24),

    // =========================
    // TEXT THEME
    // =========================
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: darkText,
      ),

      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: darkText,
      ),

      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: darkText,
      ),

      bodyLarge: TextStyle(fontSize: 16, color: darkText),

      bodyMedium: TextStyle(fontSize: 14, color: lightText),
    ),
  );
}
