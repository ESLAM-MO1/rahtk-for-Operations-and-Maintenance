import 'package:flutter/material.dart';

abstract final class RahtkColors {
  static const Color primary = Color(0xFF003B22);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF1A5336);
  static const Color onPrimaryContainer = Color(0xFFFFFFFF);
  static const Color primaryDeep = Color(0xFF002A17);
  static const Color brandBlue = Color(0xFF42636B);
  static const Color gold = Color(0xFFC5E9F2);
  static const Color cream = Color(0xFFF8FAF5);
  static const Color accent = Color(0xFFC5E9F2);
  static const Color onAccent = Color(0xFF11353C);
  static const Color surface = Color(0xFFF8FAF5);
  static const Color surfaceRaised = Color(0xFFFFFFFF);
  static const Color surfaceSunken = Color(0xFFF2F4EF);
  static const Color border = Color(0xFFDCE5DC);
  static const Color borderStrong = Color(0xFFC0C9C0);
  static const Color textPrimary = Color(0xFF191C1A);
  static const Color textSecondary = Color(0xFF404942);
  static const Color textDisabled = Color(0xFF8A938B);
  static const Color success = Color(0xFF32694A);
  static const Color successContainer = Color(0xFFD7EFE0);
  static const Color warning = Color(0xFF7A5A00);
  static const Color warningContainer = Color(0xFFFBEED2);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color info = Color(0xFF42636B);
  static const Color infoContainer = Color(0xFFC5E9F2);
  static const Color overlay = Color(0xFF191C1A);
}

abstract final class RahtkColorsDark {
  static const Color primary = Color(0xFF99D4AE);
  static const Color onPrimary = Color(0xFF003920);
  static const Color primaryContainer = Color(0xFF1A5336);
  static const Color onPrimaryContainer = Color(0xFFFFFFFF);
  static const Color primaryDeep = Color(0xFF0C0F0D);
  static const Color brandBlue = Color(0xFFA9CCD5);
  static const Color gold = Color(0xFFA9CCD5);
  static const Color cream = Color(0xFF191C1A);
  static const Color accent = Color(0xFFA9CCD5);
  static const Color onAccent = Color(0xFF11353C);
  static const Color surface = Color(0xFF111412);
  static const Color surfaceRaised = Color(0xFF1D201E);
  static const Color surfaceSunken = Color(0xFF0C0F0D);
  static const Color border = Color(0xFF404942);
  static const Color borderStrong = Color(0xFF8A938B);
  static const Color textPrimary = Color(0xFFE1E3DE);
  static const Color textSecondary = Color(0xFFC0C9C0);
  static const Color textDisabled = Color(0xFF8A938B);
  static const Color success = Color(0xFF68C48A);
  static const Color successContainer = Color(0xFF133A22);
  static const Color warning = Color(0xFFE0B45E);
  static const Color warningContainer = Color(0xFF3A2A08);
  static const Color error = Color(0xFFFFB4AB);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color info = Color(0xFFA9CCD5);
  static const Color infoContainer = Color(0xFF2A4C53);
  static const Color overlay = Color(0xFF000000);
}

final class RahtkPalette extends ThemeExtension<RahtkPalette> {
  const RahtkPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.primaryDeep,
    required this.brandBlue,
    required this.gold,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.error,
    required this.errorContainer,
    required this.info,
    required this.overlay,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color primaryDeep;
  final Color brandBlue;
  final Color gold;
  final Color accent;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color error;
  final Color errorContainer;
  final Color info;
  final Color overlay;

  static const RahtkPalette light = RahtkPalette(
    primary: RahtkColors.primary,
    onPrimary: RahtkColors.onPrimary,
    primaryContainer: RahtkColors.primaryContainer,
    onPrimaryContainer: RahtkColors.onPrimaryContainer,
    primaryDeep: RahtkColors.primaryDeep,
    brandBlue: RahtkColors.brandBlue,
    gold: RahtkColors.gold,
    accent: RahtkColors.accent,
    onAccent: RahtkColors.onAccent,
    background: RahtkColors.surface,
    surface: RahtkColors.surface,
    surfaceRaised: RahtkColors.surfaceRaised,
    surfaceSunken: RahtkColors.surfaceSunken,
    border: RahtkColors.border,
    borderStrong: RahtkColors.borderStrong,
    textPrimary: RahtkColors.textPrimary,
    textSecondary: RahtkColors.textSecondary,
    textDisabled: RahtkColors.textDisabled,
    success: RahtkColors.success,
    successContainer: RahtkColors.successContainer,
    warning: RahtkColors.warning,
    error: RahtkColors.error,
    errorContainer: RahtkColors.errorContainer,
    info: RahtkColors.info,
    overlay: RahtkColors.overlay,
  );

  static const RahtkPalette dark = RahtkPalette(
    primary: RahtkColorsDark.primary,
    onPrimary: RahtkColorsDark.onPrimary,
    primaryContainer: RahtkColorsDark.primaryContainer,
    onPrimaryContainer: RahtkColorsDark.onPrimaryContainer,
    primaryDeep: RahtkColorsDark.primaryDeep,
    brandBlue: RahtkColorsDark.brandBlue,
    gold: RahtkColorsDark.gold,
    accent: RahtkColorsDark.accent,
    onAccent: RahtkColorsDark.onAccent,
    background: RahtkColorsDark.surface,
    surface: RahtkColorsDark.surface,
    surfaceRaised: RahtkColorsDark.surfaceRaised,
    surfaceSunken: RahtkColorsDark.surfaceSunken,
    border: RahtkColorsDark.border,
    borderStrong: RahtkColorsDark.borderStrong,
    textPrimary: RahtkColorsDark.textPrimary,
    textSecondary: RahtkColorsDark.textSecondary,
    textDisabled: RahtkColorsDark.textDisabled,
    success: RahtkColorsDark.success,
    successContainer: RahtkColorsDark.successContainer,
    warning: RahtkColorsDark.warning,
    error: RahtkColorsDark.error,
    errorContainer: RahtkColorsDark.errorContainer,
    info: RahtkColorsDark.info,
    overlay: RahtkColorsDark.overlay,
  );

