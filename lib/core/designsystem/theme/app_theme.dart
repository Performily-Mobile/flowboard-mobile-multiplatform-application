import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/appearance/app_palette.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/designsystem/theme/app_typography.dart';

/// Theme of the app: colors, typography, shapes and the liquid glass material.
///
/// Scaffolds are transparent so the glass background painted behind every route shows through.
///
/// Chips and outlined buttons share the light hairline of the cards, so no control has a darker
/// outline than the blocks around it. With [glass] on (the "Vidrio" card style) they also become
/// frosted like the cards, and filled buttons get a glass sheen: a light rim, a soft top gloss
/// and a shadow tinted with their own color.
class AppTheme {
  const AppTheme._();

  /// Light theme with the accent colors of [palette]; [glass] turns the controls into glass.
  static ThemeData light({AppPalette palette = AppPalette.flowboard, bool glass = false}) =>
      _build(_lightScheme(palette), GlassTokens.light, glass);

  /// Dark theme with the accent colors of [palette]; [glass] turns the controls into glass.
  static ThemeData dark({AppPalette palette = AppPalette.flowboard, bool glass = false}) =>
      _build(_darkScheme(palette), GlassTokens.dark, glass);

  static ColorScheme _lightScheme(AppPalette palette) {
    if (palette != AppPalette.flowboard) {
      // Only the accents change: surfaces, text, outlines and errors stay the same.
      return ColorScheme.fromSeed(seedColor: palette.seed, dynamicSchemeVariant: palette.variant).copyWith(
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        surfaceContainer: AppColors.surfaceContainer,
        surfaceContainerLow: AppColors.surfaceContainerLow,
        surfaceContainerHigh: AppColors.surfaceContainerHigh,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        error: AppColors.error,
        errorContainer: AppColors.errorContainer,
      );
    }
    return ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerLow: AppColors.surfaceContainerLow,
      surfaceContainerHigh: AppColors.surfaceContainerHigh,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      error: AppColors.error,
      errorContainer: AppColors.errorContainer,
    );
  }

  static ColorScheme _darkScheme(AppPalette palette) {
    if (palette != AppPalette.flowboard) {
      return ColorScheme.fromSeed(
        seedColor: palette.seed,
        brightness: Brightness.dark,
        dynamicSchemeVariant: palette.variant,
      ).copyWith(
        surface: AppColors.surfaceDark,
        onSurface: AppColors.onSurfaceDark,
        onSurfaceVariant: AppColors.onSurfaceVariantDark,
        outline: AppColors.outlineDark,
      );
    }
    return ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primaryDark,
      onPrimary: AppColors.onPrimaryDark,
      primaryContainer: AppColors.primaryContainerDark,
      secondaryContainer: AppColors.secondaryContainerDark,
      onSecondaryContainer: AppColors.onSecondaryContainerDark,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.onSurfaceDark,
      onSurfaceVariant: AppColors.onSurfaceVariantDark,
      outline: AppColors.outlineDark,
    );
  }

  /// Gloss painted over filled buttons in the glass style; disabled buttons stay plain.
  static Widget _glassSheen(BuildContext context, Set<WidgetState> states, Widget? child) {
    final Widget content = child ?? const SizedBox.shrink();
    if (states.contains(WidgetState.disabled)) return content;
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: Color(0x4DFFFFFF))),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0x38FFFFFF), Color(0x0DFFFFFF), Color(0x00FFFFFF)],
          stops: <double>[0, 0.5, 1],
        ),
      ),
      child: content,
    );
  }

  static ThemeData _build(ColorScheme scheme, GlassTokens glass, bool glassControls) {
    final bool dark = scheme.brightness == Brightness.dark;
    // Same edge and fill as the cards: the hairline of the solid cards, or the light rim and
    // translucent fill of the glass cards.
    final Color hairline = glassControls ? (dark ? const Color(0x24FFFFFF) : const Color(0xD9FFFFFF)) : glass.border;
    final Color controlFill = glassControls ? (dark ? const Color(0xB3222934) : const Color(0xC7FFFFFF)) : glass.surface;
    final Color controlShadow = dark ? const Color(0x59000000) : const Color(0x261C3A5E);
    final double controlElevation = glassControls ? 2 : 0;

    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: scheme.surface,
    );
    final TextTheme textTheme = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: glass.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppShapes.medium),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glass.surface,
        border: OutlineInputBorder(
          borderRadius: AppShapes.extraSmall,
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppShapes.extraSmall,
          borderSide: BorderSide(color: scheme.outline),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppShapes.extraSmall,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppShapes.extraSmall,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppShapes.extraSmall,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppShapes.extraSmall,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ).copyWith(
          elevation: glassControls
              ? WidgetStateProperty.resolveWith((Set<WidgetState> states) {
                  if (states.contains(WidgetState.disabled)) return 0;
                  return states.contains(WidgetState.pressed) ? 1 : 3;
                })
              : null,
          shadowColor: glassControls ? WidgetStatePropertyAll<Color>(scheme.primary.withValues(alpha: 0.45)) : null,
          backgroundBuilder: glassControls ? _glassSheen : null,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          backgroundColor: controlFill,
          side: BorderSide(color: hairline),
          elevation: controlElevation,
          shadowColor: controlShadow,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: textTheme.labelLarge),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        backgroundColor: controlFill,
        selectedColor: scheme.secondaryContainer,
        // Unselected chips take the edge of the cards; selected ones blend with their fill
        // (or keep the light rim in the glass style).
        side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected) && !glassControls) {
            return BorderSide(color: scheme.secondaryContainer);
          }
          return BorderSide(color: hairline);
        }),
        elevation: controlElevation,
        pressElevation: controlElevation,
        shadowColor: controlShadow,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(glass.overlay),
          surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
          elevation: const WidgetStatePropertyAll<double>(8),
          shadowColor: WidgetStatePropertyAll<Color>(glass.shadow),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              side: BorderSide(color: glass.border),
            ),
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(EdgeInsets.symmetric(vertical: 6)),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: MenuItemButton.styleFrom(
          minimumSize: const Size(160, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: textTheme.bodyLarge,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: glass.overlay,
        shape: const RoundedRectangleBorder(borderRadius: AppShapes.extraLarge),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppShapes.extraLarge),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
        elevation: 2,
        highlightElevation: 4,
        extendedTextStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: AppShapes.large,
          side: glassControls ? BorderSide(color: hairline) : BorderSide.none,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        space: 1,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
