import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../l10n/generated/app_localizations.dart';
import 'low_battery_monitor.dart';

/// Something that can tell the user about new firmware (FR-04).
abstract interface class FirmwareNotifier {
  Future<void> notifyFirmwareUpdate({
    required String address,
    required String deviceName,
    required String latestVersion,
    String? installedVersion,
  });
}

/// Local notifications via flutter_local_notifications. Tapping a notification opens the
/// device: the device address is the payload and is published on [taps].
class NotificationService implements FirmwareNotifier, LowBatteryNotifier {
  NotificationService({AppLocalizations Function()? localizations})
    : _localizations = localizations ?? (() => localizationsFor(null));

  static const _firmwareChannel = AndroidNotificationDetails(
    'firmware_updates',
    'Firmware updates',
    channelDescription: 'New firmware for one of your Bluetooth devices',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    icon: 'ic_notification',
  );

  static const _batteryChannel = AndroidNotificationDetails(
    'low_battery',
    'Low battery',
    channelDescription: 'Battery of a Bluetooth device is running low',
    importance: Importance.high,
    priority: Priority.high,
    icon: 'ic_notification',
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final AppLocalizations Function() _localizations;
  final StreamController<String> _taps = StreamController.broadcast();
  String? _launchPayload;
  bool _initialized = false;

  /// Device addresses of tapped notifications while the app is running.
  Stream<String> get taps => _taps.stream;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null) _taps.add(payload);
        },
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _launchPayload = launch!.notificationResponse?.payload;
      }
      _initialized = true;
    } on Exception catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  /// The device address of the notification that started the app, once.
  String? takeLaunchPayload() {
    final payload = _launchPayload;
    _launchPayload = null;
    return payload;
  }

  @override
  Future<void> notifyFirmwareUpdate({
    required String address,
    required String deviceName,
    required String latestVersion,
    String? installedVersion,
  }) async {
    if (!_initialized) return;
    final l10n = _localizations();
    await _plugin.show(
      id: _idFor('firmware', address),
      title: l10n.notificationFirmwareTitle(deviceName),
      body: installedVersion == null
          ? l10n.notificationFirmwareBodyShort(latestVersion)
          : l10n.notificationFirmwareBody(latestVersion, installedVersion),
      notificationDetails: const NotificationDetails(android: _firmwareChannel),
      payload: address,
    );
  }

  @override
  Future<void> notifyLowBattery({
    required String address,
    required String deviceName,
    required int level,
  }) async {
    if (!_initialized) return;
    final l10n = _localizations();
    await _plugin.show(
      id: _idFor('battery', address),
      title: l10n.notificationBatteryTitle(deviceName),
      body: l10n.notificationBatteryBody(level),
      notificationDetails: const NotificationDetails(android: _batteryChannel),
      payload: address,
    );
  }

  /// Stable id per device and kind, so a newer notification replaces the older one.
  static int _idFor(String kind, String address) =>
      Object.hash(kind, address) & 0x7fffffff;

  /// Texts in [preferred] if set, otherwise in the system language, falling back to English.
  static AppLocalizations localizationsFor(Locale? preferred) {
    final locale = preferred ?? PlatformDispatcher.instance.locale;
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale.languageCode,
    );
    return lookupAppLocalizations(supported ? locale : const Locale('en'));
  }
}
