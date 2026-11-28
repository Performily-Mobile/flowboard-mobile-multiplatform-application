import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/appearance/app_background.dart';
import 'package:flowboard/core/designsystem/appearance/app_palette.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_scope.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_settings.dart';
import 'package:flowboard/core/designsystem/appearance/living_background_clock.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_background.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_glass.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';

/// "Apariencia": background, color palette, cards and motion effects. Both roles reach it from
/// "Más".
///
/// Backgrounds and cards show a small live preview of a screen, so the choice is made by looking,
/// not by reading names. Changes apply at once and are kept on this phone; every option starts as
/// the app always looked.
class AppearancePage extends StatelessWidget {
  /// Creates the page.
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppearanceSettings settings = AppearanceScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool systemReducesMotion = MediaQuery.disableAnimationsOf(context);
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    const List<AppBackground> backgrounds = AppBackground.values;

    return Scaffold(
      body: Column(
        children: <Widget>[
          FlowboardTopBar(title: 'Apariencia', onBack: () => Navigator.of(context).maybePop()),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                AppSpacing.xl + 96 + bottomInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sectionGap,
                children: <Widget>[
                  _Section(
                    title: 'Fondo',
                    hint: 'Se aplica a todas las pantallas. El clásico es el de siempre.',
                    child: Column(
                      spacing: AppSpacing.m,
                      children: <Widget>[
                        for (int row = 0; row < backgrounds.length; row += 2)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.m,
                            children: <Widget>[
                              for (final AppBackground background in backgrounds.skip(row).take(2))
                                Expanded(
                                  child: _BackgroundOption(
                                    background: background,
                                    selected: background == settings.background,
                                    onTap: () => settings.setBackground(background),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  _Section(
                    title: 'Paleta de colores',
                    hint: 'Cambia botones, pestañas e íconos. Los estados (aprobado, pendiente, error) no cambian.',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (final AppPalette palette in AppPalette.values)
                          Expanded(
                            child: _PaletteOption(
                              palette: palette,
                              selected: palette == settings.palette,
                              onTap: () => settings.setPalette(palette),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _Section(
                    title: 'Tarjetas',
                    hint: 'El vidrio luce mejor con los fondos Aurora u Océano.',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.m,
                      children: <Widget>[
                        for (final bool glass in const <bool>[false, true])
                          Expanded(
                            child: _CardStyleOption(
                              glass: glass,
                              background: settings.background,
                              selected: glass == settings.glassCards,
                              onTap: () => settings.setGlassCards(glass),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _Section(
                    title: 'Movimiento',
                    hint: 'Apagados por defecto. Usan un poco más de batería.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.s,
                      children: <Widget>[
                        GlassCard(
                          onTap: () => settings.setMotionEffects(!settings.motionEffects),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.m, AppSpacing.m, AppSpacing.m),
                            child: Row(
                              spacing: AppSpacing.l,
                              children: <Widget>[
                                const GlassIconBadge(icon: FlowboardIcons.motion),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    spacing: 2,
                                    children: <Widget>[
                                      Text('Efectos de movimiento', style: theme.textTheme.bodyLarge),
                                      Text(
                                        'Transiciones animadas, brillo y fondo en movimiento',
                                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(value: settings.motionEffects, onChanged: settings.setMotionEffects),
                              ],
                            ),
                          ),
                        ),
                        if (systemReducesMotion && settings.motionEffects)
                          const _Note(
                            text: 'Tu teléfono tiene activado "Quitar animaciones", así que los efectos '
                                'no se mostrarán hasta que lo desactives.',
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Title, short hint and content of a block of the page.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.hint, required this.child});

  final String title;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant),
                ),
              ),
              Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

/// Card of one background: live preview, name, description and a check when chosen.
class _BackgroundOption extends StatelessWidget {
  const _BackgroundOption({required this.background, required this.selected, required this.onTap});

  final AppBackground background;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final BackgroundPalette palette = backgroundPaletteOf(context, background: background);
    final Animation<double>? clock = LivingBackgroundClock.of(context);

    return Semantics(
      button: true,
      selected: selected,
      label: 'Fondo ${background.label}. ${background.description}',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? scheme.primary : Colors.transparent, width: 2),
        ),
        child: GlassCard(
          onTap: onTap,
          padding: const EdgeInsets.all(AppSpacing.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 112,
                  child: CustomPaint(
                    painter: BackgroundPainter(palette: palette, clock: clock),
                    child: const _MiniScreen(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xs, 0, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: <Widget>[
                          Text(
                            background.label,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            background.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Icon(Icons.check_circle, size: 20, color: scheme.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small sketch of a screen (two cards and the glass bar) drawn over the preview background.
///
/// With [glass] the cards are drawn as frosted glass, as they look with "Tarjetas de vidrio".
class _MiniScreen extends StatelessWidget {
  const _MiniScreen({this.glass});

  /// Style of the cards; null follows the current choice.
  final bool? glass;

  @override
  Widget build(BuildContext context) {
    final GlassTokens tokens = GlassTokens.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool frosted = glass ?? AppearanceScope.of(context).glassCards;
    final BorderRadius cardRadius = BorderRadius.circular(6);
    final BoxDecoration card = frosted
        ? BoxDecoration(
            borderRadius: cardRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const <Color>[Color(0xB3222934), Color(0x8C1B2028)]
                  : const <Color>[Color(0xC7FFFFFF), Color(0x8FFFFFFF)],
            ),
            border: Border.all(color: isDark ? const Color(0x24FFFFFF) : const Color(0xD9FFFFFF)),
          )
        : BoxDecoration(color: tokens.surface, borderRadius: cardRadius, border: Border.all(color: tokens.border));
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(height: 26, decoration: card),
          const SizedBox(height: 6),
          Container(height: 18, decoration: card),
          const Spacer(),
          Container(
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: tokens.glass,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: tokens.glassBorder),
            ),
          ),
        ],
      ),
    );
  }
}

/// Round swatch of one palette with its name; the chosen one has a ring and a check.
class _PaletteOption extends StatelessWidget {
  const _PaletteOption({required this.palette, required this.selected, required this.onTap});

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme preview = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: theme.brightness,
      dynamicSchemeVariant: palette.variant,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: 'Paleta ${palette.label}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            spacing: 6,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? preview.primary : Colors.transparent, width: 2),
                ),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[preview.primary, preview.primary, preview.primaryContainer, preview.primaryContainer],
                      stops: const <double>[0, 0.5, 0.5, 1],
                    ),
                  ),
                  child: AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(FlowboardIcons.check, size: 18, color: preview.onPrimary),
                  ),
                ),
              ),
              Text(
                palette.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Preview card of the solid or the glass cards, drawn over the chosen background.
class _CardStyleOption extends StatelessWidget {
  const _CardStyleOption({
    required this.glass,
    required this.background,
    required this.selected,
    required this.onTap,
  });

  final bool glass;
  final AppBackground background;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final BackgroundPalette palette = backgroundPaletteOf(context, background: background);
    final Animation<double>? clock = LivingBackgroundClock.of(context);
    final String label = glass ? 'Vidrio' : 'Sólidas';
    final String description = glass ? 'Translúcidas, con borde de luz' : 'Bloques blancos, las de siempre';

    return Semantics(
      button: true,
      selected: selected,
      label: 'Tarjetas $label. $description',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? scheme.primary : Colors.transparent, width: 2),
        ),
        child: GlassCard(
          onTap: onTap,
          padding: const EdgeInsets.all(AppSpacing.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 112,
                  child: CustomPaint(
                    painter: BackgroundPainter(palette: palette, clock: clock),
                    child: _MiniScreen(glass: glass),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xs, 0, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: <Widget>[
                          Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Icon(Icons.check_circle, size: 20, color: scheme.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Information note with an icon.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s,
        children: <Widget>[
          Icon(FlowboardIcons.info, size: 18, color: scheme.onSurfaceVariant),
          Expanded(
            child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}
