import 'dart:convert';

import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/export/history_exporter.dart';
import 'package:bt_inspector/storage/stored_device.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final devices = [
    StoredDevice(
      address: 'AA:BB',
      name: 'Speaker, "Kitchen"',
      manufacturer: 'JBL',
      type: BtDeviceType.classic,
      category: DeviceCategory.audio,
      batteryLevel: 80,
      firstSeen: DateTime(2026, 1, 1, 8),
      lastSeen: DateTime(2026, 1, 2, 9, 30),
      isFavorite: true,
    ),
    StoredDevice(
      address: 'CC:DD',
      firstSeen: DateTime(2026, 1, 1),
      lastSeen: DateTime(2026, 1, 1),
    ),
  ];

  test('writes CSV with header and escaped fields', () {
    final lines = HistoryExporter.toCsv(devices).trimRight().split('\r\n');

    expect(lines, hasLength(3));
    expect(lines.first, startsWith('address,name,custom_name,manufacturer'));
    expect(lines[1], startsWith('AA:BB,"Speaker, ""Kitchen""",,JBL,'));
    expect(lines[1], contains(',80,true,2026-01-01T08:00:00.000,'));
    expect(lines[2], startsWith('CC:DD,,,,'));
  });

  test('writes JSON with all devices', () {
    final json =
        jsonDecode(HistoryExporter.toJson(devices)) as Map<String, Object?>;
    final rows = (json['devices']! as List<Object?>)
        .cast<Map<String, Object?>>();

    expect(json['exportedAt'], isA<String>());
    expect(rows, hasLength(2));
    expect(rows.first['name'], 'Speaker, "Kitchen"');
    expect(rows.first['category'], 'audio');
    expect(rows.first['favorite'], true);
    expect(rows.last['last_connected'], isNull);
  });
}
