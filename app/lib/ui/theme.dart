import 'package:material_ui/material_ui.dart';

import '../core/analysis/analysis_models.dart';

class AppColors {
  static const brand = Color(0xFF1E40AF);
  static const brandDark = Color(0xFF0B1F4B);
  static const accent = Color(0xFF06B6D4);
  static const safe = Color(0xFF16A34A);
  static const suspicious = Color(0xFFF59E0B);
  static const dangerous = Color(0xFFDC2626);

  static Color level(RiskLevel l) => switch (l) {
        RiskLevel.safe => safe,
        RiskLevel.suspicious => suspicious,
        RiskLevel.dangerous => dangerous,
      };

  static Color severity(Severity s) => switch (s) {
        Severity.positive => safe,
        Severity.info => const Color(0xFF3B82F6),
        Severity.low => const Color(0xFFEAB308),
        Severity.medium => suspicious,
        Severity.high => const Color(0xFFEA580C),
        Severity.critical => dangerous,
      };

  static IconData severityIcon(Severity s) => switch (s) {
        Severity.positive => Icons.verified_rounded,
        Severity.info => Icons.info_rounded,
        Severity.low => Icons.flag_rounded,
        Severity.medium => Icons.warning_amber_rounded,
        Severity.high => Icons.gpp_maybe_rounded,
        Severity.critical => Icons.dangerous_rounded,
      };

  static IconData levelIcon(RiskLevel l) => switch (l) {
        RiskLevel.safe => Icons.verified_user_rounded,
        RiskLevel.suspicious => Icons.gpp_maybe_rounded,
        RiskLevel.dangerous => Icons.gpp_bad_rounded,
      };
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: brightness,
  );
  final isDark = brightness == Brightness.dark;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: 'Tajawal',
    // Kurdish letters (ە, ڤ…) missing from Tajawal come from Noto Sans Arabic.
    fontFamilyFallback: const ['NotoSansArabic'],
    scaffoldBackgroundColor: isDark ? const Color(0xFF0B1220) : const Color(0xFFF4F6FB),
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      titleTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: isDark ? const Color(0xFF131C2E) : Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isDark ? const Color(0xFF1F2A40) : const Color(0xFFE6EAF2)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF131C2E) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: isDark ? const Color(0xFF1F2A40) : const Color(0xFFE0E5EE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: isDark ? const Color(0xFF1F2A40) : const Color(0xFFE0E5EE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.all(16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      backgroundColor: isDark ? const Color(0xFF0F1727) : Colors.white,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: 'Tajawal', fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
