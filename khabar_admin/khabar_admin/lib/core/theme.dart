import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Same brand colours and fonts as the public site.
class AppColors {
  static const brand = Color(0xFFC8102E);
  static const brandDark = Color(0xFF9B0C23);
  static const ink = Color(0xFF15171C);
  static const muted = Color(0xFF666B73);
  static const line = Color(0xFFE4E5E8);
  static const paper = Color(0xFFF5F5F3);
  static const page = Color(0xFFF1F2F4);
  static const maroon = Color(0xFF2B0B12);
  static const green = Color(0xFF1E8E4E);
  static const amber = Color(0xFFB7791F);
  static const blue = Color(0xFF2563EB);
}

class AppText {
  static TextStyle headline(double size,
          {Color color = AppColors.ink, FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.mukta(fontSize: size, fontWeight: weight, color: color, height: 1.25);

  static TextStyle body(double size, {Color color = AppColors.ink}) =>
      GoogleFonts.notoSansDevanagari(fontSize: size, color: color, height: 1.6);

  static TextStyle meta({Color color = AppColors.muted}) =>
      GoogleFonts.notoSansDevanagari(fontSize: 12.5, color: color);

  static TextStyle label({Color color = AppColors.ink}) =>
      GoogleFonts.mukta(fontSize: 14, fontWeight: FontWeight.w700, color: color);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brand, primary: AppColors.brand),
    scaffoldBackgroundColor: AppColors.page,
  );
  return base.copyWith(
    textTheme: GoogleFonts.notoSansDevanagariTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.line)),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.line),
      ),
    ),
  );
}
