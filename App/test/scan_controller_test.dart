import 'package:bt_inspector/bluetooth/bluetooth_api.dart';
import 'package:bt_inspector/bluetooth/scan_result.dart';
import 'package:bt_inspector/devices/scan_controller.dart';
import 'package:bt_inspector/permissions/permission_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

BleScanResult result(String address, int rssi) =>
    BleScanResult(address: address, rssi: rssi, receivedAt: DateTime.now());

void main() {
  late FakeBluetoothApi api;
  late FakePermissionService permissions;
  late ScanController scan;

  setUp(() {
    api = FakeBluetoothApi();
    permissions = FakePermissionService();
    scan = ScanController(api: api, permissions: permissions);
  });

  tearDown(() => scan.dispose());

  test('keeps the latest result per device, strongest first', () async {
    await scan.start();
    expect(scan.isScanning, isTrue);

    api.scanEvents
      ..add(result('A', -80))
      ..add(result('B', -60))
      ..add(result('A', -50));
    await pumpEventQueue();

    expect(scan.results.map((r) => '${r.address}${r.rssi}'), ['A-50', 'B-60']);

    scan.stop();
    expect(scan.isScanning, isFalse);
  });

  test('stops with an error code', () async {
    await scan.start();
    api.scanEvents.addError(const BluetoothApiException('disabled'));
    await pumpEventQueue();

    expect(scan.isScanning, isFalse);
    expect(scan.error, 'disabled');
  });

  test('does not scan without permission', () async {
    permissions
      ..result = PermissionResult.denied
      ..afterRequest = PermissionResult.denied;

    await scan.start();

    expect(scan.isScanning, isFalse);
    expect(scan.error, 'permission_denied');
  });

  test('parses advertisements and derives the manufacturer', () {
    final parsed = BleScanResult.fromMap({
      'address': 'AA',
      'name': null,
      'rssi': -70,
      'connectable': true,
      'manufacturerIds': [0x038F],
    });
    expect(parsed.manufacturer, 'Xiaomi');
    expect(parsed.displayName, 'AA');
    expect(parsed.signalQuality, closeTo(0.5, 0.01));
  });
}
