import 'package:flutter/foundation.dart';

import '../notifications/notification_service.dart';
import '../storage/device_store.dart';
import '../storage/stored_device.dart';
import 'firmware_provider.dart';
import 'firmware_service.dart';

/// Runs firmware checks for stored devices and keeps their results.
///
/// The check runs once on app start for all stored devices, and manually from the detail
/// and history screens.
class FirmwareController extends ChangeNotifier {
  FirmwareController({
    required this._service,
    required this._store,
    this._notifier,
  });

  final FirmwareService _service;
  final DeviceStore _store;

  /// FR-04: informs the user about new firmware for a stored device.
  final FirmwareNotifier? _notifier;

  final Map<String, FirmwareCheckResult> _results = {};
  final Set<String> _checking = {};
  bool _checkingAll = false;

  /// Statuses that describe the device, not a temporary problem; only those are stored.
  static const _persistentStatuses = {
    FirmwareStatus.upToDate,
    FirmwareStatus.updateAvailable,
    FirmwareStatus.unsupportedManufacturer,
    FirmwareStatus.unknownManufacturer,
    FirmwareStatus.unknownInstalledVersion,
    FirmwareStatus.noCatalogEntry,
  };

  FirmwareCheckResult? resultFor(String address) => _results[address];
  bool isChecking(String address) => _checking.contains(address);
  bool get isCheckingAll => _checkingAll;
  List<String> get supportedManufacturers => _service.supportedManufacturers;

  /// Status of the latest check in this session, or the stored one from an earlier session.
  FirmwareStatus? statusFor(String address) {
    final result = _results[address];
    if (result != null) return result.status;
    final stored = _store.byAddress(address)?.firmwareStatus;
    for (final status in FirmwareStatus.values) {
      if (status.name == stored) return status;
    }
    return null;
  }

  Future<FirmwareCheckResult?> check(String address) async {
    final device = _store.byAddress(address);
    if (device == null || _checking.contains(address)) return null;
    _checking.add(address);
    notifyListeners();
    try {
      return await _checkDevice(device);
    } finally {
      _checking.remove(address);
      notifyListeners();
    }
  }

  /// Checks all stored devices. Returns the results, e.g. to tell the user that the
  /// check was not possible offline.
  Future<List<FirmwareCheckResult>> checkAll() async {
    if (_checkingAll) return const [];
    _checkingAll = true;
    notifyListeners();
    try {
      final results = <FirmwareCheckResult>[];
      for (final device in _store.devices) {
        results.add(await _checkDevice(device));
      }
      return results;
    } finally {
      _checkingAll = false;
      notifyListeners();
    }
  }

  /// For devices that do not report their firmware (e.g. classic earphones), the user can
  /// enter the installed version, e.g. from the manufacturer's companion app.
  Future<FirmwareCheckResult?> setInstalledVersion(
    String address,
    String version,
  ) async {
    await _store.saveDetails(address, firmwareVersion: version);
    return check(address);
  }

  Future<FirmwareCheckResult> _checkDevice(StoredDevice device) async {
    final result = await _service.check(
      FirmwareTarget(
        address: device.address,
        name: device.name,
        manufacturer: device.manufacturer,
        model: device.model,
        installedVersion: device.firmwareVersion,
      ),
    );
    _results[device.address] = result;
    if (_persistentStatuses.contains(result.status)) {
      await _store.saveFirmwareCheck(
        device.address,
        status: result.status.name,
        latestVersion: result.latest?.version,
        checkedAt: result.checkedAt,
      );
    }
    await _notifyIfNew(device, result);
    notifyListeners();
    return result;
  }

  /// Notifies once per new version; a later, even newer version notifies again.
  Future<void> _notifyIfNew(
    StoredDevice device,
    FirmwareCheckResult result,
  ) async {
    final latest = result.latest?.version;
    final notifier = _notifier;
    if (!result.updateAvailable || latest == null || notifier == null) return;
    if (device.notifiedVersion == latest) return;
    try {
      await notifier.notifyFirmwareUpdate(
        address: device.address,
        deviceName: device.displayName,
        latestVersion: latest,
        installedVersion: result.installedVersion,
      );
      await _store.saveNotifiedVersion(device.address, latest);
    } on Exception catch (e) {
      debugPrint('Could not show notification: $e');
    }
  }
}
