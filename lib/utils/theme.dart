import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Color System
// Dark  → "Obsidian Ink"   — deep near-black with indigo undertone
// Light → "Warm Slate"     — warm grey-stone, NOT white, NOT blue-cold
// ─────────────────────────────────────────────────────────────────────────────
class AppColors {
  // ── Dark ─────────────────────────────────────────────────────────────────
  static const bgDark       = Color(0xFF060811);
  static const bg2Dark      = Color(0xFF0B0E1A);
  static const bg3Dark      = Color(0xFF0F1322);
  static const surfaceDark  = Color(0xFF111827);
  static const surface2Dark = Color(0xFF182035);
  static const surface3Dark = Color(0xFF1F2A42);
  static const borderDark   = Color(0xFF1C2B42);
  static const border2Dark  = Color(0xFF263C5C);
  static const textDark     = Color(0xFFEFF2FF);
  static const text2Dark    = Color(0xFF7B90B8);
  static const text3Dark    = Color(0xFF3A5070);

  // ── Light — "Warm Slate" ─────────────────────────────────────────────────
  // Warm grey foundation — like high-quality paper, not a whiteboard
  static const bgLight      = Color(0xFFFFFFFF); // warm parchment
  static const bg2Light     = Color(0xFFF7F7F7); // deeper parchment
  static const bg3Light     = Color(0xFFEFEFEF); // pressed state
  static const surfaceLight  = Color(0xFFFFFFFF); // card — slightly warm white
  static const surface2Light = Color(0xFFF8F8F8); // elevated chip/pill
  static const surface3Light = Color(0xFFEFEFEF); // hover/pressed card
  static const borderLight   = Color(0xFFD0C9C0); // warm grey border
  static const border2Light  = Color(0xFFC0B8AE); // stronger border
  static const textLight     = Color(0xFF1A1612); // very dark warm brown
  static const text2Light    = Color(0xFF5C5349); // medium warm grey
  static const text3Light    = Color(0xFF9C9188); // muted warm grey

  // ── Accents ───────────────────────────────────────────────────────────────
  static const accent      = Color(0xFF4B8EFF); // electric blue
  static const accent2     = Color(0xFF9966FF); // violet
  static const accentCyan  = Color(0xFF00CFFF); // cyan
  static const accentGreen = Color(0xFF00E099); // neon emerald
  static const accent4     = Color(0xFFFF5270); // coral
  static const accent5     = Color(0xFFFFBC2E); // amber
  static const green       = Color(0xFF00C48C);
  static const orange      = Color(0xFFFF8028);
  static const purple      = Color(0xFFAA80FF);
  static const magic       = Color(0xFFC8F050); // lime magic

  // ── On-light accent variants (slightly deeper for contrast on warm bg) ────
  static const accentOnLight  = Color(0xFF2E6EE0); // deeper blue for light bg
  static const accent2OnLight = Color(0xFF7A44DD); // deeper violet
  static const greenOnLight   = Color(0xFF009A6E);
  static const orangeOnLight  = Color(0xFFD96200);
  static const magicOnLight   = Color(0xFF6A9C00); // dark lime for text on light

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const gradientPrimary = [accent, accent2];
  static const gradientMagic   = [magic, Color(0xFF90C800)];
  static const gradientSuccess = [green, accentGreen];
  static const gradientDanger  = [accent4, Color(0xFFFF2D55)];
  static const gradientWarm    = [Color(0xFFFF8028), Color(0xFFFF4B6E)];

  // ── Helpers ───────────────────────────────────────────────────────────────
  static Color hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }

  static Color categoryColor(String cat, {bool light = false}) {
    switch (cat) {
      case 'ringan':   return light ? greenOnLight   : green;
      case 'menengah': return light ? const Color(0xFFB88000) : accent5;
      case 'tinggi':   return light ? orangeOnLight  : orange;
      case 'deep':     return light ? accent2OnLight : purple;
      default:         return light ? accentOnLight  : accent;
    }
  }

  static List<Color> categoryGradient(String cat) {
    switch (cat) {
      case 'ringan':   return [green, accentGreen];
      case 'menengah': return [accent5, const Color(0xFFFF9500)];
      case 'tinggi':   return [orange, const Color(0xFFFF4500)];
      case 'deep':     return [purple, accent2];
      default:         return gradientPrimary;
    }
  }

  static Color glassWhite(double o) => Colors.white.withOpacity(o);
  static Color glassDark(double o)  => const Color(0xFF060811).withOpacity(o);
}

// ─────────────────────────────────────────────────────────────────────────────
// Typography
// ─────────────────────────────────────────────────────────────────────────────
class AppTypography {
  static TextTheme darkTextTheme() => _build(
    h: AppColors.textDark,
    b: AppColors.textDark,
    b2: AppColors.text2Dark,
    b3: AppColors.text3Dark,
  );

  static TextTheme lightTextTheme() => _build(
    h: AppColors.textLight,
    b: AppColors.textLight,
    b2: AppColors.text2Light,
    b3: AppColors.text3Light,
  );

