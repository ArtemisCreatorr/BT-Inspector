import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'devices/devices_controller.dart';
import 'devices/scan_controller.dart';
import 'firmware/firmware_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'notifications/notification_service.dart';
import 'permissions/permission_service.dart';
import 'settings/settings_controller.dart';
import 'storage/device_store.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

class BtInspectorApp extends StatelessWidget {
  const BtInspectorApp({
    super.key,
    required this.settings,
    required this.store,
    required this.devices,
    required this.scan,
    required this.firmware,
    required this.notifications,
    required this.permissions,
  });

  final SettingsController settings;
  final DeviceStore store;
  final DevicesController devices;
  final ScanController scan;
  final FirmwareController firmware;
  final NotificationService notifications;
  final PermissionService permissions;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider.value(value: devices),
        ChangeNotifierProvider.value(value: scan),
        ChangeNotifierProvider.value(value: firmware),
        Provider.value(value: notifications),
        Provider.value(value: permissions),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: settings.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const _RefreshOnResume(child: HomeScreen()),
        ),
      ),
    );
  }
}

/// Reloads the device list when the user returns to the app, e.g. after turning on
/// Bluetooth or granting the permission in the system settings.
class _RefreshOnResume extends StatefulWidget {
  const _RefreshOnResume({required this.child});

  final Widget child;

  @override
  State<_RefreshOnResume> createState() => _RefreshOnResumeState();
}

class _RefreshOnResumeState extends State<_RefreshOnResume> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onResume: () => context.read<DevicesController>().refresh(),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
