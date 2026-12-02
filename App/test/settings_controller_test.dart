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
}
