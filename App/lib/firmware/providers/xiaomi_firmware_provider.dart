import '../firmware_provider.dart';

/// Xiaomi wearables (Smart Band, Redmi Watch, ...).
class XiaomiFirmwareProvider extends CatalogFirmwareProvider {
  const XiaomiFirmwareProvider(super.catalog);

  @override
  String get id => 'xiaomi';

  @override
  String get manufacturerName => 'Xiaomi';

  /// Prefers the model reported by the device; the advertised name often carries a
  /// suffix such as "Mi Smart Band 8 A1B2".
  @override
  String modelKey(FirmwareTarget target) {
    final model = target.model;
    if (model != null && model.trim().isNotEmpty) {
      return CatalogFirmwareProvider.slug(model);
    }
    final name = (target.name ?? '').replaceAll(
      RegExp(r'\s+[0-9A-F]{4}$', caseSensitive: false),
      '',
    );
    return CatalogFirmwareProvider.slug(name);
  }
}
