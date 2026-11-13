import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  static const String _selectedHymnalKey = 'selectedHymnal';
  static const String _fontSizeKey = 'fontSize';
  static const String _themeModeKey = 'themeMode';
  static const String _keepScreenOnKey = 'keepScreenOn';
  static const String _showBackgroundImageKey = 'showBackgroundImage';
  static const String _glassTintKey = 'glassTint';
  static const String _pageTurnKey = 'pageTurn';
  static const String _pageSoundKey = 'pageSound';

  /// Tinte del cristal por defecto: 0, transparente como agua (el aprobado
  /// en el laboratorio). Cualquier tinte mayor agrega un desenfoque mínimo
  /// que lo vuelve mate.
  static const double defaultGlassTint = 0;

  Future<String?> getSelectedHymnalId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedHymnalKey);
  }

  Future<void> setSelectedHymnalId(String hymnalId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedHymnalKey, hymnalId);
  }

  Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_fontSizeKey) ?? 16.0;
  }

  Future<void> setFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, size);
  }

  Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey) ?? 'system';
  }

  Future<void> setThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode);
  }

  /// Pase de hoja entre himnos: 'curl' (doblar), 'turn' (girar) o
  /// 'slide' (deslizar).
  Future<String> getPageTurn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pageTurnKey) ?? 'curl';
  }

  Future<void> setPageTurn(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pageTurnKey, value);
  }

  /// Sonido de papel al pasar la hoja.
  Future<bool> getPageSound() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pageSoundKey) ?? true;
  }

  Future<void> setPageSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pageSoundKey, value);
  }

  Future<bool> getKeepScreenOn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keepScreenOnKey) ?? false;
  }

  Future<void> setKeepScreenOn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keepScreenOnKey, value);
  }

  Future<bool> getShowBackgroundImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_showBackgroundImageKey) ?? true;
  }

  Future<void> setShowBackgroundImage(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showBackgroundImageKey, value);
  }

  /// Tinte del cristal, de 0 (transparente) a 1 (tintado).
  Future<double> getGlassTint() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_glassTintKey) ?? defaultGlassTint;
  }

  Future<void> setGlassTint(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_glassTintKey, value);
  }
}