  static TextTheme _build({
    required Color h, required Color b,
    required Color b2, required Color b3,
  }) =>
      TextTheme(
        displayLarge:  GoogleFonts.spaceGrotesk(fontSize: 36, fontWeight: FontWeight.w800, color: h, letterSpacing: -1.5),
        displayMedium: GoogleFonts.spaceGrotesk(fontSize: 28, fontWeight: FontWeight.w700, color: h, letterSpacing: -1.0),
        headlineLarge: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700, color: h, letterSpacing: -0.5),
        headlineMedium:GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w600, color: h),
        titleLarge:    GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: h),
        titleMedium:   GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: h),
        titleSmall:    GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: b2),
        bodyLarge:     GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w400, color: b, height: 1.6),
        bodyMedium:    GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w400, color: b, height: 1.5),
        bodySmall:     GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w400, color: b2),
        labelLarge:    GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: h),
        labelMedium:   GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: b2, letterSpacing: 0.3),
        labelSmall:    GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: b3, letterSpacing: 0.5),
      );

  static TextStyle monoTimer(Color color, double size) =>
      GoogleFonts.jetBrainsMono(fontSize: size, fontWeight: FontWeight.w700, color: color, letterSpacing: 1.5);

  static TextStyle brand(double size) =>
      GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: -0.5);

  static TextStyle caption(bool isDark) => GoogleFonts.plusJakartaSans(
    fontSize: 10, fontWeight: FontWeight.w600,
    color: isDark ? AppColors.text3Dark : AppColors.text3Light,
    letterSpacing: 0.6,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ThemeData
// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  // ── DARK ─────────────────────────────────────────────────────────────────
  static ThemeData dark() => ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bgDark,
    colorScheme: const ColorScheme.dark(
      primary:   AppColors.accent,
      secondary: AppColors.accent2,
      surface:   AppColors.surfaceDark,
      error:     AppColors.accent4,
      onPrimary: Colors.white,
      onSurface: AppColors.textDark,
      surfaceContainerHighest: AppColors.surface2Dark,
    ),
    textTheme: AppTypography.darkTextTheme(),
    cardColor: AppColors.surfaceDark,
    dividerColor: AppColors.borderDark,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bgDark,
      foregroundColor: AppColors.textDark,
      elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
      titleTextStyle: AppTypography.brand(15).copyWith(color: AppColors.textDark),
      iconTheme: const IconThemeData(color: AppColors.textDark),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surfaceDark,
      indicatorColor: AppColors.accent.withOpacity(0.15),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        final sel = s.contains(WidgetState.selected);
        return GoogleFonts.plusJakartaSans(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: sel ? AppColors.accent : AppColors.text3Dark, letterSpacing: 0.2,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
        color: s.contains(WidgetState.selected) ? AppColors.accent : AppColors.text3Dark,
        size: 22,
      )),
      elevation: 0, height: 66,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    inputDecorationTheme: _inputDark(),
    elevatedButtonTheme: _elevatedBtn(),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface2Dark,
      labelStyle: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: const BorderSide(color: AppColors.borderDark),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surface2Dark,
      contentTextStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textDark),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark),
      contentTextStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.text2Dark),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? Colors.white : AppColors.text3Dark),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? AppColors.accent : AppColors.border2Dark),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surfaceDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
  );

  // ── LIGHT ─────────────────────────────────────────────────────────────────
  static ThemeData light() => ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bgLight,
    colorScheme: ColorScheme.light(
      primary:   AppColors.accentOnLight,
      secondary: AppColors.accent2OnLight,
      surface:   AppColors.surfaceLight,
      error:     AppColors.accent4,
      onPrimary: Colors.white,
      onSurface: AppColors.textLight,
      surfaceContainerHighest: AppColors.surface2Light,
    ),
    textTheme: AppTypography.lightTextTheme(),
    cardColor: AppColors.surfaceLight,
    dividerColor: AppColors.borderLight,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bgLight,
      foregroundColor: AppColors.textLight,
      elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
      titleTextStyle: AppTypography.brand(15).copyWith(color: AppColors.textLight),
      iconTheme: const IconThemeData(color: AppColors.textLight),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surfaceLight,
      // Warm amber-tinted indicator on light, not cold blue
      indicatorColor: AppColors.accentOnLight.withOpacity(0.1),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        final sel = s.contains(WidgetState.selected);
        return GoogleFonts.plusJakartaSans(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: sel ? AppColors.accentOnLight : AppColors.text3Light, letterSpacing: 0.2,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
        color: s.contains(WidgetState.selected) ? AppColors.accentOnLight : AppColors.text3Light,
        size: 22,
      )),
      elevation: 0, height: 66,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    inputDecorationTheme: _inputLight(),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentOnLight,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700),
        elevation: 0,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface2Light,
      labelStyle: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textLight),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(color: AppColors.borderLight),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textLight,
      contentTextStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.surfaceLight),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textLight),
      contentTextStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.text2Light),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? Colors.white : AppColors.text3Light),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? AppColors.accentOnLight : AppColors.borderLight),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surfaceLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
  );

  // ── Input themes ──────────────────────────────────────────────────────────
  static InputDecorationTheme _inputDark() => InputDecorationTheme(
    filled: true, fillColor: AppColors.bg2Dark,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border:        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.borderDark)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.borderDark)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
    hintStyle:  GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.text3Dark),
    labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.text2Dark, fontWeight: FontWeight.w600),
  );

  static InputDecorationTheme _inputLight() => InputDecorationTheme(
    filled: true, fillColor: AppColors.bg2Light,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border:        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.borderLight)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.borderLight)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accentOnLight, width: 1.5)),
    hintStyle:  GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.text3Light),
    labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.text2Light, fontWeight: FontWeight.w600),
  );

  static ElevatedButtonThemeData _elevatedBtn() => ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      textStyle: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700),
      elevation: 0,
    ),
  );
}
