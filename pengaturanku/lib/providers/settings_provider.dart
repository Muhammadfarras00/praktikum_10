import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Satu pilihan warna utama tema.
class ThemeColorOption {
  const ThemeColorOption(this.name, this.color);
  final String name;
  final Color color;
}

/// Menyimpan pengaturan di memori (untuk tampilan) dan di penyimpanan HP
/// (agar tetap ada setelah aplikasi ditutup).
class SettingsProvider extends ChangeNotifier {
  // Konstanta kunci: mencegah salah ketik
  static const _keyThemeMode = 'theme_mode';
  static const _keyUserName = 'user_name';
  static const _keyColorIndex = 'color_index';
  static const _keyOnboarding = 'sudah_onboarding';
  static const _keyFontSize = 'font_size';

  // Tugas 1: pilihan warna tema (minimal 4)
  static const List<ThemeColorOption> colorOptions = [
    ThemeColorOption('Indigo', Colors.indigo),
    ThemeColorOption('Teal', Colors.teal),
    ThemeColorOption('Oranye', Colors.orange),
    ThemeColorOption('Merah Muda', Colors.pink),
    ThemeColorOption('Hijau', Colors.green),
  ];

  // Nilai tambahan: ukuran huruf
  static const List<String> fontSizeLabels = ['Kecil', 'Sedang', 'Besar'];
  static const List<double> fontScales = [0.85, 1.0, 1.2];

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  ThemeMode _themeMode = ThemeMode.system;
  String _userName = '';
  int _colorIndex = 0;
  bool _onboardingDone = false;
  int _fontSizeIndex = 1;

  ThemeMode get themeMode => _themeMode;
  String get userName => _userName;
  int get colorIndex => _colorIndex;
  Color get seedColor => colorOptions[_colorIndex].color;
  String get colorName => colorOptions[_colorIndex].name;
  bool get onboardingDone => _onboardingDone;
  int get fontSizeIndex => _fontSizeIndex;
  double get fontScale => fontScales[_fontSizeIndex];
  String get fontSizeLabel => fontSizeLabels[_fontSizeIndex];

  // Indeks yang tersimpan bisa tidak valid (mis. daftar warna berubah).
  int _safeIndex(int? value, int length, int fallback) {
    if (value == null || value < 0 || value >= length) return fallback;
    return value;
  }

  // Dipanggil sekali saat aplikasi dibuka
  Future<void> load() async {
    final savedMode = await _prefs.getString(_keyThemeMode);
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedMode,
      orElse: () => ThemeMode.system,
    );
    _userName = await _prefs.getString(_keyUserName) ?? '';
    _colorIndex = _safeIndex(
        await _prefs.getInt(_keyColorIndex), colorOptions.length, 0);
    _onboardingDone = await _prefs.getBool(_keyOnboarding) ?? false;
    _fontSizeIndex =
        _safeIndex(await _prefs.getInt(_keyFontSize), fontScales.length, 1);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners(); // tampilan langsung berubah
    await _prefs.setString(_keyThemeMode, mode.name); // lalu disimpan
  }

  Future<void> setUserName(String name) async {
    _userName = name.trim();
    notifyListeners();
    await _prefs.setString(_keyUserName, _userName);
  }

  // Tugas 1: simpan INDEKS warna (setInt)
  Future<void> setColorIndex(int index) async {
    _colorIndex = _safeIndex(index, colorOptions.length, 0);
    notifyListeners();
    await _prefs.setInt(_keyColorIndex, _colorIndex);
  }

  // Nilai tambahan: ukuran huruf
  Future<void> setFontSizeIndex(int index) async {
    _fontSizeIndex = _safeIndex(index, fontScales.length, 1);
    notifyListeners();
    await _prefs.setInt(_keyFontSize, _fontSizeIndex);
  }

  // Tugas 2: selesai onboarding -> simpan nama dan tandai sudah (setBool)
  Future<void> completeOnboarding(String name) async {
    _userName = name.trim();
    _onboardingDone = true;
    notifyListeners(); // AppGate langsung pindah ke halaman utama
    await _prefs.setString(_keyUserName, _userName);
    await _prefs.setBool(_keyOnboarding, true);
  }

  // Nilai tambahan: hapus semua pengaturan dengan clear()
  Future<void> resetAll() async {
    await _prefs.clear();
    _themeMode = ThemeMode.system;
    _userName = '';
    _colorIndex = 0;
    _onboardingDone = false; // onboarding tampil lagi
    _fontSizeIndex = 1;
    notifyListeners();
  }
}
