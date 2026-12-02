import 'dart:async';

import 'package:flutter/services.dart';

import 'bt_device.dart';
import 'device_details.dart';
import 'scan_result.dart';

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
  BluetoothApi({MethodChannel? channel, EventChannel? scanChannel})
    : _channel = channel ?? const MethodChannel(channelName),
      _scanChannel = scanChannel ?? const EventChannel(scanChannelName);

  static const channelName = 'de.artem.bt_inspector/bluetooth';
  static const scanChannelName = 'de.artem.bt_inspector/scan';

  final MethodChannel _channel;
  final EventChannel _scanChannel;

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

  /// BLE advertisements nearby (FR-09). The scan runs while the stream is listened to.
  Stream<BleScanResult> scan() => _scanChannel
      .receiveBroadcastStream()
      .map((event) => BleScanResult.fromMap(event as Map<Object?, Object?>))
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (error, stackTrace, sink) => sink.addError(
            error is PlatformException
                ? BluetoothApiException(error.code, error.message)
                : error,
            stackTrace,
          ),
        ),
      );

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
