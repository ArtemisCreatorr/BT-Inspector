import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'bluetooth/bluetooth_api.dart';
import 'config.dart';
import 'devices/devices_controller.dart';
import 'devices/scan_controller.dart';
import 'firmware/firmware_controller.dart';
import 'firmware/firmware_service.dart';
import 'firmware/providers/providers.dart';
import 'firmware/supabase_firmware_catalog.dart';
import 'notifications/low_battery_monitor.dart';
import 'notifications/notification_service.dart';
import 'permissions/permission_service.dart';
import 'settings/settings_controller.dart';
import 'storage/device_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsController(prefs);
  final store = await DeviceStore.open();
  final notifications = NotificationService(
    localizations: () => NotificationService.localizationsFor(settings.locale),
  );
  await notifications.init();
  const permissions = PermissionService();
  final api = BluetoothApi();
  final devices = DevicesController(
    api: api,
    permissions: permissions,
    store: store,
    batteryListener: LowBatteryMonitor(
      notifier: notifications,
      settings: settings,
      prefs: prefs,
    ),
  );
  final catalog = SupabaseFirmwareCatalog(
    baseUrl: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
  final firmware = FirmwareController(
    service: FirmwareService(createFirmwareProviders(catalog)),
    store: store,
    notifier: notifications,
  );

  runApp(
    BtInspectorApp(
      settings: settings,
      store: store,
      devices: devices,
      scan: ScanController(api: api, permissions: permissions),
      firmware: firmware,
      notifications: notifications,
      permissions: permissions,
    ),
  );

  // Load the paired devices, then check the stored devices for new firmware once per start.
  await devices.init();
  await firmware.checkAll();
}
