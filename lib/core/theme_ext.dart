import 'package:flutter/material.dart';
import 'theme.dart';

/// Convenience extension — use `context.colors` anywhere to get the
/// right palette for the current brightness.
extension ThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get cPrimary       => isDark ? AppColorsDark.primary       : AppColors.primary;
  Color get cPrimaryLight  => isDark ? AppColorsDark.primaryLight  : AppColors.primaryLight;
  Color get cAccent        => isDark ? AppColorsDark.accent        : AppColors.accent;
  Color get cBg            => isDark ? AppColorsDark.bg            : AppColors.bg;
  Color get cSurface       => isDark ? AppColorsDark.surface       : AppColors.surface;
  Color get cBorder        => isDark ? AppColorsDark.border        : AppColors.border;
  Color get cTextPrimary   => isDark ? AppColorsDark.textPrimary   : AppColors.textPrimary;
  Color get cTextSecondary => isDark ? AppColorsDark.textSecondary : AppColors.textSecondary;
  Color get cTextMuted     => isDark ? AppColorsDark.textMuted     : AppColors.textMuted;
  Color get cDanger        => isDark ? AppColorsDark.danger        : AppColors.danger;
  Color get cSuccess       => isDark ? AppColorsDark.success       : AppColors.success;
  Color get cWarning       => isDark ? AppColorsDark.warning       : AppColors.warning;
  Color get cInfo          => isDark ? AppColorsDark.info          : AppColors.info;
}
