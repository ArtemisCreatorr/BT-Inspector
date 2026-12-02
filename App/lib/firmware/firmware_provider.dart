import 'firmware_catalog.dart';

/// What a provider needs to know about a device to find its firmware.
class FirmwareTarget {
  const FirmwareTarget({
    required this.address,
    this.name,
    this.manufacturer,
    this.model,
    this.installedVersion,
  });

  final String address;
  final String? name;

  /// Canonical manufacturer name, e.g. "Xiaomi".
  final String? manufacturer;
  final String? model;
  final String? installedVersion;

  /// Name and model in lower case, for simple pattern checks.
  String get searchText => '${name ?? ''} ${model ?? ''}'.toLowerCase();
}

/// NFR-04, strategy pattern: one provider per supported manufacturer.
///
/// To support a new manufacturer, add a new subclass and register it in
/// `providers/providers.dart`; nothing else has to change.
abstract class FirmwareProvider {
  const FirmwareProvider();

  /// Id used in the catalog, e.g. `xiaomi`.
  String get id;

  /// Display name, e.g. "Xiaomi".
  String get manufacturerName;

  /// Whether this provider is responsible for the device.
  bool supports(FirmwareTarget target) =>
      target.manufacturer?.toLowerCase() == manufacturerName.toLowerCase();

  /// The model key under which the catalog lists the device, e.g. `mi-smart-band-8`.
  String modelKey(FirmwareTarget target);

  /// The latest release for the device, or null if the catalog does not list it.
  Future<FirmwareRelease?> latestRelease(FirmwareTarget target);
}

/// Base class for providers whose versions come from a [FirmwareCatalog]. Looks for an
/// entry with the exact model key first and falls back to a manufacturer-wide `*` entry.
abstract class CatalogFirmwareProvider extends FirmwareProvider {
  const CatalogFirmwareProvider(this.catalog);

  final FirmwareCatalog catalog;

  @override
  Future<FirmwareRelease?> latestRelease(FirmwareTarget target) async {
    final releases = await catalog.releasesFor(id);
    final key = modelKey(target);
    FirmwareRelease? fallback;
    for (final release in releases) {
      if (release.model == key) return release;
      if (release.model == '*') fallback = release;
    }
    return fallback;
  }

  /// "Mi Smart Band 8" -> "mi-smart-band-8".
  static String slug(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}
