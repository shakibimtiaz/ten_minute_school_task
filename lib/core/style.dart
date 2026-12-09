import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// App-wide styling: spacing, radii, semantic colours and the light/dark
/// [ThemeData]. Widgets read everything through `context.style`,
/// `context.colors` and `context.textStyles`, never from raw constants.
@immutable
class AppStyle extends ThemeExtension<AppStyle> {
  const AppStyle({
    required this.tint,
    required this.mutedText,
    required this.border,
    required this.skeleton,
    required this.errorTint,
    required this.snackBarBackground,
    required this.snackBarAction,
  });

  // Spacing scale.
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  // Radii.
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusPill = 999;

  // Sizes.
  static const double iconTile = 40;
  static const double stateIllustration = 120;
  static const double maxContentWidth = 640;

  /// Read notices fade back to this opacity.
  static const double readOpacity = 0.55;

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration skeletonPulse = Duration(milliseconds: 900);

  final Color tint;
  final Color mutedText;
  final Color border;
  final Color skeleton;
  final Color errorTint;
  final Color snackBarBackground;
  final Color snackBarAction;

  static const light = AppStyle(
    tint: AppColors.secondaryColor,
    mutedText: AppColors.greyText,
    border: AppColors.borderLight,
    skeleton: AppColors.skeletonLight,
    errorTint: AppColors.errorTintLight,
    snackBarBackground: AppColors.blackColor,
    snackBarAction: AppColors.warningColor,
  );

  static const dark = AppStyle(
    tint: AppColors.tintDark,
    mutedText: AppColors.greyTextDark,
    border: AppColors.borderDark,
    skeleton: AppColors.skeletonDark,
    errorTint: AppColors.errorTintDark,
    snackBarBackground: AppColors.textDark,
    snackBarAction: AppColors.primaryColor,
  );

  @override
  AppStyle copyWith({
    Color? tint,
    Color? mutedText,
    Color? border,
    Color? skeleton,
    Color? errorTint,
    Color? snackBarBackground,
    Color? snackBarAction,
  }) {
    return AppStyle(
      tint: tint ?? this.tint,
      mutedText: mutedText ?? this.mutedText,
      border: border ?? this.border,
      skeleton: skeleton ?? this.skeleton,
      errorTint: errorTint ?? this.errorTint,
      snackBarBackground: snackBarBackground ?? this.snackBarBackground,
      snackBarAction: snackBarAction ?? this.snackBarAction,
    );
  }

  @override
  AppStyle lerp(ThemeExtension<AppStyle>? other, double t) {
    if (other is! AppStyle) return this;
    return AppStyle(
      tint: Color.lerp(tint, other.tint, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      border: Color.lerp(border, other.border, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      snackBarBackground: Color.lerp(
        snackBarBackground,
        other.snackBarBackground,
        t,
      )!,
      snackBarAction: Color.lerp(snackBarAction, other.snackBarAction, t)!,
    );
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryColor,
      onPrimary: AppColors.whiteColor,
      secondary: AppColors.primaryColor,
      onSecondary: AppColors.whiteColor,
      secondaryContainer: AppColors.secondaryColor,
      onSecondaryContainer: AppColors.blackColor,
      error: AppColors.redColor,
      onError: AppColors.whiteColor,
      surface: AppColors.whiteColor,
      onSurface: AppColors.blackColor,
      onSurfaceVariant: AppColors.greyText,
      surfaceContainerLowest: AppColors.backgroundLight,
      outline: AppColors.greyText,
      outlineVariant: AppColors.borderLight,
    ),
    style: AppStyle.light,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryDark,
      onPrimary: AppColors.blackColor,
      secondary: AppColors.primaryDark,
      onSecondary: AppColors.blackColor,
      secondaryContainer: AppColors.tintDark,
      onSecondaryContainer: AppColors.textDark,
      error: AppColors.redColor,
      onError: AppColors.whiteColor,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textDark,
      onSurfaceVariant: AppColors.greyTextDark,
      surfaceContainerLowest: AppColors.backgroundDark,
      outline: AppColors.greyTextDark,
      outlineVariant: AppColors.borderDark,
    ),
    style: AppStyle.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required AppStyle style,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );
    // Hind Siliguri covers both Latin and Bangla glyphs.
    final textTheme = GoogleFonts.hindSiliguriTextTheme(
      base.textTheme,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      textTheme: textTheme,
      extensions: [style],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainerLowest,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusMd),
          side: BorderSide(color: style.border),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onPrimary,
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: AppStyle.xs),
        side: BorderSide(color: scheme.outline),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppStyle.xs),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppStyle.xl,
            vertical: AppStyle.sm,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: style.snackBarBackground,
        actionTextColor: style.snackBarAction,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.surfaceContainerLowest,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyle.radiusSm),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}

extension StyleContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppStyle get style => Theme.of(this).extension<AppStyle>()!;
}
