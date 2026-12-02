import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../devices/devices_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../permissions/permission_service.dart';
import '../settings/settings_screen.dart';
import '../widgets/status_view.dart';
import 'device_detail_screen.dart';
import 'device_tile.dart';

/// FR-01: paired devices, connected ones marked and listed first.
class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<DevicesController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.devicesTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: controller.isRefreshing ? null : controller.refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
        bottom: controller.isRefreshing && controller.devices.isNotEmpty
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: _DevicesBody(controller: controller),
    );
  }
}

class _DevicesBody extends StatelessWidget {
  const _DevicesBody({required this.controller});

  final DevicesController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    switch (controller.status) {
      case DevicesStatus.initial:
      case DevicesStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case DevicesStatus.permissionDenied:
        return PermissionExplanation(controller: controller);
      case DevicesStatus.bluetoothOff:
        return StatusView(
          icon: Icons.bluetooth_disabled,
          title: l10n.bluetoothOff,
          message: l10n.bluetoothOffHint,
          actions: [
            FilledButton(
              onPressed: controller.openBluetoothSettings,
              child: Text(l10n.openBluetoothSettings),
            ),
            OutlinedButton(
              onPressed: controller.refresh,
              child: Text(l10n.retry),
            ),
          ],
        );
      case DevicesStatus.unavailable:
        return StatusView(
          icon: Icons.bluetooth_disabled,
          title: l10n.bluetoothUnavailable,
        );
      case DevicesStatus.error:
        return StatusView(
          icon: Icons.error_outline,
          title: l10n.errorLoadingDevices(controller.errorMessage ?? ''),
          actions: [
            FilledButton(
              onPressed: controller.refresh,
              child: Text(l10n.retry),
            ),
          ],
        );
      case DevicesStatus.ready:
        if (controller.devices.isEmpty) {
          return StatusView(
            icon: Icons.bluetooth_searching,
            title: l10n.noPairedDevices,
            actions: [
              FilledButton(
                onPressed: controller.openBluetoothSettings,
                child: Text(l10n.openBluetoothSettings),
              ),
            ],
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: controller.devices.length,
            itemBuilder: (context, index) {
              final device = controller.devices[index];
              return DeviceTile(
                device: device,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DeviceDetailScreen(address: device.address),
                  ),
                ),
              );
            },
          ),
        );
    }
  }
}

/// NFR-02: explains why the permission is needed and what happens without it.
class PermissionExplanation extends StatelessWidget {
  const PermissionExplanation({super.key, required this.controller});

  final DevicesController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final permanentlyDenied =
        controller.permission == PermissionResult.permanentlyDenied;
    return StatusView(
      icon: Icons.bluetooth_searching,
      title: l10n.permissionTitle,
      message: [
        l10n.permissionExplanation,
        l10n.permissionDeniedConsequence,
        if (permanentlyDenied) l10n.permissionPermanentlyDenied,
      ].join('\n\n'),
      actions: [
        if (permanentlyDenied)
          FilledButton(
            onPressed: controller.openAppSettings,
            child: Text(l10n.openAppSettings),
          )
        else
          FilledButton(
            onPressed: controller.requestPermission,
            child: Text(l10n.grantPermission),
          ),
      ],
    );
  }
}
