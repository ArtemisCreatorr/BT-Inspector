import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../devices/devices_controller.dart';
import '../../firmware/firmware_controller.dart';
import '../../firmware/firmware_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../storage/device_store.dart';
import '../../storage/stored_device.dart';
import '../devices/device_detail_screen.dart';
import '../firmware/firmware_section.dart';
import '../formatting.dart';
import '../labels.dart';
import '../widgets/settings_button.dart';
import '../widgets/status_view.dart';

/// FR-05: every device the app has seen, also when it is not connected or paired anymore.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<DeviceStore>();
    final live = context.watch<DevicesController>();
    final firmware = context.watch<FirmwareController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          IconButton(
            tooltip: l10n.checkAllForUpdates,
            onPressed: firmware.isCheckingAll || store.devices.isEmpty
                ? null
                : () => _checkAll(context),
            icon: const Icon(Icons.system_update_alt),
          ),
          const SettingsButton(),
        ],
        bottom: firmware.isCheckingAll
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: store.devices.isEmpty
          ? StatusView(
              icon: Icons.history,
              title: l10n.historyEmpty,
              message: l10n.historyEmptyHint,
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: store.devices.length,
              itemBuilder: (context, index) {
                final device = store.devices[index];
                return _HistoryTile(
                  device: device,
                  connected: live.deviceFor(device.address)?.connected ?? false,
                  firmwareStatus: firmware.statusFor(device.address),
                );
              },
            ),
    );
  }

  Future<void> _checkAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final results = await context.read<FirmwareController>().checkAll();
    final offline = results.any((r) => r.status == FirmwareStatus.offline);
    final updates = results.where((r) => r.updateAvailable).length;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          offline ? l10n.firmwareOffline : l10n.firmwareCheckDone(updates),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.device,
    required this.connected,
    required this.firmwareStatus,
  });

  final StoredDevice device;
  final bool connected;
  final FirmwareStatus? firmwareStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final details = [
      device.manufacturer ?? device.category.label(l10n),
      if (device.firmwareVersion != null)
        l10n.firmwareShort(device.firmwareVersion!),
    ].join(' · ');

    return Card(
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DeviceDetailScreen(address: device.address),
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: connected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          foregroundColor: connected
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
          child: Icon(device.category.icon),
        ),
        title: Row(
          children: [
            if (device.isFavorite) ...[
              const Icon(Icons.star, size: 18, color: Colors.amber),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                device.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        subtitle: Text(
          '$details\n${l10n.lastSeen(formatDateTime(context, device.lastSeen))}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (connected)
              Icon(Icons.bluetooth_connected, color: Colors.green.shade600),
            if (firmwareStatus == FirmwareStatus.updateAvailable)
              Tooltip(
                message: l10n.firmwareUpdateAvailable(
                  device.latestVersion ?? '?',
                ),
                child: Icon(
                  firmwareStatusIcon(firmwareStatus!),
                  color: firmwareStatusColor(context, firmwareStatus!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
