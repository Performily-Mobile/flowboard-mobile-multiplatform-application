import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/appearance/app_palette.dart';

/// Backgrounds the user can pick in "Apariencia".
///
/// [classic] is the flat color the app always had and stays the default. The others add very soft
/// light: low saturation and large, blurred fields, so the cards and text on top keep their
/// contrast and the screen never looks stained.
enum AppBackground {
  classic('Clásico', 'Liso y neutro, el de siempre'),
  mist('Neblina', 'Degradado suave y luminoso'),
  aurora('Aurora', 'Luces pastel azul, menta y lila'),
  ocean('Océano', 'Azules frescos en las esquinas');

  const AppBackground(this.label, this.description);

  /// Name shown in the picker.
  final String label;

  /// Short description shown under the name.
  final String description;

  /// Background saved in storage, or [classic] when nothing valid was saved.
  static AppBackground fromKey(String? key) {
    for (final AppBackground background in AppBackground.values) {
      if (background.name == key) return background;
    }
    return AppBackground.classic;
  }
}

/// Soft radial light of a background.
@immutable
class BackgroundField {
  /// Creates the field.
  const BackgroundField({required this.center, required this.radius, required this.color, this.phase = 0});

  /// Center of the light; (-1, -1) is the top left corner of the screen.
  final Alignment center;

  /// Radius as a share of the longest side of the screen.
  final double radius;

  /// Color at the center; it fades to transparent at the edge.
  final Color color;

  /// Offset of its drift when the background is alive, from 0 to 1.
  final double phase;
}

/// Colors of a background for one brightness.
@immutable
class BackgroundPalette {
  /// Creates the palette.
  const BackgroundPalette({
    required this.top,
    required this.bottom,
    this.fields = const <BackgroundField>[],
    this.livingFields = const <BackgroundField>[],
  });

  /// Base color at the top of the screen.
  final Color top;

  /// Base color at the bottom of the screen.
  final Color bottom;

  /// Lights always painted.
  final List<BackgroundField> fields;

  /// Extra lights painted only while the background is alive (motion effects on). The classic
  /// background uses them, so it stays exactly flat when still.
  final List<BackgroundField> livingFields;

  /// True when the palette is one plain color.
  bool get isFlat => top == bottom && fields.isEmpty;

  /// Palette of [background] for [brightness], tinted with the color [palette].
  ///
  /// With the default palette the colors are exactly the original ones. Any other palette turns
  /// the hue of every color by the distance between its seed and the Flowboard seed, so the
  /// background follows the accents while keeping its lightness and softness; "Sobria" also takes
  /// most of the color out. The result is cached, so the same choice always gives the same object.
  static BackgroundPalette of(
    AppBackground background,
    Brightness brightness, {
    AppPalette palette = AppPalette.flowboard,
  }) {
    final BackgroundPalette base = _base(background, brightness);
    if (palette == AppPalette.flowboard) return base;
    return _tintedCache.putIfAbsent((background, brightness, palette), () => base._tinted(palette));
  }

  static final Map<(AppBackground, Brightness, AppPalette), BackgroundPalette> _tintedCache =
      <(AppBackground, Brightness, AppPalette), BackgroundPalette>{};

  BackgroundPalette _tinted(AppPalette palette) {
    final double shift =
        HSLColor.fromColor(palette.seed).hue - HSLColor.fromColor(AppPalette.flowboard.seed).hue;
    final double saturation = palette.variant == DynamicSchemeVariant.neutral ? 0.35 : 1;

    Color tint(Color color) {
      final HSLColor hsl = HSLColor.fromColor(color);
      return hsl
          .withHue((hsl.hue + shift) % 360)
          .withSaturation((hsl.saturation * saturation).clamp(0.0, 1.0))
          .toColor()
          .withValues(alpha: color.a);
    }

    BackgroundField field(BackgroundField f) =>
        BackgroundField(center: f.center, radius: f.radius, color: tint(f.color), phase: f.phase);

    return BackgroundPalette(
      top: tint(top),
      bottom: top == bottom ? tint(top) : tint(bottom),
      fields: fields.map(field).toList(growable: false),
      livingFields: livingFields.map(field).toList(growable: false),
    );
  }

  static BackgroundPalette _base(AppBackground background, Brightness brightness) {
    final bool dark = brightness == Brightness.dark;
    switch (background) {
      case AppBackground.classic:
        return dark ? _classicDark : _classicLight;
      case AppBackground.mist:
        return dark ? _mistDark : _mistLight;
      case AppBackground.aurora:
        return dark ? _auroraDark : _auroraLight;
      case AppBackground.ocean:
        return dark ? _oceanDark : _oceanLight;
    }
  }