  @override
  RahtkPalette copyWith({Color? primary}) => RahtkPalette(
    primary: primary ?? this.primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    primaryDeep: primaryDeep,
    brandBlue: brandBlue,
    gold: gold,
    accent: accent,
    onAccent: onAccent,
    background: background,
    surface: surface,
    surfaceRaised: surfaceRaised,
    surfaceSunken: surfaceSunken,
    border: border,
    borderStrong: borderStrong,
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: textDisabled,
    success: success,
    successContainer: successContainer,
    warning: warning,
    error: error,
    errorContainer: errorContainer,
    info: info,
    overlay: overlay,
  );

  @override
  RahtkPalette lerp(ThemeExtension<RahtkPalette>? other, double t) {
    if (other is! RahtkPalette) {
      return this;
    }
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return RahtkPalette(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryContainer: mix(primaryContainer, other.primaryContainer),
      onPrimaryContainer: mix(onPrimaryContainer, other.onPrimaryContainer),
      primaryDeep: mix(primaryDeep, other.primaryDeep),
      brandBlue: mix(brandBlue, other.brandBlue),
      gold: mix(gold, other.gold),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      surfaceSunken: mix(surfaceSunken, other.surfaceSunken),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textDisabled: mix(textDisabled, other.textDisabled),
      success: mix(success, other.success),
      successContainer: mix(successContainer, other.successContainer),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
      errorContainer: mix(errorContainer, other.errorContainer),
      info: mix(info, other.info),
      overlay: mix(overlay, other.overlay),
    );
  }
}

abstract final class AppTypography {
  static const String arabicFamily = 'IBMPlexSansArabic';
  static const String displayFamily = 'Alexandria';
  static const String numericFamily = 'Manrope';

  static const TextStyle display = TextStyle(
    fontFamily: displayFamily,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: displayFamily,
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: displayFamily,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle title = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const TextStyle micro = TextStyle(
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
}

abstract final class AppSpacing {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x10 = 40;
  static const double x12 = 48;
  static const double x16 = 64;
}

abstract final class AppRadius {
  static const double card = 16;
  static const double control = 12;
  static const double container = 16;
  static const double sheet = 20;
  static const double pill = 999;
}

abstract final class AppShadows {
  static const Color color = Color(0x14003B22);

  static const BoxShadow card = BoxShadow(
    color: color,
    blurRadius: 24,
    offset: Offset(0, 8),
  );

  static const BoxShadow top = BoxShadow(
    color: color,
    blurRadius: 18,
    offset: Offset(0, -6),
  );

  static const List<BoxShadow> soft = <BoxShadow>[card];
  static const List<BoxShadow> softTop = <BoxShadow>[top];
}

abstract final class AppSize {
  static const double iconSmall = 16;
  static const double iconMedium = 20;
  static const double iconLarge = 24;
  static const double touchTarget = 44;
  static const double buttonHeight = 48;
  static const double fieldHeight = 52;
  static const double navbarHeight = 64;
  static const double maxContentWidth = 720;
}

abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 150);
  static const Duration screenTransition = Duration(milliseconds: 250);
  static const Duration sheetEnter = Duration(milliseconds: 200);
  static const Curve standard = Curves.easeInOut;
}

abstract final class AppTheme {
  static ThemeData light() => _build(RahtkPalette.light, Brightness.light);

  static ThemeData dark() => _build(RahtkPalette.dark, Brightness.dark);

  static ThemeData _build(RahtkPalette palette, Brightness brightness) {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: brightness,
        ).copyWith(
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          secondary: palette.gold,
          onSecondary: palette.onAccent,
          surface: palette.surface,
          error: palette.error,
          outline: palette.border,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.surfaceSunken,
      fontFamily: AppTypography.arabicFamily,
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        displayLarge: AppTypography.display,
        headlineMedium: AppTypography.headline,
        titleLarge: AppTypography.titleLarge,
        titleMedium: AppTypography.title,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.body,
        labelLarge: AppTypography.label,
        bodySmall: AppTypography.caption,
        labelSmall: AppTypography.micro,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: palette.primary,
          size: AppSize.iconLarge,
        ),
        titleTextStyle: AppTypography.title.copyWith(
          color: palette.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surfaceRaised,
        elevation: 3,
        margin: EdgeInsets.zero,
        shadowColor: AppShadows.color,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: AppTypography.label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.borderStrong),
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: AppTypography.label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primary,
          textStyle: AppTypography.label,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceSunken,
        hintStyle: AppTypography.body.copyWith(color: palette.textDisabled),
        labelStyle: AppTypography.body.copyWith(color: palette.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4,
          vertical: AppSpacing.x3,
        ),
        border: _softFieldBorder(),
        enabledBorder: _softFieldBorder(),
        focusedBorder: _softFieldBorder(),
        disabledBorder: _softFieldBorder(),
        errorBorder: _softFieldBorder(),
        focusedErrorBorder: _softFieldBorder(),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.primaryDeep,
        contentTextStyle: AppTypography.body.copyWith(color: palette.onPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
        showDragHandle: true,
        dragHandleColor: palette.borderStrong,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
        ),
      ),
      visualDensity: VisualDensity.standard,
    ).copyWith(extensions: <ThemeExtension<dynamic>>[palette]);
  }

  static OutlineInputBorder _softFieldBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: BorderSide.none,
    );
  }
}
