import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'bluetooth/bluetooth_api.dart';
import 'devices/devices_controller.dart';
import 'l10n/generated/app_localizations.dart';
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
  });

  final SettingsController settings;
  final DeviceStore store;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider(
          create: (_) => DevicesController(
            api: BluetoothApi(),
            permissions: const PermissionService(),
            store: store,
          )..init(),
        ),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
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
