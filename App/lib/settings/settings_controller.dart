import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences, persisted with shared_preferences.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs)
    : _themeMode = _parseThemeMode(_prefs.getString(_themeKey)),
      _locale = _parseLocale(_prefs.getString(_localeKey)) ?? const Locale('zh');

  static const _themeKey = 'theme_mode';
  static const _localeKey = 'locale';

  /// Languages of the UI (FR-12).
  static const supportedLanguages = ['en', 'de', 'zh'];
  static const _notificationPromptKey = 'notification_prompt_shown';
  static const _lowBatteryWarningKey = 'low_battery_warning';
  static const _lowBatteryThresholdKey = 'low_battery_threshold';

  /// Thresholds offered in the settings.
  static const lowBatteryThresholds = [10, 15, 20, 30];

  final SharedPreferences _prefs;
  ThemeMode _themeMode;
  Locale? _locale;

  /// FR-06: dark, light or system theme.
  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_themeKey, mode.name);
  }

  /// FR-12: the chosen UI language, or null to follow the system language.
  Locale? get locale => _locale;

  Future<void> setLocale(Locale? locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _prefs.remove(_localeKey);
    } else {
      await _prefs.setString(_localeKey, locale.languageCode);
    }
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

  static Locale? _parseLocale(String? code) =>
      supportedLanguages.contains(code) ? Locale(code!) : null;

  static ThemeMode _parseThemeMode(String? value) => ThemeMode.values
      .firstWhere((m) => m.name == value, orElse: () => ThemeMode.system);
}
