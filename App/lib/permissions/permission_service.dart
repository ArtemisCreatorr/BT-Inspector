import 'package:permission_handler/permission_handler.dart';

enum PermissionResult { granted, denied, permanentlyDenied }

/// Runtime permissions (NFR-02): BLUETOOTH_SCAN and BLUETOOTH_CONNECT ("Nearby devices")
/// and POST_NOTIFICATIONS.
class PermissionService {
  const PermissionService();

  static const _bluetooth = [
    Permission.bluetoothScan,
    Permission.bluetoothConnect,
  ];

  Future<PermissionResult> bluetoothStatus() async =>
      _combine([for (final p in _bluetooth) await p.status]);

  Future<PermissionResult> requestBluetooth() async {
    final statuses = await _bluetooth.request();
    return _combine(statuses.values);
  }

  Future<PermissionResult> notificationStatus() async =>
      _combine([await Permission.notification.status]);

  Future<PermissionResult> requestNotifications() async =>
      _combine([await Permission.notification.request()]);

  Future<bool> openSettings() => openAppSettings();

  PermissionResult _combine(Iterable<PermissionStatus> statuses) {
    if (statuses.every((s) => s.isGranted)) return PermissionResult.granted;
    if (statuses.any((s) => s.isPermanentlyDenied)) {
      return PermissionResult.permanentlyDenied;
    }
    return PermissionResult.denied;
  }
}
