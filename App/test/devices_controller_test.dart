import 'package:bt_inspector/bluetooth/bluetooth_api.dart';
import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/bluetooth/device_details.dart';
import 'package:bt_inspector/bluetooth/manufacturer_resolver.dart';
import 'package:bt_inspector/devices/devices_controller.dart';
import 'package:bt_inspector/permissions/permission_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'test_store.dart';

void main() {
  late FakeBluetoothApi api;
  late FakePermissionService permissions;
  late DevicesController controller;

  setUp(() {
    api = FakeBluetoothApi();
    permissions = FakePermissionService();
    controller = DevicesController(api: api, permissions: permissions);
  });

  test('lists connected devices first, then by name', () async {
    api.devices = const [
      BtDevice(address: '1', name: 'b speaker'),
      BtDevice(address: '2', name: 'Watch', connected: true),
      BtDevice(address: '3', name: 'A headset'),
    ];

    await controller.init();

    expect(controller.status, DevicesStatus.ready);
    expect(controller.devices.map((d) => d.address), ['2', '3', '1']);
  });

  test('does not touch Bluetooth without permission', () async {
    permissions.result = PermissionResult.denied;

    await controller.init();

    expect(controller.status, DevicesStatus.permissionDenied);
    expect(api.pairedCalls, 0);
  });

  test('loads devices after the permission is granted', () async {
    permissions.result = PermissionResult.denied;
    api.devices = const [BtDevice(address: '1')];
    await controller.init();

    await controller.requestPermission();

    expect(controller.status, DevicesStatus.ready);
    expect(controller.devices, hasLength(1));
  });

  test('reports a disabled adapter', () async {
    api.adapter = const AdapterState(available: true, enabled: false);

    await controller.init();

    expect(controller.status, DevicesStatus.bluetoothOff);
  });

  test('keeps details and resolves the manufacturer from them', () async {
    api.devices = const [BtDevice(address: 'X', name: 'Unknown thing')];
    api.details['X'] = const DeviceDetails(
      manufacturer: 'Xiaomi Inc.',
      firmwareRevision: '1.2.3',
    );
    await controller.init();

    await controller.loadDetails('X');

    expect(controller.detailsFor('X')?.installedVersion, '1.2.3');
    expect(
      controller.manufacturerFor('X'),
      const ManufacturerInfo('Xiaomi', ManufacturerSource.device),
    );
    expect(controller.isLoadingDetails('X'), isFalse);
  });

  test('saves listed devices and read details in the history', () async {
    final store = await openTestStore();
    addTearDown(store.close);
    controller = DevicesController(
      api: api,
      permissions: permissions,
      store: store,
    );
    api.devices = const [
      BtDevice(address: 'X', name: 'Xbox Wireless Controller'),
    ];
    api.details['X'] = const DeviceDetails(firmwareRevision: '5.17.3202.0');

    await controller.init();
    await controller.loadDetails('X');

    final stored = store.byAddress('X')!;
    expect(stored.name, 'Xbox Wireless Controller');
    expect(stored.manufacturer, 'Microsoft');
    expect(stored.firmwareVersion, '5.17.3202.0');
  });
}
