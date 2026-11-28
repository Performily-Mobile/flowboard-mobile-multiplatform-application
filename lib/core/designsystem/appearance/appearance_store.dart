import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Saves the appearance chosen on this phone.
abstract class AppearancePreferencesStore {
  /// Saved motion effects choice; null when never chosen.
  Future<bool?> readMotionEffects();

  /// Saved background name; null when never chosen.
  Future<String?> readBackground();

  /// Saves the motion effects choice.
  Future<void> saveMotionEffects(bool enabled);

  /// Saves the background name.
  Future<void> saveBackground(String background);

  /// Saved glass cards choice; null when never chosen.
  Future<bool?> readGlassCards();

  /// Saves the glass cards choice.
  Future<void> saveGlassCards(bool enabled);

  /// Saved palette name; null when never chosen.
  Future<String?> readPalette();

  /// Saves the palette name.
  Future<void> savePalette(String palette);
}

/// [AppearancePreferencesStore] kept in the secure storage the app already uses.
class SecureAppearancePreferencesStore implements AppearancePreferencesStore {
  /// Creates the store.
  const SecureAppearancePreferencesStore({required this.storage});

  final FlutterSecureStorage storage;

  static const String _motionKey = 'appearance.motion_effects';
  static const String _backgroundKey = 'appearance.background';
  static const String _glassCardsKey = 'appearance.glass_cards';
  static const String _paletteKey = 'appearance.palette';

  @override
  Future<bool?> readMotionEffects() async {
    final String? value = await storage.read(key: _motionKey);
    if (value == null) return null;
    return value == 'true';
  }

  @override
  Future<String?> readBackground() => storage.read(key: _backgroundKey);

  @override
  Future<void> saveMotionEffects(bool enabled) => storage.write(key: _motionKey, value: '$enabled');

  @override
  Future<void> saveBackground(String background) => storage.write(key: _backgroundKey, value: background);

  @override
  Future<bool?> readGlassCards() async {
    final String? value = await storage.read(key: _glassCardsKey);
    if (value == null) return null;
    return value == 'true';
  }

  @override
  Future<void> saveGlassCards(bool enabled) => storage.write(key: _glassCardsKey, value: '$enabled');

  @override
  Future<String?> readPalette() => storage.read(key: _paletteKey);

  @override
  Future<void> savePalette(String palette) => storage.write(key: _paletteKey, value: palette);
}
