import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences, persisted with shared_preferences.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs)
    : _themeMode = _parseThemeMode(_prefs.getString(_themeKey));

  static const _themeKey = 'theme_mode';
  static const _notificationPromptKey = 'notification_prompt_shown';
  static const _lowBatteryWarningKey = 'low_battery_warning';
  static const _lowBatteryThresholdKey = 'low_battery_threshold';

  /// Thresholds offered in the settings.
  static const lowBatteryThresholds = [10, 15, 20, 30];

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

  /// Whether the app already explained and asked for the notification permission.
  bool get notificationPromptShown =>
      _prefs.getBool(_notificationPromptKey) ?? false;

  Future<void> markNotificationPromptShown() =>
      _prefs.setBool(_notificationPromptKey, true);

  /// FR-11: whether to warn about low battery levels.
  bool get lowBatteryWarning => _prefs.getBool(_lowBatteryWarningKey) ?? true;

  Future<void> setLowBatteryWarning(bool enabled) async {
    await _prefs.setBool(_lowBatteryWarningKey, enabled);
    notifyListeners();
  }

  /// Battery level in percent below which the warning is shown.
  int get lowBatteryThreshold => _prefs.getInt(_lowBatteryThresholdKey) ?? 20;

  Future<void> setLowBatteryThreshold(int percent) async {
    await _prefs.setInt(_lowBatteryThresholdKey, percent);
    notifyListeners();
  }

  static ThemeMode _parseThemeMode(String? value) => ThemeMode.values
      .firstWhere((m) => m.name == value, orElse: () => ThemeMode.system);
}
