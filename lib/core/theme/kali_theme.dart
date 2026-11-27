// ========================
// KALI — Design System (Stitch Gym Performance)
// ========================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum DualMode { light, dark }

class KaliColors {
  // ── Stitch Gym Performance Palette (Private Consts) ──
  static const _kPrimary = Color(0xFFFF4500);    // Lava Orange (Accent)
  static const _kBackground = Color(0xFF0F1115); // Charcoal / Near-black
  static const _kSurface = Color(0xFF181A1F);    // Card surface
  static const _kText = Color(0xFFFFFFFF);       // High contrast text
  static const _kTextSecondary = Color(0xFF9CA3AF); // Muted text
  static const _kBorder = Color(0xFF2D313A);     // Subtle borders
  
  // Public consts (that don't conflict with method names)
  static const border = _kBorder;
  static const success = Color(0xFF10B981);    // Deep Green (Success)
  static const limitExceeded = Color(0xFFEF4444); // Error / Limit exceeded

  // ── Accessor Methods (Public API) ──
  // These match the calls: KaliColors.primary(mode)
  static Color primary(DualMode mode) => _kPrimary;
  static Color background(DualMode mode) => _kBackground;
  static Color surface(DualMode mode) => _kSurface;
  static Color text(DualMode mode) => _kText;
  static Color textSecondary(DualMode mode) => _kTextSecondary;
  static Color card(DualMode mode) => _kSurface;

  static LinearGradient gradient(DualMode mode) => const LinearGradient(
    colors: [_kPrimary, Color(0xFFFF6D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Legacy Compatibility Aliases ──
  static Color primaryColor(DualMode mode) => _kPrimary;
  static Color backgroundColor(DualMode mode) => _kBackground;
  static Color surfaceColor(DualMode mode) => _kSurface;
  static Color textColor(DualMode mode) => _kText;
  static Color textSecondaryColor(DualMode mode) => _kTextSecondary;
  static Color cardColor(DualMode mode) => _kSurface;
  
  // For Theme definition below
  static const kPrimary = _kPrimary;
  static const kBackground = _kBackground;
  static const kSurface = _kSurface;
  static const kText = _kText;
  static const kTextSecondary = _kTextSecondary;

  // ── Restore Missing Constants for Onboarding ──
  // Linking all gradients to the new Lava Orange style
  static const lightGradientStart = _kPrimary;
  static const lightGradientEnd = Color(0xFFFF6D00);
  static const darkGradientStart = _kPrimary;
  static const darkGradientEnd = Color(0xFFFF6D00);
}

class KaliTheme {
  static TextTheme _textTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w700, color: KaliColors.kText),
      displayMedium: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: KaliColors.kText),
      displaySmall: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w600, color: KaliColors.kText),
      headlineMedium: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: KaliColors.kText),
      headlineSmall: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: KaliColors.kText),
      titleLarge: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: KaliColors.kText),
      titleMedium: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w500, color: KaliColors.kText),
      bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w400, color: KaliColors.kText), 
      bodyMedium: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w400, color: KaliColors.kTextSecondary),
      bodySmall: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w400, color: KaliColors.kTextSecondary),
      labelLarge: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: KaliColors.kText),
    );
  }

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: KaliColors.kPrimary,
        secondary: KaliColors.kPrimary,
        surface: KaliColors.kSurface,
        background: KaliColors.kBackground,
        error: Color(0xFFEF4444),
      ),
      scaffoldBackgroundColor: KaliColors.kBackground,
      textTheme: _textTheme(),
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: KaliColors.kBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: KaliColors.kText,
        ),
        iconTheme: const IconThemeData(color: KaliColors.kText),
      ),
      cardTheme: CardThemeData(
        color: KaliColors.kSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: KaliColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KaliColors.kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: KaliColors.kText,
          side: const BorderSide(color: KaliColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KaliColors.kSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: KaliColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: KaliColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: KaliColors.kPrimary),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: KaliColors.kTextSecondary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: KaliColors.kSurface,
        selectedItemColor: KaliColors.kPrimary,
        unselectedItemColor: KaliColors.kTextSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: KaliColors.kSurface,
        selectedColor: KaliColors.kPrimary,
        labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KaliColors.border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
    );
  }

  // Backwards compatibility for main.dart calls
  static ThemeData lightTheme(DualMode mode) => theme;
  static ThemeData darkTheme(DualMode mode) => theme;
}
