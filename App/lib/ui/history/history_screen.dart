import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../devices/device_query.dart';
import '../../devices/devices_controller.dart';
import '../../export/export_service.dart';
import '../../export/history_exporter.dart';
import '../../firmware/firmware_controller.dart';
import '../../firmware/firmware_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../storage/device_store.dart';
import '../../storage/stored_device.dart';
import '../devices/device_detail_screen.dart';
import '../firmware/firmware_section.dart';
import '../formatting.dart';
import '../labels.dart';
import '../widgets/device_filter_bar.dart';
import '../widgets/no_matches_view.dart';
import '../widgets/settings_button.dart';
import '../widgets/status_view.dart';

/// FR-05: every device the app has seen, also when it is not connected or paired anymore.
/// FR-08: the list can be searched, filtered and sorted.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DeviceQuery _query = const DeviceQuery(sort: DeviceSort.lastSeen);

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
          PopupMenuButton<ExportFormat>(
            tooltip: l10n.export,
            icon: const Icon(Icons.ios_share),
            enabled: store.devices.isNotEmpty,
            onSelected: (format) => _export(context, format),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: ExportFormat.csv,
                child: Text(l10n.exportCsv),
              ),
              PopupMenuItem(
                value: ExportFormat.json,
                child: Text(l10n.exportJson),
              ),
            ],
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
          : _buildList(store, live, firmware),
    );
  }

  Widget _buildList(
    DeviceStore store,
    DevicesController live,
    FirmwareController firmware,
  ) {
    final items = [
      for (final device in store.devices)
        DeviceListItem(
          value: device,
          address: device.address,
          name: device.displayName,
          category: device.category,
          connected: live.deviceFor(device.address)?.connected ?? false,
          lastSeen: device.lastSeen,
          favorite: device.isFavorite,
          searchTerms: [device.name, device.manufacturer, device.model],
        ),
    ];
    final visible = _query.apply(items);
    return Column(
      children: [
        DeviceFilterBar(
          query: _query,
          onChanged: (query) => setState(() => _query = query),
          categories: {for (final item in items) item.category},
        ),
        Expanded(
          child: visible.isEmpty
              ? NoMatchesView(
                  onClear: () =>
                      setState(() => _query = DeviceQuery(sort: _query.sort)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return _HistoryTile(
                      device: item.value,
                      connected: item.connected,
                      firmwareStatus: firmware.statusFor(item.address),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// FR-13: exports the whole history, independent of the current filter.
  Future<void> _export(BuildContext context, ExportFormat format) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final devices = context.read<DeviceStore>().devices;
    try {
      await const ExportService().exportAndShare(
        devices,
        format,
        subject: l10n.exportSubject,
      );
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed('$e'))));
    }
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
