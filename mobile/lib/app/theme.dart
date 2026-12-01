import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Konsep A: Hardware Minimalist Dark Design Tokens
class BrewTheme {
  static const Color bgCanvas = Color(0xFF0B0D13);
  static const Color cardSurface = Color(0xFF141720);
  static const Color wellSurface = Color(0xFF151821);
  static const Color borderSubtle = Color(0x12FFFFFF); // white @ 7%
  static const Color accentOrange = Color(0xFFFF9500);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bgCanvas,
      colorScheme: const ColorScheme.dark(
        primary: accentOrange,
        surface: cardSurface,
        onPrimary: Colors.black,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),
    );
  }

  static TextStyle mono({
    double size = 12,
    FontWeight weight = FontWeight.w700,
    Color color = textSecondary,
  }) {
    return GoogleFonts.spaceMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }
}
