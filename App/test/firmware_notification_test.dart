import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/firmware/firmware_controller.dart';
import 'package:bt_inspector/firmware/firmware_service.dart';
import 'package:bt_inspector/firmware/providers/providers.dart';
import 'package:bt_inspector/notifications/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';
import 'test_store.dart';

class RecordingNotifier implements FirmwareNotifier {
  final List<String> notified = [];

  @override
  Future<void> notifyFirmwareUpdate({
    required String address,
    required String deviceName,
    required String latestVersion,
    String? installedVersion,
  }) async => notified.add('$deviceName $installedVersion -> $latestVersion');
}

void main() {
  test('notifies once per new firmware version (FR-04)', () async {
    final store = await openTestStore();
    addTearDown(store.close);
    final catalog = FakeCatalog([
      release('microsoft', 'xbox-wireless-controller', '5.20.0'),
    ]);
    final notifier = RecordingNotifier();
    final controller = FirmwareController(
      service: FirmwareService(createFirmwareProviders(catalog)),
      store: store,
      notifier: notifier,
    );
    await store.saveSeen(const [
      BtDevice(address: 'X', name: 'Xbox Wireless Controller'),
    ]);
    await store.saveDetails('X', firmwareVersion: '5.17.0');

    await controller.checkAll();
    await controller.checkAll();
    expect(notifier.notified, ['Xbox Wireless Controller 5.17.0 -> 5.20.0']);
    expect(store.byAddress('X')!.notifiedVersion, '5.20.0');

    catalog.releases[0] = release(
      'microsoft',
      'xbox-wireless-controller',
      '5.21.0',
    );
    await controller.checkAll();
    expect(notifier.notified, hasLength(2));
  });

  test('does not notify when the device is up to date', () async {
    final store = await openTestStore();
    addTearDown(store.close);
    final notifier = RecordingNotifier();
    final controller = FirmwareController(
      service: FirmwareService(
        createFirmwareProviders(FakeCatalog([release('kz', 'az09', '1.0')])),
      ),
      store: store,
      notifier: notifier,
    );
    await store.saveSeen(const [BtDevice(address: 'K', name: 'KZ-AZ09')]);
    await store.saveDetails('K', firmwareVersion: '1.0');

    await controller.checkAll();

    expect(notifier.notified, isEmpty);
  });
}
