/// One BLE advertisement received during a scan (FR-09).
class BleScanResult {
  const BleScanResult({
    required this.address,
    required this.rssi,
    required this.receivedAt,
    this.name,
    this.txPower,
    this.connectable = false,
    this.serviceUuids = const [],
    this.manufacturerIds = const [],
  });

  final String address;
  final String? name;

  /// Received signal strength in dBm, typically -30 (very close) to -100 (far away).
  final int rssi;

  /// Transmit power announced by the device, if any.
  final int? txPower;
  final bool connectable;
  final List<String> serviceUuids;

  /// Bluetooth SIG company identifiers from the manufacturer specific data.
  final List<int> manufacturerIds;
  final DateTime receivedAt;

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name! : address;

  /// Signal quality from 0.0 (-100 dBm or weaker) to 1.0 (-40 dBm or stronger).
  double get signalQuality => ((rssi + 100) / 60).clamp(0.0, 1.0);

  /// Manufacturer derived from the company identifier of the advertisement.
  String? get manufacturer {
    for (final id in manufacturerIds) {
      final name = companyNames[id];
      if (name != null) return name;
    }
    return null;
  }

  /// A small selection of Bluetooth SIG company identifiers.
  static const companyNames = <int, String>{
    0x0006: 'Microsoft',
    0x004C: 'Apple',
    0x0075: 'Samsung',
    0x0087: 'Garmin',
    0x00E0: 'Google',
    0x012D: 'Sony',
    0x0157: 'Zepp Health',
    0x038F: 'Xiaomi',
  };

  factory BleScanResult.fromMap(Map<Object?, Object?> map, {DateTime? now}) =>
      BleScanResult(
        address: map['address']! as String,
        name: map['name'] as String?,
        rssi: map['rssi']! as int,
        txPower: map['txPower'] as int?,
        connectable: map['connectable'] as bool? ?? false,
        serviceUuids: (map['serviceUuids'] as List<Object?>? ?? const [])
            .cast<String>(),
        manufacturerIds: (map['manufacturerIds'] as List<Object?>? ?? const [])
            .cast<int>(),
        receivedAt: now ?? DateTime.now(),
      );
}
