import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bluetooth/bt_device.dart';
import '../../devices/devices_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../permissions/permission_service.dart';
import '../../storage/device_store.dart';
import '../../storage/stored_device.dart';
import '../widgets/settings_button.dart';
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
          const SettingsButton(),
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
        final entries = _entries(
          controller.devices,
          context.watch<DeviceStore>(),
        );
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final (device, stored) = entries[index];
              return DeviceTile(
                device: device,
                customName: stored?.customName,
                favorite: stored?.isFavorite ?? false,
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

/// Live devices with their stored data: favourites first (FR-07), then connected ones,
/// then by name.
List<(BtDevice, StoredDevice?)> _entries(
  List<BtDevice> devices,
  DeviceStore store,
) {
  final entries = [
    for (final device in devices) (device, store.byAddress(device.address)),
  ];
  entries.sort((a, b) {
    final favoriteA = a.$2?.isFavorite ?? false;
    final favoriteB = b.$2?.isFavorite ?? false;
    if (favoriteA != favoriteB) return favoriteA ? -1 : 1;
    if (a.$1.connected != b.$1.connected) return a.$1.connected ? -1 : 1;
    final nameA = a.$2?.displayName ?? a.$1.displayName;
    final nameB = b.$2?.displayName ?? b.$1.displayName;
    return nameA.toLowerCase().compareTo(nameB.toLowerCase());
  });
  return entries;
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
        l10n.permissionHistoryHint,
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
