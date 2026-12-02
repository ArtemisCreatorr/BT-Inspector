import 'package:flutter/services.dart';

import 'bt_device.dart';
import 'device_details.dart';

/// State of the phone's Bluetooth adapter.
class AdapterState {
  const AdapterState({required this.available, required this.enabled});

  final bool available;
  final bool enabled;
}

/// Error raised by the native Bluetooth module.
class BluetoothApiException implements Exception {
  const BluetoothApiException(this.code, [this.message]);

  /// One of `unavailable`, `disabled`, `permission_denied`, `invalid_address`, `error`.
  final String code;
  final String? message;

  @override
  String toString() => 'BluetoothApiException($code, $message)';
}

/// Dart side of the self-written Kotlin Bluetooth module (see `BluetoothModule.kt`).
///
/// All methods are asynchronous; the native side does the work off the UI thread.
class BluetoothApi {
  BluetoothApi({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'de.artem.bt_inspector/bluetooth';

  final MethodChannel _channel;

  Future<AdapterState> getAdapterState() async {
    final map = await _invoke<Map<Object?, Object?>>('getAdapterState');
    return AdapterState(
      available: map?['available'] as bool? ?? false,
      enabled: map?['enabled'] as bool? ?? false,
    );
  }

  Future<List<BtDevice>> getPairedDevices() async {
    final list = await _invoke<List<Object?>>('getPairedDevices') ?? const [];
    return list
        .cast<Map<Object?, Object?>>()
        .map(BtDevice.fromMap)
        .toList(growable: false);
  }

  /// Connects to the device over BLE and reads battery and device information.
  Future<DeviceDetails> getDeviceDetails(
    String address, {
    Duration timeout = const Duration(seconds: 12),
  }) async {
    final map = await _invoke<Map<Object?, Object?>>('getDeviceDetails', {
      'address': address,
      'timeoutMs': timeout.inMilliseconds,
    });
    return DeviceDetails.fromMap(map ?? const {});
  }

  Future<void> openBluetoothSettings() =>
      _invoke<void>('openBluetoothSettings');

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (e) {
      throw BluetoothApiException(e.code, e.message);
    } on MissingPluginException {
      throw const BluetoothApiException('unavailable', 'No native module');
    }
  }
}
