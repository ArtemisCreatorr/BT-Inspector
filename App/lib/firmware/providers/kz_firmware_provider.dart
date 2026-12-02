import '../firmware_provider.dart';

/// KZ Acoustics earphones and Bluetooth modules (e.g. "KZ-AZ09", "KZ AZ15").
/// They are classic Bluetooth devices, so the installed version is usually entered by hand.
class KzFirmwareProvider extends CatalogFirmwareProvider {
  const KzFirmwareProvider(super.catalog);

  @override
  String get id => 'kz';

  @override
  String get manufacturerName => 'KZ';

  /// "KZ-AZ09 Pro" -> "az09-pro".
  @override
  String modelKey(FirmwareTarget target) {
    final source = target.model ?? target.name ?? '';
    final withoutBrand = source.replaceFirst(
      RegExp(r'^\s*kz[\s_-]*', caseSensitive: false),
      '',
    );
    return CatalogFirmwareProvider.slug(withoutBrand);
  }
}
