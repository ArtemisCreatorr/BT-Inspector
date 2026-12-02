import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/storage/device_store.dart';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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

  test('upgrades a version 1 database without losing rows', () async {
    final dir = await Directory.systemTemp.createTemp('bt_inspector_db');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'devices.db');

    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE devices (address TEXT PRIMARY KEY, name TEXT, '
          'manufacturer TEXT, model TEXT, device_type TEXT, category TEXT, '
          'firmware_version TEXT, battery_level INTEGER, '
          'first_seen INTEGER NOT NULL, last_seen INTEGER NOT NULL, '
          'last_connected INTEGER)',
        ),
      ),
    );
    await v1.insert('devices', {
      'address': 'A',
      'name': 'Old device',
      'first_seen': 1,
      'last_seen': 2,
    });
    await v1.close();

    final upgraded = await DeviceStore.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    addTearDown(upgraded.close);
    await upgraded.saveNotifiedVersion('A', '1.0');

    expect(upgraded.byAddress('A')!.name, 'Old device');
    expect(upgraded.byAddress('A')!.notifiedVersion, '1.0');
  });

  test('renames devices and lists favourites first (FR-07)', () async {
    await store.saveSeen(const [
      BtDevice(address: 'fav', name: 'Band'),
    ], now: DateTime(2025));
    await store.saveSeen(const [BtDevice(address: 'new')], now: DateTime(2026));

    await store.setFavorite('fav', true);
    await store.setCustomName('fav', '  My band ');

    expect(store.devices.map((d) => d.address), ['fav', 'new']);
    expect(store.byAddress('fav')!.displayName, 'My band');

    await store.setCustomName('fav', '');
    expect(store.byAddress('fav')!.displayName, 'Band');
  });
}