  static const BackgroundPalette _classicLight = BackgroundPalette(
    top: Color(0xFFF2F3FA),
    bottom: Color(0xFFF2F3FA),
    livingFields: <BackgroundField>[
      BackgroundField(center: Alignment(-0.8, -0.9), radius: 0.75, color: Color(0x1F39608F)),
      BackgroundField(center: Alignment(0.9, 0.2), radius: 0.7, color: Color(0x1A7FA7D9), phase: 0.33),
      BackgroundField(center: Alignment(-0.4, 1.0), radius: 0.65, color: Color(0x14A9C7F0), phase: 0.66),
    ],
  );

  static const BackgroundPalette _classicDark = BackgroundPalette(
    top: Color(0xFF111418),
    bottom: Color(0xFF111418),
    livingFields: <BackgroundField>[
      BackgroundField(center: Alignment(-0.8, -0.9), radius: 0.75, color: Color(0x2E39608F)),
      BackgroundField(center: Alignment(0.9, 0.2), radius: 0.7, color: Color(0x241C4875), phase: 0.33),
      BackgroundField(center: Alignment(-0.4, 1.0), radius: 0.6, color: Color(0x1A2B5F8F), phase: 0.66),
    ],
  );

  static const BackgroundPalette _mistLight = BackgroundPalette(
    top: Color(0xFFF7F8FC),
    bottom: Color(0xFFE7ECF5),
    fields: <BackgroundField>[
      BackgroundField(center: Alignment(0, -1.2), radius: 0.9, color: Color(0x66FFFFFF)),
    ],
    livingFields: <BackgroundField>[
      BackgroundField(center: Alignment(0.8, 0.6), radius: 0.7, color: Color(0x147FA7D9), phase: 0.5),
    ],
  );

  static const BackgroundPalette _mistDark = BackgroundPalette(
    top: Color(0xFF161B22),
    bottom: Color(0xFF0C0F13),
    fields: <BackgroundField>[
      BackgroundField(center: Alignment(0, -1.2), radius: 0.9, color: Color(0x1A6F8FB8)),
    ],
    livingFields: <BackgroundField>[
      BackgroundField(center: Alignment(0.8, 0.6), radius: 0.7, color: Color(0x142B5F8F), phase: 0.5),
    ],
  );

  static const BackgroundPalette _auroraLight = BackgroundPalette(
    top: Color(0xFFF4F5FB),
    bottom: Color(0xFFF1F3FA),
    fields: <BackgroundField>[
      BackgroundField(center: Alignment(-0.9, -0.85), radius: 0.8, color: Color(0x4D9DBBFF)),
      BackgroundField(center: Alignment(1.0, -0.1), radius: 0.7, color: Color(0x40A6E6DA), phase: 0.4),
      BackgroundField(center: Alignment(-0.3, 1.05), radius: 0.75, color: Color(0x38CBBEFF), phase: 0.7),
    ],
  );

  static const BackgroundPalette _auroraDark = BackgroundPalette(
    top: Color(0xFF0F1217),
    bottom: Color(0xFF0D1014),
    fields: <BackgroundField>[
      BackgroundField(center: Alignment(-0.9, -0.85), radius: 0.8, color: Color(0x593A5FA8)),
      BackgroundField(center: Alignment(1.0, -0.1), radius: 0.7, color: Color(0x47206E68), phase: 0.4),
      BackgroundField(center: Alignment(-0.3, 1.05), radius: 0.75, color: Color(0x47493F94), phase: 0.7),
    ],
  );

  static const BackgroundPalette _oceanLight = BackgroundPalette(
    top: Color(0xFFF0F4FA),
    bottom: Color(0xFFE9F0F8),
    fields: <BackgroundField>[
      BackgroundField(center: Alignment(0.95, -0.9), radius: 0.85, color: Color(0x3D6C9BE0)),
      BackgroundField(center: Alignment(-0.95, 0.9), radius: 0.8, color: Color(0x3376C7DA), phase: 0.5),
    ],
  );

  static const BackgroundPalette _oceanDark = BackgroundPalette(
    top: Color(0xFF0E1319),
    bottom: Color(0xFF0B1015),
    fields: <BackgroundField>[
      BackgroundField(center: Alignment(0.95, -0.9), radius: 0.85, color: Color(0x5C1D4F8C)),
      BackgroundField(center: Alignment(-0.95, 0.9), radius: 0.8, color: Color(0x4D145A66), phase: 0.5),
    ],
  );
}
