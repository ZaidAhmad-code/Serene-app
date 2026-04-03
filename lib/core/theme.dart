import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Light palette ────────────────────────────────────────────────────────────
class AppColors {
  static const primary       = Color(0xFF2d5a3d);
  static const primaryLight  = Color(0xFF4a7c59);
  static const accent        = Color(0xFF059669);
  static const bg            = Color(0xFFFAFAFA);
  static const surface       = Color(0xFFFFFFFF);
  static const border        = Color(0xFFE5E7EB);
  static const textPrimary   = Color(0xFF1c1917);
  static const textSecondary = Color(0xFF57534e);
  static const textMuted     = Color(0xFF9ca3af);
  static const danger        = Color(0xFFef4444);
  static const success       = Color(0xFF22c55e);
  static const warning       = Color(0xFFf59e0b);
  static const info          = Color(0xFF3b82f6);
}

// ─── Dark palette ─────────────────────────────────────────────────────────────
class AppColorsDark {
  static const primary       = Color(0xFF4a7c59);
  static const primaryLight  = Color(0xFF5d9470);
  static const accent        = Color(0xFF34d399);
  static const bg            = Color(0xFF0f1512);
  static const surface       = Color(0xFF1a2420);
  static const border        = Color(0xFF2a3830);
  static const textPrimary   = Color(0xFFf5f5f4);
  static const textSecondary = Color(0xFFa8b5a0);
  static const textMuted     = Color(0xFF6b7c6a);
  static const danger        = Color(0xFFf87171);
  static const success       = Color(0xFF4ade80);
  static const warning       = Color(0xFFfbbf24);
  static const info          = Color(0xFF60a5fa);
}

class AppTheme {
  // ── Light ──────────────────────────────────────────────────────────────────
  static ThemeData get light => _build(
    brightness: Brightness.light,
    seed: AppColors.primary,
    scaffoldBg: AppColors.bg,
    appBarBg: AppColors.surface,
    appBarTitleColor: AppColors.textPrimary,
    appBarIconColor: AppColors.textPrimary,
    inputFill: AppColors.surface,
    inputBorder: AppColors.border,
    inputFocus: AppColors.accent,
    inputHint: AppColors.textMuted,
    btnBg: AppColors.primary,
    cardColor: AppColors.surface,
    cardBorder: AppColors.border,
    labelColor: AppColors.accent,
  );

  // ── Dark ───────────────────────────────────────────────────────────────────
  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    seed: AppColorsDark.primary,
    scaffoldBg: AppColorsDark.bg,
    appBarBg: AppColorsDark.surface,
    appBarTitleColor: AppColorsDark.textPrimary,
    appBarIconColor: AppColorsDark.textPrimary,
    inputFill: AppColorsDark.surface,
    inputBorder: AppColorsDark.border,
    inputFocus: AppColorsDark.accent,
    inputHint: AppColorsDark.textMuted,
    btnBg: AppColorsDark.primary,
    cardColor: AppColorsDark.surface,
    cardBorder: AppColorsDark.border,
    labelColor: AppColorsDark.accent,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color seed,
    required Color scaffoldBg,
    required Color appBarBg,
    required Color appBarTitleColor,
    required Color appBarIconColor,
    required Color inputFill,
    required Color inputBorder,
    required Color inputFocus,
    required Color inputHint,
    required Color btnBg,
    required Color cardColor,
    required Color cardBorder,
    required Color labelColor,
  }) {
    final base = brightness == Brightness.dark
        ? GoogleFonts.interTextTheme(ThemeData.dark().textTheme)
        : GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: base,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.dmSerifDisplay(
          fontSize: 20,
          fontWeight: FontWeight.w400,
          color: appBarTitleColor,
        ),
        iconTheme: IconThemeData(color: appBarIconColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: inputFocus, width: 2),
        ),
        hintStyle: TextStyle(color: inputHint, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: btnBg,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cardBorder),
        ),
      ),
    );
  }
}
