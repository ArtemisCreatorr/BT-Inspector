/// Transport of a Bluetooth device as reported by Android.
enum BtDeviceType {
  classic,
  le,
  dual,
  unknown;

  static BtDeviceType parse(String? value) => BtDeviceType.values.firstWhere(
    (t) => t.name == value,
    orElse: () => BtDeviceType.unknown,
  );
}

/// Coarse device category derived from the Bluetooth class of device.
enum DeviceCategory {
  audio,
  computer,
  phone,
  wearable,
  health,
  imaging,
  toy,
  networking,
  gamepad,
  keyboard,
  mouse,
  peripheral,
  unknown;

  static DeviceCategory parse(String? value) => DeviceCategory.values
      .firstWhere((c) => c.name == value, orElse: () => DeviceCategory.unknown);
}

/// A paired Bluetooth device as delivered by the native module.
class BtDevice {
  const BtDevice({
    required this.address,
    this.name,
    this.alias,
    this.type = BtDeviceType.unknown,
    this.category = DeviceCategory.unknown,
    this.majorClass,
    this.deviceClass,
    this.bonded = true,
    this.connected = false,
    this.batteryLevel,
    this.uuids = const [],
  });

  final String address;
  final String? name;

  /// Name the user gave the device in the Android Bluetooth settings.
  final String? alias;
  final BtDeviceType type;
  final DeviceCategory category;
  final int? majorClass;
  final int? deviceClass;
  final bool bonded;
  final bool connected;

  /// Battery level reported by the classic stack (e.g. HFP headsets).
  final int? batteryLevel;

  /// Service UUIDs cached by Android from the last SDP / GATT discovery.
  final List<String> uuids;

  String get displayName {
    for (final candidate in [alias, name]) {
      if (candidate != null && candidate.trim().isNotEmpty) return candidate;
    }
    return address;
  }

  factory BtDevice.fromMap(Map<Object?, Object?> map) => BtDevice(
    address: map['address']! as String,
    name: map['name'] as String?,
    alias: map['alias'] as String?,
    type: BtDeviceType.parse(map['type'] as String?),
    category: DeviceCategory.parse(map['category'] as String?),
    majorClass: map['majorClass'] as int?,
    deviceClass: map['deviceClass'] as int?,
    bonded: map['bonded'] as bool? ?? true,
    connected: map['connected'] as bool? ?? false,
    batteryLevel: map['batteryLevel'] as int?,
    uuids: (map['uuids'] as List<Object?>? ?? const []).cast<String>(),
  );
}
