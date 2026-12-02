import '../bluetooth/bt_device.dart';

/// A device the app has seen, as saved in SQLite (FR-05).
class StoredDevice {
  const StoredDevice({
    required this.address,
    this.name,
    this.manufacturer,
    this.model,
    this.type = BtDeviceType.unknown,
    this.category = DeviceCategory.unknown,
    this.firmwareVersion,
    this.batteryLevel,
    required this.firstSeen,
    required this.lastSeen,
    this.lastConnected,
    this.latestVersion,
    this.firmwareStatus,
    this.firmwareCheckedAt,
    this.notifiedVersion,
    this.customName,
    this.isFavorite = false,
  });

  final String address;
  final String? name;
  final String? manufacturer;
  final String? model;
  final BtDeviceType type;
  final DeviceCategory category;

  /// Last firmware version read from the device.
  final String? firmwareVersion;
  final int? batteryLevel;
  final DateTime firstSeen;
  final DateTime lastSeen;
  final DateTime? lastConnected;

  /// Latest version known from the last firmware check.
  final String? latestVersion;

  /// Name of the `FirmwareStatus` of the last firmware check.
  final String? firmwareStatus;
  final DateTime? firmwareCheckedAt;

  /// Firmware version the user was last notified about.
  final String? notifiedVersion;

  /// Name given by the user in the app (FR-07).
  final String? customName;
  final bool isFavorite;

  String get displayName {
    for (final candidate in [customName, name]) {
      if (candidate != null && candidate.trim().isNotEmpty) return candidate;
    }
    return address;
  }

  factory StoredDevice.fromRow(Map<String, Object?> row) => StoredDevice(
    address: row['address']! as String,
    name: row['name'] as String?,
    manufacturer: row['manufacturer'] as String?,
    model: row['model'] as String?,
    type: BtDeviceType.parse(row['device_type'] as String?),
    category: DeviceCategory.parse(row['category'] as String?),
    firmwareVersion: row['firmware_version'] as String?,
    batteryLevel: row['battery_level'] as int?,
    firstSeen: _date(row['first_seen'])!,
    lastSeen: _date(row['last_seen'])!,
    lastConnected: _date(row['last_connected']),
    latestVersion: row['latest_version'] as String?,
    firmwareStatus: row['firmware_status'] as String?,
    firmwareCheckedAt: _date(row['firmware_checked_at']),
    notifiedVersion: row['notified_version'] as String?,
    customName: row['custom_name'] as String?,
    isFavorite: (row['is_favorite'] as int? ?? 0) == 1,
  );

  static DateTime? _date(Object? millis) =>
      millis is int ? DateTime.fromMillisecondsSinceEpoch(millis) : null;
}
