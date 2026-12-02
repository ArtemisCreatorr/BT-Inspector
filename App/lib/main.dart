import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'settings/settings_controller.dart';
import 'storage/device_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsController(await SharedPreferences.getInstance());
  final store = await DeviceStore.open();
  runApp(BtInspectorApp(settings: settings, store: store));
}
