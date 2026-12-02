import 'package:bt_inspector/bluetooth/manufacturer_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const resolver = ManufacturerResolver();

  test('prefers the value reported by the device', () {
    expect(
      resolver.resolve(reported: 'Microsoft Corporation', name: 'Something'),
      const ManufacturerInfo('Microsoft', ManufacturerSource.device),
    );
    expect(
      resolver.resolve(reported: 'Acme GmbH', name: 'Xbox'),
      const ManufacturerInfo('Acme GmbH', ManufacturerSource.device),
    );
  });

  test('derives the manufacturer from known device names', () {
    final cases = {
      'Xbox Wireless Controller': 'Microsoft',
      'Mi Smart Band 8': 'Xiaomi',
      'Redmi Watch 3 Active': 'Xiaomi',
      'Xiaomi Smart Band 9': 'Xiaomi',
      'KZ-AZ09': 'KZ',
      'KZ AZ15 Pro': 'KZ',
      'Wireless Controller': 'Sony',
      'WH-1000XM4': 'Sony',
      'Galaxy Buds2 Pro': 'Samsung',
      'AirPods Pro': 'Apple',
    };
    cases.forEach((name, expected) {
      expect(
        resolver.resolve(name: name),
        ManufacturerInfo(expected, ManufacturerSource.name),
        reason: name,
      );
    });
  });

  test('returns null when nothing is known', () {
    expect(resolver.resolve(name: 'My speaker'), isNull);
    expect(resolver.resolve(reported: '  ', name: null), isNull);
  });
}
