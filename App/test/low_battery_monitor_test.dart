import 'package:bt_inspector/notifications/low_battery_monitor.dart';
import 'package:bt_inspector/settings/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecordingBatteryNotifier implements LowBatteryNotifier {
  final List<int> levels = [];

  @override
  Future<void> notifyLowBattery({
    required String address,
    required String deviceName,
    required int level,
  }) async => levels.add(level);
}

void main() {
  late RecordingBatteryNotifier notifier;
  late SettingsController settings;
  late LowBatteryMonitor monitor;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    notifier = RecordingBatteryNotifier();
    settings = SettingsController(prefs);
    monitor = LowBatteryMonitor(
      notifier: notifier,
      settings: settings,
      prefs: prefs,
    );
  });

  Future<void> report(int level) =>
      monitor.onBatteryLevel(address: 'A', deviceName: 'Buds', level: level);

  test('warns once below the threshold and again after charging', () async {
    await report(50);
    await report(19);
    await report(15);
    expect(notifier.levels, [19]);

    await report(80);
    await report(10);
    expect(notifier.levels, [19, 10]);
  });

  test('respects the settings', () async {
    await settings.setLowBatteryThreshold(10);
    await report(15);
    expect(notifier.levels, isEmpty);

    await settings.setLowBatteryWarning(false);
    await report(5);
    expect(notifier.levels, isEmpty);
  });
}
