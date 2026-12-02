import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/settings_controller.dart';

/// Shows the low battery notification.
abstract interface class LowBatteryNotifier {
  Future<void> notifyLowBattery({
    required String address,
    required String deviceName,
    required int level,
  });
}

/// Receives every battery level the app reads from a device.
abstract interface class BatteryLevelListener {
  Future<void> onBatteryLevel({
    required String address,
    required String deviceName,
    required int level,
  });
}

/// FR-11: warns once when a device's battery drops below the threshold from the settings.
/// The warning is armed again when the level rises above the threshold (device charged).
class LowBatteryMonitor implements BatteryLevelListener {
  LowBatteryMonitor({
    required this._notifier,
    required this._settings,
    required this._prefs,
  });

  static const _warnedKey = 'low_battery_warned';

  final LowBatteryNotifier _notifier;
  final SettingsController _settings;
  final SharedPreferences _prefs;

  Set<String> get _warned => (_prefs.getStringList(_warnedKey) ?? []).toSet();

  @override
  Future<void> onBatteryLevel({
    required String address,
    required String deviceName,
    required int level,
  }) async {
    final warned = _warned;
    if (level >= _settings.lowBatteryThreshold) {
      if (warned.remove(address)) {
        await _prefs.setStringList(_warnedKey, warned.toList());
      }
      return;
    }
    if (!_settings.lowBatteryWarning || warned.contains(address)) return;
    try {
      await _notifier.notifyLowBattery(
        address: address,
        deviceName: deviceName,
        level: level,
      );
      warned.add(address);
      await _prefs.setStringList(_warnedKey, warned.toList());
    } on Exception catch (e) {
      debugPrint('Could not show low battery warning: $e');
    }
  }
}
