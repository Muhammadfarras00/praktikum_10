import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan KasirKita: mode tema dan warna utama (disimpan permanen).
class SettingsProvider extends ChangeNotifier {
  static const _keyThemeMode = 'theme_mode';
  static const _keyColorIndex = 'color_index';

  static const List<({String name, Color color})> colorOptions = [
    (name: 'Biru', color: Colors.blue),
    (name: 'Teal', color: Colors.teal),
    (name: 'Oranye', color: Colors.orange),
    (name: 'Merah Muda', color: Colors.pink),
  ];

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  ThemeMode _themeMode = ThemeMode.system;
  int _colorIndex = 0;

  ThemeMode get themeMode => _themeMode;
  int get colorIndex => _colorIndex;
  Color get seedColor => colorOptions[_colorIndex].color;

  Future<void> load() async {
    final savedMode = await _prefs.getString(_keyThemeMode);
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedMode,
      orElse: () => ThemeMode.system,
    );
    final saved = await _prefs.getInt(_keyColorIndex);
    _colorIndex =
        (saved == null || saved < 0 || saved >= colorOptions.length) ? 0 : saved;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_keyThemeMode, mode.name);
  }

  Future<void> setColorIndex(int index) async {
    _colorIndex = index;
    notifyListeners();
    await _prefs.setInt(_keyColorIndex, index);
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    _themeMode = ThemeMode.system;
    _colorIndex = 0;
    notifyListeners();
  }
}
