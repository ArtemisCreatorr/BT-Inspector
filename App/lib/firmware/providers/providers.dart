import '../firmware_catalog.dart';
import '../firmware_provider.dart';
import 'kz_firmware_provider.dart';
import 'xbox_controller_firmware_provider.dart';
import 'xiaomi_firmware_provider.dart';

/// All supported manufacturers. A new manufacturer = a new [FirmwareProvider] class + one
/// entry here.
List<FirmwareProvider> createFirmwareProviders(FirmwareCatalog catalog) => [
  XiaomiFirmwareProvider(catalog),
  KzFirmwareProvider(catalog),
  XboxControllerFirmwareProvider(catalog),
];
