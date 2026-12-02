import 'package:flutter/foundation.dart';

import '../bluetooth/bluetooth_api.dart';
import '../bluetooth/bt_device.dart';
import '../bluetooth/device_details.dart';
import '../bluetooth/manufacturer_resolver.dart';
import '../permissions/permission_service.dart';

enum DevicesStatus {
  initial,
  loading,
  ready,
  permissionDenied,
  bluetoothOff,
  unavailable,
  error,
}

/// Holds the list of paired devices and the details read from them.
class DevicesController extends ChangeNotifier {
  DevicesController({
    required this._api,
    required this._permissions,
    this._resolver = const ManufacturerResolver(),
  });

  final BluetoothApi _api;
  final PermissionService _permissions;
  final ManufacturerResolver _resolver;

  DevicesStatus _status = DevicesStatus.initial;
  PermissionResult _permission = PermissionResult.denied;
  List<BtDevice> _devices = const [];
  String? _errorMessage;
  bool _refreshing = false;

  final Map<String, DeviceDetails> _details = {};
  final Set<String> _loadingDetails = {};

  DevicesStatus get status => _status;
  PermissionResult get permission => _permission;
  List<BtDevice> get devices => _devices;
  String? get errorMessage => _errorMessage;
  bool get isRefreshing => _refreshing;

  DeviceDetails? detailsFor(String address) => _details[address];
  bool isLoadingDetails(String address) => _loadingDetails.contains(address);

  BtDevice? deviceFor(String address) {
    for (final device in _devices) {
      if (device.address == address) return device;
    }
    return null;
  }

  ManufacturerInfo? manufacturerFor(String address) {
    final details = _details[address];
    return _resolver.resolve(
      reported: details?.manufacturer,
      name: deviceFor(address)?.name,
    );
  }

  /// Checks the permission and, if granted, loads the devices.
  Future<void> init() async {
    _permission = await _permissions.bluetoothStatus();
    if (_permission == PermissionResult.granted) {
      await refresh();
    } else {
      _setStatus(DevicesStatus.permissionDenied);
    }
  }

  Future<void> requestPermission() async {
    _permission = await _permissions.requestBluetooth();
    if (_permission == PermissionResult.granted) {
      await refresh();
    } else {
      _setStatus(DevicesStatus.permissionDenied);
    }
  }

  Future<void> openAppSettings() => _permissions.openSettings();

  Future<void> openBluetoothSettings() => _api.openBluetoothSettings();

  /// Reloads the paired devices. A full loading state is only shown on the first load;
  /// later refreshes keep the current list visible.
  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    if (_devices.isEmpty) _status = DevicesStatus.loading;
    notifyListeners();

    try {
      _permission = await _permissions.bluetoothStatus();
      if (_permission != PermissionResult.granted) {
        _devices = const [];
        _status = DevicesStatus.permissionDenied;
        return;
      }
      final adapter = await _api.getAdapterState();
      if (!adapter.available) {
        _devices = const [];
        _status = DevicesStatus.unavailable;
        return;
      }
      if (!adapter.enabled) {
        _devices = const [];
        _status = DevicesStatus.bluetoothOff;
        return;
      }
      final devices = await _api.getPairedDevices();
      _devices = _sorted(devices);
      _status = DevicesStatus.ready;
      _errorMessage = null;
    } on BluetoothApiException catch (e) {
      _status = switch (e.code) {
        'disabled' => DevicesStatus.bluetoothOff,
        'unavailable' => DevicesStatus.unavailable,
        'permission_denied' => DevicesStatus.permissionDenied,
        _ => DevicesStatus.error,
      };
      _errorMessage = e.message ?? e.code;
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  /// Reads battery and device information from a device.
  Future<DeviceDetails?> loadDetails(String address) async {
    if (_loadingDetails.contains(address)) return _details[address];
    _loadingDetails.add(address);
    notifyListeners();
    try {
      final details = await _api.getDeviceDetails(address);
      _details[address] = details;
      return details;
    } on BluetoothApiException catch (e) {
      _details[address] = DeviceDetails(gattError: e.code);
      return null;
    } finally {
      _loadingDetails.remove(address);
      notifyListeners();
    }
  }

  List<BtDevice> _sorted(List<BtDevice> devices) {
    final list = [...devices];
    list.sort((a, b) {
      if (a.connected != b.connected) return a.connected ? -1 : 1;
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });
    return list;
  }

  void _setStatus(DevicesStatus status) {
    _status = status;
    notifyListeners();
  }
}
