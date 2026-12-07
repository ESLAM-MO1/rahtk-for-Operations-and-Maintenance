import 'package:flutter/services.dart';
import 'package:forui/forui.dart';

import 'tokens.dart';

abstract final class AppForuiTheme {
  static FThemeData light() => FThemeData(
    colors: FColors.neutralLight.copyWith(
      brightness: Brightness.light,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      background: AppColors.surface,
      foreground: AppColors.textPrimary,
      primary: AppColors.primary,
      primaryForeground: AppColors.onPrimary,
      secondary: AppColors.cream,
      secondaryForeground: AppColors.textPrimary,
      muted: AppColors.surfaceSunken,
      mutedForeground: AppColors.textSecondary,
      destructive: AppColors.error,
      destructiveForeground: AppColors.onPrimary,
      error: AppColors.error,
      errorForeground: AppColors.onPrimary,
      card: AppColors.surfaceRaised,
      border: AppColors.border,
    ),
    typography: FThemes.neutral.light.touch.typography,
    style: FThemes.neutral.light.touch.style,
    touch: true,
  );

  static FThemeData dark() => FThemeData(
    colors: FColors.neutralDark.copyWith(
      brightness: Brightness.dark,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      background: AppColorsDark.surface,
      foreground: AppColorsDark.textPrimary,
      primary: AppColorsDark.primary,
      primaryForeground: AppColorsDark.onPrimary,
      secondary: AppColorsDark.cream,
      secondaryForeground: AppColorsDark.textPrimary,
      muted: AppColorsDark.surfaceSunken,
      mutedForeground: AppColorsDark.textSecondary,
      destructive: AppColorsDark.error,
      destructiveForeground: AppColorsDark.onPrimary,
      error: AppColorsDark.error,
      errorForeground: AppColorsDark.onPrimary,
      card: AppColorsDark.surfaceRaised,
      border: AppColorsDark.border,
    ),
    typography: FThemes.neutral.dark.touch.typography,
    style: FThemes.neutral.dark.touch.style,
    touch: true,
  );
}
