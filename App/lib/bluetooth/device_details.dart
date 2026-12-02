/// Data read from a device on demand: Battery Service and Device Information Service (BLE),
/// plus values the classic stack knows. Every field is optional because devices expose
/// very different subsets.
class DeviceDetails {
  const DeviceDetails({
    this.batteryLevel,
    this.manufacturer,
    this.model,
    this.serialNumber,
    this.hardwareRevision,
    this.firmwareRevision,
    this.softwareRevision,
    this.services = const [],
    this.uuids = const [],
    this.gattError,
  });

  final int? batteryLevel;

  /// Manufacturer Name String (0x2A29) as reported by the device itself.
  final String? manufacturer;
  final String? model;
  final String? serialNumber;
  final String? hardwareRevision;
  final String? firmwareRevision;
  final String? softwareRevision;

  /// GATT services discovered during this read.
  final List<String> services;

  /// Service UUIDs cached by Android.
  final List<String> uuids;

  /// Why GATT data could not be read completely, e.g. `timeout` or `not_supported`.
  final String? gattError;

  /// The best firmware version string the device offers.
  String? get installedVersion => firmwareRevision ?? softwareRevision;

  factory DeviceDetails.fromMap(Map<Object?, Object?> map) => DeviceDetails(
    batteryLevel: map['batteryLevel'] as int?,
    manufacturer: map['manufacturer'] as String?,
    model: map['model'] as String?,
    serialNumber: map['serialNumber'] as String?,
    hardwareRevision: map['hardwareRevision'] as String?,
    firmwareRevision: map['firmwareRevision'] as String?,
    softwareRevision: map['softwareRevision'] as String?,
    services: (map['services'] as List<Object?>? ?? const []).cast<String>(),
    uuids: (map['uuids'] as List<Object?>? ?? const []).cast<String>(),
    gattError: map['gattError'] as String?,
  );
}
