import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const brand = Color(0xFFC8102E); // newsroom red
  static const brandDark = Color(0xFF9B0C23);
  static const ink = Color(0xFF15171C);
  static const muted = Color(0xFF666B73);
  static const line = Color(0xFFE4E5E8);
  static const paper = Color(0xFFF5F5F3);
  static const maroon = Color(0xFF2B0B12); // video band, footer, shorts
}

class AppText {
  /// Headlines: Mukta has strong, compact Devanagari display weights.
  static TextStyle headline(double size,
          {Color color = AppColors.ink, FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.mukta(
          fontSize: size, fontWeight: weight, color: color, height: 1.3);

  /// Long-form reading text.
  static TextStyle body(double size, {Color color = AppColors.ink}) =>
      GoogleFonts.notoSansDevanagari(fontSize: size, color: color, height: 1.75);

  static TextStyle meta({Color color = AppColors.muted}) =>
      GoogleFonts.notoSansDevanagari(fontSize: 12.5, color: color);

  static TextStyle label({Color color = AppColors.brand}) =>
      GoogleFonts.mukta(fontSize: 13.5, fontWeight: FontWeight.w700, color: color);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brand, primary: AppColors.brand),
    scaffoldBackgroundColor: Colors.white,
  );
  return base.copyWith(
    textTheme: GoogleFonts.notoSansDevanagariTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
  );
}
