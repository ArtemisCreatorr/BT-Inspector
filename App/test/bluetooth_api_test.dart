import 'package:bt_inspector/bluetooth/bluetooth_api.dart';
import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(BluetoothApi.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final api = BluetoothApi();

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('parses paired devices from the native module', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getPairedDevices');
      return [
        {
          'address': 'AA:BB:CC:DD:EE:FF',
          'name': 'Xbox Wireless Controller',
          'alias': null,
          'type': 'le',
          'category': 'gamepad',
          'connected': true,
          'batteryLevel': 80,
          'uuids': ['00001812-0000-1000-8000-00805f9b34fb'],
        },
      ];
    });

    final devices = await api.getPairedDevices();

    expect(devices, hasLength(1));
    final device = devices.single;
    expect(device.displayName, 'Xbox Wireless Controller');
    expect(device.type, BtDeviceType.le);
    expect(device.category, DeviceCategory.gamepad);
    expect(device.connected, isTrue);
    expect(device.batteryLevel, 80);
    expect(device.uuids, hasLength(1));
  });

  test('parses device details and passes address and timeout', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getDeviceDetails');
      expect(call.arguments, {'address': 'AA:BB', 'timeoutMs': 5000});
      return {
        'batteryLevel': 55,
        'manufacturer': 'Microsoft',
        'firmwareRevision': '5.17.3202.0',
      };
    });

    final details = await api.getDeviceDetails(
      'AA:BB',
      timeout: const Duration(seconds: 5),
    );

    expect(details.batteryLevel, 55);
    expect(details.manufacturer, 'Microsoft');
    expect(details.installedVersion, '5.17.3202.0');
    expect(details.model, isNull);
  });

  test('maps platform errors to BluetoothApiException', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'disabled', message: 'off');
    });

    expect(
      api.getPairedDevices(),
      throwsA(
        isA<BluetoothApiException>().having((e) => e.code, 'code', 'disabled'),
      ),
    );
  });
}
