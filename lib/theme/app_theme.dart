import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Dinoyo Kiln & Glaze" warm ceramic editorial palette.
class AppColors {
  static const background = Color(0xFFFBF8F3);
  static const ink = Color(0xFF261A14);
  static const muted = Color(0xFF6B584C);
  static const primary = Color(0xFFA85436);
  static const primaryDark = Color(0xFF7D3A22);
  static const tan = Color(0xFFF2E4D6);
  static const sand = Color(0xFFF3ECE2);
  static const surfaceMuted = Color(0xFFF7F2EA);
  static const border = Color(0xFFE5D8C9);
  static const sage = Color(0xFF5C7355);
  static const brick = Color(0xFFB44332);
  static const whatsapp = Color(0xFF1F9D55);
  static const white = Colors.white;

  static const okBg = Color(0xFFE1ECDC);
  static const okFg = Color(0xFF33572C);
  static const warnBg = Color(0xFFF6E7C8);
  static const warnFg = Color(0xFF7A5311);
  static const offBg = Color(0xFFF1DDD9);
  static const offFg = Color(0xFF8C3528);
}

class AppShadows {
  static const primaryButton = [
    BoxShadow(color: Color(0x2EA85436), blurRadius: 14, offset: Offset(0, 6)),
  ];
  static const whatsappButton = [
    BoxShadow(color: Color(0x2B1F9D55), blurRadius: 14, offset: Offset(0, 6)),
  ];
  static const card = [
    BoxShadow(color: Color(0x0D261A14), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x08261A14), blurRadius: 4, offset: Offset(0, 1)),
  ];
  static const bottomBar = [
    BoxShadow(color: Color(0x12261A14), blurRadius: 20, offset: Offset(0, -4)),
  ];
}

class AppText {
  static TextStyle inter({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double height = 1.5,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle serif({
    required double size,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.ink,
    double height = 1.2,
    double? letterSpacing,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle get h1 => serif(
      size: 30, weight: FontWeight.w700, height: 1.14, letterSpacing: -0.4);
  static TextStyle get h2 => serif(
      size: 22, weight: FontWeight.w700, height: 1.2, letterSpacing: -0.2);
  static TextStyle get h3 => serif(
      size: 19, weight: FontWeight.w700, height: 1.24, letterSpacing: -0.1);
  static TextStyle get cardTitle =>
      inter(size: 15, weight: FontWeight.w700, height: 1.35);
  static TextStyle get body14 =>
      inter(size: 14, color: AppColors.muted, height: 1.55);
  static TextStyle get body13 =>
      inter(size: 13, color: AppColors.muted, height: 1.5);
  static TextStyle get body12 =>
      inter(size: 12, color: AppColors.muted, height: 1.45);
  static TextStyle get label13 =>
      inter(size: 13, weight: FontWeight.w600, height: 1.4);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.background,
      onSurface: AppColors.ink,
      error: AppColors.brick,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.serif(size: 20),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
