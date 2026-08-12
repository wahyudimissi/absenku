import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFF3F5FA);
  static const surface = Colors.white;
  static const ink = Color(0xFF15213B);
  static const primary = Color(0xFF1E2A4A);
  static const primarySoft = Color(0xFFE7EAF3);
  static const accent = Color(0xFFFF7A45);
  static const accentDark = Color(0xFFE85F2A);
  static const accentSoft = Color(0xFFFFE7DA);
  static const success = Color(0xFF1FAA59);
  static const successSoft = Color(0xFFE3F8EA);
  static const warning = Color(0xFFF0A324);
  static const warningSoft = Color(0xFFFFF3DC);
  static const danger = Color(0xFFE5484D);
  static const dangerSoft = Color(0xFFFDE7E8);
  static const muted = Color(0xFF7A8194);
  static const border = Color(0xFFE7E9F0);
}

class DarkColors {
  static const bg = Color(0xFF12162A);
  static const surface = Color(0xFF1B2036);
  static const ink = Color(0xFFEDEFF5);
  static const primary = Color(0xFF8B9BFF);
  static const primarySoft = Color(0xFF232A46);
  static const accent = Color(0xFFFF7A45);
  static const accentDark = Color(0xFFE85F2A);
  static const accentSoft = Color(0xFF3A2A22);
  static const success = Color(0xFF1FAA59);
  static const successSoft = Color(0xFF173626);
  static const warning = Color(0xFFF0A324);
  static const warningSoft = Color(0xFF3A2E12);
  static const danger = Color(0xFFE5484D);
  static const dangerSoft = Color(0xFF3A1E20);
  static const muted = Color(0xFF8E96AE);
  static const border = Color(0xFF2A3050);
}

extension CtxColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? DarkColors.bg : AppColors.bg;
  Color get surface => isDark ? DarkColors.surface : AppColors.surface;
  Color get ink => isDark ? DarkColors.ink : AppColors.ink;
  Color get primary => isDark ? DarkColors.primary : AppColors.primary;
  Color get primarySoft =>
      isDark ? DarkColors.primarySoft : AppColors.primarySoft;
  Color get accent => isDark ? DarkColors.accent : AppColors.accent;
  Color get accentDark => isDark ? DarkColors.accentDark : AppColors.accentDark;
  Color get accentSoft => isDark ? DarkColors.accentSoft : AppColors.accentSoft;
  Color get success => isDark ? DarkColors.success : AppColors.success;
  Color get successSoft =>
      isDark ? DarkColors.successSoft : AppColors.successSoft;
  Color get warning => isDark ? DarkColors.warning : AppColors.warning;
  Color get warningSoft =>
      isDark ? DarkColors.warningSoft : AppColors.warningSoft;
  Color get danger => isDark ? DarkColors.danger : AppColors.danger;
  Color get dangerSoft => isDark ? DarkColors.dangerSoft : AppColors.dangerSoft;
  Color get muted => isDark ? DarkColors.muted : AppColors.muted;
  Color get border => isDark ? DarkColors.border : AppColors.border;
}

ThemeData appTheme(bool dark) {
  final bg = dark ? DarkColors.bg : AppColors.bg;
  final surface = dark ? DarkColors.surface : AppColors.surface;
  final ink = dark ? DarkColors.ink : AppColors.ink;
  final primary = dark ? DarkColors.primary : AppColors.primary;
  final border = dark ? DarkColors.border : AppColors.border;
  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(primary: primary, surface: surface, onSurface: ink),
    fontFamily: 'Inter',
    textTheme: const TextTheme().apply(
      bodyColor: ink,
      displayColor: ink,
      fontFamily: 'Inter',
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      labelStyle: TextStyle(
        color: primary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
