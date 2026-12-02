import 'package:bt_inspector/l10n/generated/app_localizations.dart';
import 'package:bt_inspector/settings/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to the system theme', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(await SharedPreferences.getInstance());

    expect(settings.themeMode, ThemeMode.system);
  });

  test('remembers the chosen theme', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await SettingsController(prefs).setThemeMode(ThemeMode.dark);

    expect(SettingsController(prefs).themeMode, ThemeMode.dark);
  });

  test('remembers the language and can follow the system again', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsController(prefs);
    expect(settings.locale, isNull);

    await settings.setLocale(const Locale('de'));
    expect(SettingsController(prefs).locale, const Locale('de'));

    await settings.setLocale(null);
    expect(SettingsController(prefs).locale, isNull);
  });

  test('provides German and English texts (FR-12)', () {
    expect(lookupAppLocalizations(const Locale('de')).devicesTitle, 'Geräte');
    expect(lookupAppLocalizations(const Locale('en')).devicesTitle, 'Devices');
    expect(
      lookupAppLocalizations(const Locale('de')).firmwareCheckDone(2),
      'Firmware-Prüfung abgeschlossen: 2 Updates verfügbar.',
    );
  });
}
