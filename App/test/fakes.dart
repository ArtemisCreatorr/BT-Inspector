import 'dart:async';

import 'package:bt_inspector/bluetooth/bluetooth_api.dart';
import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/bluetooth/device_details.dart';
import 'package:bt_inspector/bluetooth/scan_result.dart';
import 'package:bt_inspector/permissions/permission_service.dart';

class FakeBluetoothApi implements BluetoothApi {
  AdapterState adapter = const AdapterState(available: true, enabled: true);
  List<BtDevice> devices = [];
  Map<String, DeviceDetails> details = {};
  int pairedCalls = 0;

  @override
  Future<AdapterState> getAdapterState() async => adapter;

  @override
  Future<List<BtDevice>> getPairedDevices() async {
    pairedCalls++;
    return devices;
  }

  @override
  Future<DeviceDetails> getDeviceDetails(
    String address, {
    Duration timeout = const Duration(seconds: 12),
  }) async => details[address] ?? const DeviceDetails(gattError: 'timeout');

  /// Controls the fake scan stream.
  StreamController<BleScanResult> scanEvents = StreamController.broadcast();

  @override
  Stream<BleScanResult> scan() => scanEvents.stream;

  @override
  Future<void> openBluetoothSettings() async {}
}

class FakePermissionService implements PermissionService {
  FakePermissionService([this.result = PermissionResult.granted]);

  PermissionResult result;
  PermissionResult afterRequest = PermissionResult.granted;

  @override
  Future<PermissionResult> bluetoothStatus() async => result;

  @override
  Future<PermissionResult> requestBluetooth() async => result = afterRequest;

  PermissionResult notifications = PermissionResult.granted;

  @override
  Future<PermissionResult> notificationStatus() async => notifications;

  @override
  Future<PermissionResult> requestNotifications() async => notifications;

  @override
  Future<bool> openSettings() async => true;
}
