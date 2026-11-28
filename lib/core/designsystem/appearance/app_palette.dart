import 'package:flutter/material.dart';

/// Color palettes the user can pick in "Apariencia".
///
/// They change only the accent colors (buttons, selected tabs, icons, links). Surfaces, text and
/// the colors with a meaning (error, approved, pending) stay the same, so every palette keeps the
/// contrast and the states of the app readable. [flowboard] is the palette the app always had.
enum AppPalette {
  flowboard('Flowboard', Color(0xFF39608F), DynamicSchemeVariant.tonalSpot),
  sober('Sobria', Color(0xFF39608F), DynamicSchemeVariant.neutral),
  indigo('Índigo', Color(0xFF4F5BD5), DynamicSchemeVariant.tonalSpot),
  teal('Turquesa', Color(0xFF1F7A78), DynamicSchemeVariant.tonalSpot),
  plum('Ciruela', Color(0xFF7B4B94), DynamicSchemeVariant.tonalSpot);

  const AppPalette(this.label, this.seed, this.variant);

  /// Name shown in the picker.
  final String label;

  /// Color the palette is generated from.
  final Color seed;

  /// How colorful the generated palette is; [DynamicSchemeVariant.neutral] gives soft greys.
  final DynamicSchemeVariant variant;

  /// Palette saved in storage, or [flowboard] when nothing valid was saved.
  static AppPalette fromKey(String? key) {
    for (final AppPalette palette in AppPalette.values) {
      if (palette.name == key) return palette;
    }
    return AppPalette.flowboard;
  }
}
