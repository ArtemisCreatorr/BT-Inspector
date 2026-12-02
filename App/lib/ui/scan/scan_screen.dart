import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bluetooth/bt_device.dart';
import '../../bluetooth/scan_result.dart';
import '../../devices/scan_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../storage/device_store.dart';
import '../devices/device_detail_screen.dart';
import '../find/find_device_screen.dart';
import '../widgets/settings_button.dart';
import '../widgets/status_view.dart';

/// FR-09: BLE devices nearby with their signal strength (RSSI).
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scan = context.watch<ScanController>();
    final results = scan.results;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanTitle),
        actions: const [SettingsButton()],
        bottom: scan.isScanning
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scan.isScanning ? scan.stop : scan.start,
        icon: Icon(scan.isScanning ? Icons.stop : Icons.radar),
        label: Text(scan.isScanning ? l10n.stopScan : l10n.startScan),
      ),
      body: Column(
        children: [
          if (scan.error != null) _ErrorBanner(code: scan.error!),
          Expanded(
            child: results.isEmpty
                ? StatusView(
                    icon: Icons.radar,
                    title: scan.isScanning ? l10n.scanning : l10n.scanEmpty,
                    message: scan.isScanning ? null : l10n.scanEmptyHint,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 88),
                    itemCount: results.length,
                    itemBuilder: (context, index) =>
                        ScanResultTile(result: results[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = switch (code) {
      'disabled' => l10n.bluetoothOff,
      'permission_denied' => l10n.permissionExplanation,
      'unavailable' => l10n.bluetoothUnavailable,
      _ => l10n.scanFailed(code),
    };
    return Card(
      color: scheme.errorContainer,
      child: ListTile(
        leading: Icon(Icons.error_outline, color: scheme.onErrorContainer),
        title: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
      ),
    );
  }
}

class ScanResultTile extends StatelessWidget {
  const ScanResultTile({super.key, required this.result});

  final BleScanResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stale = DateTime.now().difference(result.receivedAt).inSeconds > 10;
    return Card(
      child: ListTile(
        enabled: !stale,
        onTap: () => _open(context),
        onLongPress: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FindDeviceScreen(
              address: result.address,
              name: result.name ?? result.address,
            ),
          ),
        ),
        leading: SignalIcon(rssi: result.rssi),
        title: Text(
          result.name ?? l10n.unknownDevice,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          [result.address, ?result.manufacturer].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          l10n.rssiValue(result.rssi),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }

  /// Opening a scanned device counts as seeing it (FR-05) and reads its data (FR-02).
  Future<void> _open(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<DeviceStore>().saveSeen([
      BtDevice(
        address: result.address,
        name: result.name,
        type: BtDeviceType.le,
      ),
    ]);
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            DeviceDetailScreen(address: result.address, readOnOpen: true),
      ),
    );
  }
}

/// Signal bars for an RSSI value.
class SignalIcon extends StatelessWidget {
  const SignalIcon({super.key, required this.rssi});

  final int rssi;

  @override
  Widget build(BuildContext context) {
    final icon = switch (rssi) {
      >= -60 => Icons.signal_cellular_alt,
      >= -75 => Icons.signal_cellular_alt_2_bar,
      _ => Icons.signal_cellular_alt_1_bar,
    };
    return Icon(icon, color: Theme.of(context).colorScheme.primary);
  }
}
