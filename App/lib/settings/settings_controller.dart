import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences, persisted with shared_preferences.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs)
    : _themeMode = _parseThemeMode(_prefs.getString(_themeKey));

  static const _themeKey = 'theme_mode';

  final SharedPreferences _prefs;
  ThemeMode _themeMode;

  /// FR-06: dark, light or system theme.
  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_themeKey, mode.name);
  }

  static ThemeMode _parseThemeMode(String? value) => ThemeMode.values
      .firstWhere((m) => m.name == value, orElse: () => ThemeMode.system);
}
