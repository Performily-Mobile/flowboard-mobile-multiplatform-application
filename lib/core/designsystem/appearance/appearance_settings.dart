import 'package:flutter/foundation.dart';
import 'package:flowboard/core/designsystem/appearance/app_background.dart';
import 'package:flowboard/core/designsystem/appearance/app_palette.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_store.dart';

/// Appearance chosen by the user: background, color palette, glass cards and motion effects.
///
/// Everything starts as the app always looked: [AppBackground.classic], [AppPalette.flowboard],
/// solid cards and the motion effects off. A change is applied at once and then saved; if saving fails the choice
/// still holds until the app closes.
class AppearanceSettings extends ChangeNotifier {
  /// Creates the settings.
  AppearanceSettings({required this.store});

  final AppearancePreferencesStore store;

  bool _motionEffects = false;
  AppBackground _background = AppBackground.classic;
  AppPalette _palette = AppPalette.flowboard;
  bool _glassCards = false;

  /// True when page transitions, glow and the living background are on.
  bool get motionEffects => _motionEffects;

  /// Background painted behind every screen.
  AppBackground get background => _background;

  /// Accent colors of the app.
  AppPalette get palette => _palette;

  /// True when the cards are translucent glass instead of solid white blocks.
  bool get glassCards => _glassCards;

  /// Reads the saved choices; keeps the defaults when nothing can be read.
  Future<void> load() async {
    try {
      _motionEffects = await store.readMotionEffects() ?? false;
      _background = AppBackground.fromKey(await store.readBackground());
      _palette = AppPalette.fromKey(await store.readPalette());
      _glassCards = await store.readGlassCards() ?? false;
    } catch (_) {
      _motionEffects = false;
      _background = AppBackground.classic;
      _palette = AppPalette.flowboard;
      _glassCards = false;
    }
  }

  /// Turns the motion effects on or off.
  Future<void> setMotionEffects(bool enabled) async {
    if (enabled == _motionEffects) return;
    _motionEffects = enabled;
    notifyListeners();
    try {
      await store.saveMotionEffects(enabled);
    } catch (_) {
      // The choice stays for this session.
    }
  }

  /// Changes the color palette.
  Future<void> setPalette(AppPalette palette) async {
    if (palette == _palette) return;
    _palette = palette;
    notifyListeners();
    try {
      await store.savePalette(palette.name);
    } catch (_) {
      // The choice stays for this session.
    }
  }

  /// Turns the glass cards on or off.
  Future<void> setGlassCards(bool enabled) async {
    if (enabled == _glassCards) return;
    _glassCards = enabled;
    notifyListeners();
    try {
      await store.saveGlassCards(enabled);
    } catch (_) {
      // The choice stays for this session.
    }
  }

  /// Changes the background.
  Future<void> setBackground(AppBackground background) async {
    if (background == _background) return;
    _background = background;
    notifyListeners();
    try {
      await store.saveBackground(background.name);
    } catch (_) {
      // The choice stays for this session.
    }
  }
}
