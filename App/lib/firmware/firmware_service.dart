import '../bluetooth/manufacturer_resolver.dart';
import 'firmware_catalog.dart';
import 'firmware_provider.dart';
import 'version_comparator.dart';

enum FirmwareStatus {
  upToDate,
  updateAvailable,

  /// The manufacturer is known but no provider supports it.
  unsupportedManufacturer,

  /// The manufacturer could not be determined.
  unknownManufacturer,

  /// Supported, but the device does not report its installed version.
  unknownInstalledVersion,

  /// Supported, but the catalog has no entry for this model.
  noCatalogEntry,

  /// No internet connection (NFR-03).
  offline,
  notConfigured,
  error,
}

class FirmwareCheckResult {
  const FirmwareCheckResult({
    required this.status,
    required this.checkedAt,
    this.manufacturer,
    this.installedVersion,
    this.latest,
    this.message,
  });

  final FirmwareStatus status;
  final DateTime checkedAt;
  final String? manufacturer;
  final String? installedVersion;
  final FirmwareRelease? latest;
  final String? message;

  bool get updateAvailable => status == FirmwareStatus.updateAvailable;
}

/// FR-03: finds the provider for a device and compares installed and latest version.
class FirmwareService {
  FirmwareService(
    this._providers, {
    this._resolver = const ManufacturerResolver(),
  });

  final List<FirmwareProvider> _providers;
  final ManufacturerResolver _resolver;

  List<String> get supportedManufacturers =>
      _providers.map((p) => p.manufacturerName).toSet().toList()..sort();

  FirmwareProvider? providerFor(FirmwareTarget target) {
    final resolved = _withManufacturer(target);
    for (final provider in _providers) {
      if (provider.supports(resolved)) return provider;
    }
    return null;
  }

  Future<FirmwareCheckResult> check(FirmwareTarget target) async {
    final now = DateTime.now();
    final resolved = _withManufacturer(target);
    final installed = _nonEmpty(resolved.installedVersion);

    FirmwareCheckResult result(
      FirmwareStatus status, {
      FirmwareRelease? latest,
      String? message,
    }) => FirmwareCheckResult(
      status: status,
      checkedAt: now,
      manufacturer: resolved.manufacturer,
      installedVersion: installed,
      latest: latest,
      message: message,
    );

    final provider = providerFor(resolved);
    if (provider == null) {
      return result(
        resolved.manufacturer == null
            ? FirmwareStatus.unknownManufacturer
            : FirmwareStatus.unsupportedManufacturer,
      );
    }

    final FirmwareRelease? latest;
    try {
      latest = await provider.latestRelease(resolved);
    } on FirmwareCatalogException catch (e) {
      return result(switch (e.kind) {
        CatalogErrorKind.offline => FirmwareStatus.offline,
        CatalogErrorKind.notConfigured => FirmwareStatus.notConfigured,
        CatalogErrorKind.server => FirmwareStatus.error,
      }, message: e.message);
    }

    if (latest == null) return result(FirmwareStatus.noCatalogEntry);
    if (installed == null) {
      return result(FirmwareStatus.unknownInstalledVersion, latest: latest);
    }
    final comparison = VersionComparator.compare(latest.version, installed);
    if (comparison == null) {
      return result(
        FirmwareStatus.error,
        latest: latest,
        message: 'Cannot compare "$installed" with "${latest.version}"',
      );
    }
    return result(
      comparison > 0 ? FirmwareStatus.updateAvailable : FirmwareStatus.upToDate,
      latest: latest,
    );
  }

  FirmwareTarget _withManufacturer(FirmwareTarget target) {
    final manufacturer = _resolver.resolve(
      reported: target.manufacturer,
      name: target.name,
    );
    return FirmwareTarget(
      address: target.address,
      name: target.name,
      manufacturer: manufacturer?.name,
      model: target.model,
      installedVersion: target.installedVersion,
    );
  }

  static String? _nonEmpty(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();
}
