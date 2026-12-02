import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/firmware/firmware_catalog.dart';
import 'package:bt_inspector/firmware/firmware_controller.dart';
import 'package:bt_inspector/firmware/firmware_service.dart';
import 'package:bt_inspector/firmware/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';
import 'test_store.dart';

void main() {
  test('stores results and keeps them when offline', () async {
    final store = await openTestStore();
    addTearDown(store.close);
    final catalog = FakeCatalog([release('kz', 'az09', '1.2.0')]);
    final controller = FirmwareController(
      service: FirmwareService(createFirmwareProviders(catalog)),
      store: store,
    );
    await store.saveSeen(const [BtDevice(address: 'K', name: 'KZ-AZ09')]);

    await controller.setInstalledVersion('K', '1.0.0');
    expect(controller.statusFor('K'), FirmwareStatus.updateAvailable);
    expect(store.byAddress('K')!.latestVersion, '1.2.0');

    catalog.failWith = CatalogErrorKind.offline;
    final results = await controller.checkAll();

    expect(results.single.status, FirmwareStatus.offline);
    expect(store.byAddress('K')!.firmwareStatus, 'updateAvailable');
  });
}
