// ========================
// KALI — Design System Dual Mode
// ========================
// Mode LIGHT (perte) : couleurs apaisantes, tons verts/bleus
// Mode DARK (masse) : couleurs énergiques, tons orange/rouge

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum DualMode { light, dark }

class KaliColors {
  // ── Mode LIGHT (Perte) ──
  static const lightPrimary = Color(0xFF2DD4BF);       // Teal
  static const lightPrimaryDark = Color(0xFF14B8A6);
  static const lightSecondary = Color(0xFF60A5FA);      // Blue
  static const lightAccent = Color(0xFF34D399);          // Green
  static const lightBackground = Color(0xFFF8FAFC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFF1F5F9);
  static const lightText = Color(0xFF1E293B);
  static const lightTextSecondary = Color(0xFF64748B);
  static const lightPositive = Color(0xFF10B981);
  static const lightWarning = Color(0xFFFBBF24);
  static const lightGradientStart = Color(0xFF2DD4BF);
  static const lightGradientEnd = Color(0xFF60A5FA);

  // ── Mode DARK (Masse) ──
  static const darkPrimary = Color(0xFFFF4400);          // Stitch Orange #ff4400
  static const darkPrimaryDark = Color(0xFFE63D00);      // Darker shade of #ff4400
  static const darkSecondary = Color(0xFFFBBF24);        // Yellow
  static const darkAccent = Color(0xFFEF4444);            // Red energy
  static const darkBackground = Color(0xFF0F172A);
  static const darkSurface = Color(0xFF1E293B);
  static const darkCard = Color(0xFF334155);
  static const darkText = Color(0xFFF8FAFC);
  static const darkTextSecondary = Color(0xFF94A3B8);
  static const darkPositive = Color(0xFFFF4400);         // Match primary
  static const darkWarning = Color(0xFFFBBF24);
  static const darkGradientStart = Color(0xFFFF4400);
  static const darkGradientEnd = Color(0xFFEF4444);

  static Color primary(DualMode mode) =>
      mode == DualMode.light ? lightPrimary : darkPrimary;
  static Color background(DualMode mode) =>
      mode == DualMode.light ? lightBackground : darkBackground;
  static Color surface(DualMode mode) =>
      mode == DualMode.light ? lightSurface : darkSurface;
  static Color text(DualMode mode) =>
      mode == DualMode.light ? lightText : darkText;
  static Color textSecondary(DualMode mode) =>
      mode == DualMode.light ? lightTextSecondary : darkTextSecondary;
  static Color card(DualMode mode) =>
      mode == DualMode.light ? lightCard : darkCard;

  static LinearGradient gradient(DualMode mode) => LinearGradient(
        colors: mode == DualMode.light
            ? [lightGradientStart, lightGradientEnd]
            : [darkGradientStart, darkGradientEnd],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

class KaliTheme {
  static TextTheme _textTheme(DualMode mode) {
    final color = KaliColors.text(mode);
    final secondaryColor = KaliColors.textSecondary(mode);

    return TextTheme(
      displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, color: color),
      displayMedium: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700, color: color),
      displaySmall: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, color: color),
      headlineMedium: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: color),
      headlineSmall: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: color),
      titleLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: color),
      titleMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: color),
      bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: color),
      bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: secondaryColor),
      bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: secondaryColor),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: color),
    );
  }

  static ThemeData lightTheme(DualMode mode) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: KaliColors.primary(mode),
        secondary: mode == DualMode.light
            ? KaliColors.lightSecondary
            : KaliColors.darkSecondary,
        surface: KaliColors.lightSurface,
        error: const Color(0xFFEF4444),
      ),
      scaffoldBackgroundColor: KaliColors.lightBackground,
      textTheme: _textTheme(mode),
      appBarTheme: AppBarTheme(
        backgroundColor: KaliColors.lightBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20, fontWeight: FontWeight.w600,
          color: KaliColors.lightText,
        ),
        iconTheme: IconThemeData(color: KaliColors.lightText),
      ),
      cardTheme: CardTheme(
        color: KaliColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Scaled to ROUND_TWELVE
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KaliColors.primary(mode),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KaliColors.lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: KaliColors.lightSurface,
        selectedItemColor: KaliColors.primary(mode),
        unselectedItemColor: KaliColors.lightTextSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: KaliColors.lightCard,
        selectedColor: KaliColors.primary(mode).withOpacity(0.2),
        labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
    );
  }

  static ThemeData darkTheme(DualMode mode) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: KaliColors.primary(mode),
        secondary: mode == DualMode.light
            ? KaliColors.lightSecondary
            : KaliColors.darkSecondary,
        surface: KaliColors.darkSurface,
        error: const Color(0xFFEF4444),
      ),
      scaffoldBackgroundColor: KaliColors.darkBackground,
      textTheme: _textTheme(mode),
      appBarTheme: AppBarTheme(
        backgroundColor: KaliColors.darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20, fontWeight: FontWeight.w600,
          color: KaliColors.darkText,
        ),
        iconTheme: IconThemeData(color: KaliColors.darkText),
      ),
      cardTheme: CardTheme(
        color: KaliColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Scaled to ROUND_TWELVE
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KaliColors.primary(mode),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KaliColors.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: KaliColors.darkSurface,
        selectedItemColor: KaliColors.primary(mode),
        unselectedItemColor: KaliColors.darkTextSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}

