import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../notifications/notification_service.dart';
import '../permissions/permission_service.dart';
import '../settings/settings_controller.dart';
import 'devices/device_detail_screen.dart';
import 'devices/devices_screen.dart';
import 'history/history_screen.dart';
import 'scan/scan_screen.dart';

/// Bottom navigation between the paired devices, the BLE scan and the history.
/// Also opens the device of a tapped notification and asks once for the
/// notification permission.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    final notifications = context.read<NotificationService>();
    _taps = notifications.taps.listen(_openDevice);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final launchAddress = notifications.takeLaunchPayload();
      if (launchAddress != null) {
        _openDevice(launchAddress);
      } else {
        _askForNotificationsOnce();
      }
    });
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  void _openDevice(String address) {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeviceDetailScreen(address: address),
      ),
    );
  }

  /// NFR-02: explains the notification permission before Android asks for it.
  Future<void> _askForNotificationsOnce() async {
    final settings = context.read<SettingsController>();
    final permissions = context.read<PermissionService>();
    if (settings.notificationPromptShown) return;
    if (await permissions.notificationStatus() == PermissionResult.granted) {
      return;
    }
    if (!mounted) return;
    await settings.markNotificationPromptShown();
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    final allow = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.notifications_outlined),
        title: Text(l10n.notificationsTitle),
        content: Text(
          '${l10n.notificationsExplanation}\n\n'
          '${l10n.notificationsDeniedConsequence}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.allowNotifications),
          ),
        ],
      ),
    );
    if (allow ?? false) await permissions.requestNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DevicesScreen(), ScanScreen(), HistoryScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.bluetooth),
            selectedIcon: const Icon(Icons.bluetooth_connected),
            label: l10n.devicesTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.radar),
            label: l10n.scanTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: l10n.historyTitle,
          ),
        ],
      ),
    );
  }
}
