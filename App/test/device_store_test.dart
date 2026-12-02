import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/storage/device_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_store.dart';

void main() {
  late DeviceStore store;

  setUp(() async => store = await openTestStore());
  tearDown(() => store.close());

  test('stores seen devices and keeps known values', () async {
    final first = DateTime(2026, 1, 1, 10);
    final second = DateTime(2026, 1, 2, 10);

    await store.saveSeen(const [
      BtDevice(
        address: 'A',
        name: 'Mi Smart Band 8',
        type: BtDeviceType.le,
        category: DeviceCategory.wearable,
        connected: true,
      ),
    ], now: first);
    await store.saveSeen(const [BtDevice(address: 'A')], now: second);

    final device = store.byAddress('A')!;
    expect(device.name, 'Mi Smart Band 8');
    expect(device.type, BtDeviceType.le);
    expect(device.category, DeviceCategory.wearable);
    expect(device.firstSeen, first);
    expect(device.lastSeen, second);
    expect(device.lastConnected, first);
  });

  test('saves details without overwriting with empty values', () async {
    await store.saveSeen(const [BtDevice(address: 'A')]);
    await store.saveDetails(
      'A',
      manufacturer: 'Xiaomi',
      firmwareVersion: '2.1.0',
    );
    await store.saveDetails('A', firmwareVersion: '  ', batteryLevel: 40);

    final device = store.byAddress('A')!;
    expect(device.manufacturer, 'Xiaomi');
    expect(device.firmwareVersion, '2.1.0');
    expect(device.batteryLevel, 40);
  });

  test('lists most recently seen first and deletes', () async {
    await store.saveSeen(const [BtDevice(address: 'old')], now: DateTime(2025));
    await store.saveSeen(const [BtDevice(address: 'new')], now: DateTime(2026));

    expect(store.devices.map((d) => d.address), ['new', 'old']);

    await store.delete('old');
    expect(store.devices.map((d) => d.address), ['new']);
  });
}
