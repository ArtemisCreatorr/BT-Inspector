import 'dart:async';

import 'package:flutter/foundation.dart';

import '../bluetooth/bluetooth_api.dart';
import '../bluetooth/scan_result.dart';
import '../permissions/permission_service.dart';

/// FR-09: scans for BLE devices nearby and keeps the latest advertisement per device.
///
/// A scan stops by itself after [duration] to save battery; Android also limits how
/// often an app may start scans.
class ScanController extends ChangeNotifier {
  ScanController({
    required this._api,
    required this._permissions,
    this.duration = const Duration(seconds: 30),
  });

  final BluetoothApi _api;
  final PermissionService _permissions;
  final Duration duration;

  final Map<String, BleScanResult> _results = {};
  final StreamController<BleScanResult> _updates = StreamController.broadcast();
  StreamSubscription<BleScanResult>? _subscription;
  Timer? _timer;
  String? _error;
  bool _disposed = false;

  bool get isScanning => _subscription != null;

  /// Error code of the last scan, e.g. `disabled` or `permission_denied`.
  String? get error => _error;

  /// All devices found, strongest signal first.
  List<BleScanResult> get results =>
      _results.values.toList()..sort((a, b) => b.rssi.compareTo(a.rssi));

  BleScanResult? resultFor(String address) => _results[address];

  /// Every advertisement as it arrives, e.g. for the signal meter (FR-10).
  Stream<BleScanResult> get updates => _updates.stream;

  /// Starts a scan. With [untilStopped] the scan runs until [stop] is called, e.g. while
  /// the "Find my device" screen is open.
  Future<void> start({bool clear = true, bool untilStopped = false}) async {
    if (isScanning) {
      if (untilStopped) {
        _timer?.cancel();
        _timer = null;
      }
      return;
    }
    var permission = await _permissions.bluetoothStatus();
    if (permission != PermissionResult.granted) {
      permission = await _permissions.requestBluetooth();
    }
    if (permission != PermissionResult.granted) {
      _error = 'permission_denied';
      _notify();
      return;
    }

    if (clear) _results.clear();
    _error = null;
    _subscription = _api.scan().listen(
      (result) {
        _results[result.address] = result;
        _updates.add(result);
        _notify();
      },
      onError: (Object e) {
        _error = e is BluetoothApiException ? e.code : '$e';
        stop();
      },
      onDone: stop,
    );
    if (!untilStopped) _timer = Timer(duration, stop);
    _notify();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    final subscription = _subscription;
    _subscription = null;
    subscription?.cancel();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    stop();
    _disposed = true;
    _updates.close();
    super.dispose();
  }
}
