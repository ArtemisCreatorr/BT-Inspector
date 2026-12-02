import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bluetooth/bt_device.dart';
import '../../devices/device_query.dart';
import '../../devices/devices_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../permissions/permission_service.dart';
import '../../storage/device_store.dart';
import '../../storage/stored_device.dart';
import '../widgets/device_filter_bar.dart';
import '../widgets/no_matches_view.dart';
import '../widgets/settings_button.dart';
import '../widgets/status_view.dart';
import 'device_detail_screen.dart';
import 'device_tile.dart';

/// FR-01: paired devices, connected ones marked and listed first.
/// FR-08: the list can be searched, filtered and sorted.
class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  DeviceQuery _query = const DeviceQuery();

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
      body: _DevicesBody(
        controller: controller,
        query: _query,
        onQueryChanged: (query) => setState(() => _query = query),
      ),
    );
  }
}

class _DevicesBody extends StatelessWidget {
  const _DevicesBody({
    required this.controller,
    required this.query,
    required this.onQueryChanged,
  });

  final DevicesController controller;
  final DeviceQuery query;
  final ValueChanged<DeviceQuery> onQueryChanged;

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
        final store = context.watch<DeviceStore>();
        final items = [
          for (final device in controller.devices)
            _listItem(device, store.byAddress(device.address)),
        ];
        final visible = query.apply(items);
        return Column(
          children: [
            DeviceFilterBar(
              query: query,
              onChanged: onQueryChanged,
              categories: {for (final item in items) item.category},
            ),
            Expanded(
              child: visible.isEmpty
                  ? NoMatchesView(
                      onClear: () =>
                          onQueryChanged(DeviceQuery(sort: query.sort)),
                    )
                  : RefreshIndicator(
                      onRefresh: controller.refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final (device, stored) = visible[index].value;
                          return DeviceTile(
                            device: device,
                            customName: stored?.customName,
                            favorite: stored?.isFavorite ?? false,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    DeviceDetailScreen(address: device.address),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
    }
  }

  DeviceListItem<(BtDevice, StoredDevice?)> _listItem(
    BtDevice device,
    StoredDevice? stored,
  ) => DeviceListItem(
    value: (device, stored),
    address: device.address,
    name: stored?.customName ?? device.displayName,
    category: device.category,
    connected: device.connected,
    lastSeen: stored?.lastSeen ?? DateTime.now(),
    favorite: stored?.isFavorite ?? false,
    searchTerms: [device.name, device.alias, stored?.manufacturer],
  );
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
