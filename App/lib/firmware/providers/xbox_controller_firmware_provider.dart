import '../firmware_provider.dart';

/// Microsoft Xbox controllers. They report their firmware over BLE (Device Information
/// Service), e.g. "5.17.3202.0".
class XboxControllerFirmwareProvider extends CatalogFirmwareProvider {
  const XboxControllerFirmwareProvider(super.catalog);

  @override
  String get id => 'microsoft';

  @override
  String get manufacturerName => 'Microsoft';

  @override
  bool supports(FirmwareTarget target) =>
      super.supports(target) && target.searchText.contains('controller');

  @override
  String modelKey(FirmwareTarget target) {
    final text = target.searchText;
    if (text.contains('elite')) return 'xbox-elite-controller-2';
    if (text.contains('adaptive')) return 'xbox-adaptive-controller';
    return 'xbox-wireless-controller';
  }
}
