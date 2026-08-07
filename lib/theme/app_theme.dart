import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary
  static const Color anthropicNearBlack = Color(0xFF141413);
  static const Color terracotta = Color(0xFFC96442);
  static const Color coralAccent = Color(0xFFD97757);

  // Secondary & Accent
  static const Color errorCrimson = Color(0xFFB53333);
  static const Color focusBlue = Color(0xFF3898EC);

  // Surface & Background
  static const Color parchment = Color(0xFFF5F4ED);
  static const Color ivory = Color(0xFFFAF9F5);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color warmSand = Color(0xFFE8E6DC);
  static const Color darkSurface = Color(0xFF30302E);
  static const Color deepDark = Color(0xFF141413);

  // Neutrals & Text
  static const Color charcoalWarm = Color(0xFF4D4C48);
  static const Color oliveGray = Color(0xFF5E5D59);
  static const Color stoneGray = Color(0xFF87867F);
  static const Color darkWarm = Color(0xFF3D3D3A);
  static const Color warmSilver = Color(0xFFB0AEA5);

  // Semantic & Accent
  static const Color borderCream = Color(0xFFF0EEE6);
  static const Color borderWarm = Color(0xFFE8E6DC);
  static const Color borderDark = Color(0xFF30302E);
  static const Color ringWarm = Color(0xFFD1CFC5);
}

class AppTheme {
  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

  static void toggleTheme() {
    themeNotifier.value = themeNotifier.value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  static bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  // Resolvers based on context
  static Color background(BuildContext context) => isDark(context) ? AppColors.deepDark : AppColors.parchment;
  static Color surface(BuildContext context) => isDark(context) ? AppColors.darkSurface : AppColors.ivory;
  static Color textPrimary(BuildContext context) => isDark(context) ? AppColors.ivory : AppColors.anthropicNearBlack;
  static Color textSecondary(BuildContext context) => isDark(context) ? AppColors.warmSilver : AppColors.oliveGray;
  static Color textTertiary(BuildContext context) => isDark(context) ? AppColors.stoneGray : AppColors.stoneGray;
  static Color border(BuildContext context) => isDark(context) ? AppColors.borderDark : AppColors.borderCream;
  static Color borderStrong(BuildContext context) => isDark(context) ? AppColors.darkWarm : AppColors.borderWarm;

  // Typography
  static TextStyle headline(BuildContext context) => GoogleFonts.lora(
        color: textPrimary(context),
        fontWeight: FontWeight.w500,
        height: 1.10,
      );

  static TextStyle body(BuildContext context) => GoogleFonts.inter(
        color: textSecondary(context),
        fontWeight: FontWeight.w400,
        height: 1.60,
      );
      
  static TextStyle sans(BuildContext context) => GoogleFonts.inter(
        color: textPrimary(context),
        fontWeight: FontWeight.w400,
      );

  static TextStyle mono(BuildContext context) => GoogleFonts.firaCode(
        color: textSecondary(context),
        fontWeight: FontWeight.w400,
      );

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.parchment,
      colorScheme: const ColorScheme.light(
        primary: AppColors.terracotta,
        surface: AppColors.ivory,
        onPrimary: AppColors.ivory,
        onSurface: AppColors.anthropicNearBlack,
        error: AppColors.errorCrimson,
      ),
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.deepDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.terracotta,
        surface: AppColors.darkSurface,
        onPrimary: AppColors.ivory,
        onSurface: AppColors.ivory,
        error: AppColors.errorCrimson,
      ),
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}
