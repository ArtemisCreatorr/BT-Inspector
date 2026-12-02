import 'package:bt_inspector/firmware/firmware_catalog.dart';
import 'package:bt_inspector/firmware/firmware_provider.dart';
import 'package:bt_inspector/firmware/firmware_service.dart';
import 'package:bt_inspector/firmware/providers/kz_firmware_provider.dart';
import 'package:bt_inspector/firmware/providers/providers.dart';
import 'package:bt_inspector/firmware/providers/xbox_controller_firmware_provider.dart';
import 'package:bt_inspector/firmware/providers/xiaomi_firmware_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_catalog.dart';

void main() {
  late FakeCatalog catalog;
  late FirmwareService service;

  setUp(() {
    catalog = FakeCatalog([
      release('microsoft', 'xbox-wireless-controller', '5.23.6.0'),
      release('xiaomi', 'mi-smart-band-8', '2.3.92'),
      release('xiaomi', '*', '1.0.0'),
      release('kz', 'az09', '1.10.0'),
    ]);
    service = FirmwareService(createFirmwareProviders(catalog));
  });

  group('model keys', () {
    test('Xbox controllers', () {
      final provider = XboxControllerFirmwareProvider(catalog);
      String key(String name) =>
          provider.modelKey(FirmwareTarget(address: 'a', name: name));
      expect(key('Xbox Wireless Controller'), 'xbox-wireless-controller');
      expect(
        key('Xbox Elite Wireless Controller Series 2'),
        'xbox-elite-controller-2',
      );
    });

    test('Xiaomi prefers the reported model and drops name suffixes', () {
      final provider = XiaomiFirmwareProvider(catalog);
      expect(
        provider.modelKey(
          const FirmwareTarget(address: 'a', name: 'Mi Smart Band 8 A1B2'),
        ),
        'mi-smart-band-8',
      );
      expect(
        provider.modelKey(
          const FirmwareTarget(
            address: 'a',
            name: 'Band',
            model: 'Redmi Watch 4',
          ),
        ),
        'redmi-watch-4',
      );
    });

    test('KZ removes the brand prefix', () {
      final provider = KzFirmwareProvider(catalog);
      expect(
        provider.modelKey(const FirmwareTarget(address: 'a', name: 'KZ-AZ09')),
        'az09',
      );
      expect(
        provider.modelKey(
          const FirmwareTarget(address: 'a', name: 'KZ AZ15 Pro'),
        ),
        'az15-pro',
      );
    });
  });

  test('reports an available update', () async {
    final result = await service.check(
      const FirmwareTarget(
        address: 'a',
        name: 'Xbox Wireless Controller',
        installedVersion: '5.17.3202.0',
      ),
    );
    expect(result.status, FirmwareStatus.updateAvailable);
    expect(result.latest?.version, '5.23.6.0');
    expect(result.manufacturer, 'Microsoft');
  });

  test('compares numerically: 1.9.0 is older than 1.10.0', () async {
    final result = await service.check(
      const FirmwareTarget(
        address: 'a',
        name: 'KZ-AZ09',
        installedVersion: '1.9.0',
      ),
    );
    expect(result.status, FirmwareStatus.updateAvailable);
  });

  test('reports up to date', () async {
    final result = await service.check(
      const FirmwareTarget(
        address: 'a',
        manufacturer: 'Xiaomi Inc.',
        name: 'Mi Smart Band 8',
        installedVersion: '2.3.92',
      ),
    );
    expect(result.status, FirmwareStatus.upToDate);
  });

  test('falls back to the manufacturer-wide entry', () async {
    final result = await service.check(
      const FirmwareTarget(
        address: 'a',
        name: 'Xiaomi Smart Band 99',
        installedVersion: '0.9',
      ),
    );
    expect(result.status, FirmwareStatus.updateAvailable);
    expect(result.latest?.version, '1.0.0');
  });

  test('marks unsupported and unknown manufacturers', () async {
    final unsupported = await service.check(
      const FirmwareTarget(address: 'a', name: 'Galaxy Buds2'),
    );
    expect(unsupported.status, FirmwareStatus.unsupportedManufacturer);
    expect(unsupported.manufacturer, 'Samsung');

    final unknown = await service.check(
      const FirmwareTarget(address: 'a', name: 'My speaker'),
    );
    expect(unknown.status, FirmwareStatus.unknownManufacturer);
    expect(catalog.requests, 0);
  });

  test('needs an installed version to compare', () async {
    final result = await service.check(
      const FirmwareTarget(address: 'a', name: 'KZ-AZ09'),
    );
    expect(result.status, FirmwareStatus.unknownInstalledVersion);
    expect(result.latest?.version, '1.10.0');
  });

  test('reports models the catalog does not know', () async {
    final result = await service.check(
      const FirmwareTarget(
        address: 'a',
        name: 'KZ XZ10',
        installedVersion: '1',
      ),
    );
    expect(result.status, FirmwareStatus.noCatalogEntry);
  });

  test('reports offline instead of failing (NFR-03)', () async {
    catalog.failWith = CatalogErrorKind.offline;
    final result = await service.check(
      const FirmwareTarget(
        address: 'a',
        name: 'Xbox Wireless Controller',
        installedVersion: '1.0',
      ),
    );
    expect(result.status, FirmwareStatus.offline);
  });

  test('lists the supported manufacturers', () {
    expect(service.supportedManufacturers, ['KZ', 'Microsoft', 'Xiaomi']);
  });
}
