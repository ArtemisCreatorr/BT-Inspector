import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bluetooth/bt_device.dart';
import '../../bluetooth/device_details.dart';
import '../../bluetooth/manufacturer_resolver.dart';
import '../../devices/devices_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../storage/device_store.dart';
import '../../storage/stored_device.dart';
import '../find/find_device_screen.dart';
import '../firmware/firmware_section.dart';
import '../formatting.dart';
import '../labels.dart';
import '../widgets/info_row.dart';

/// FR-02: everything the device exposes. Reads battery and device information on open
/// if the device is paired; otherwise shows the values stored in the history (FR-05).
class DeviceDetailScreen extends StatefulWidget {
  const DeviceDetailScreen({
    super.key,
    required this.address,
    this.readOnOpen = false,
  });

  final String address;

  /// Read the device data on open even if the device is not paired, e.g. after a scan.
  final bool readOnOpen;

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<DevicesController>();
      if (widget.readOnOpen || controller.deviceFor(widget.address) != null) {
        controller.loadDetails(widget.address);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<DevicesController>();
    final stored = context.watch<DeviceStore>().byAddress(widget.address);
    final device = controller.deviceFor(widget.address);
    final details = controller.detailsFor(widget.address);
    final loading = controller.isLoadingDetails(widget.address);
    final title =
        stored?.customName ?? device?.displayName ?? stored?.displayName;

    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? l10n.deviceDetails),
        actions: [
          if (stored != null)
            IconButton(
              tooltip: stored.isFavorite
                  ? l10n.removeFavorite
                  : l10n.addFavorite,
              onPressed: () => context.read<DeviceStore>().setFavorite(
                stored.address,
                !stored.isFavorite,
              ),
              icon: stored.isFavorite
                  ? const Icon(Icons.star, color: Colors.amber)
                  : const Icon(Icons.star_border),
            ),
          IconButton(
            tooltip: l10n.findDevice,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FindDeviceScreen(
                  address: widget.address,
                  name: title ?? widget.address,
                ),
              ),
            ),
            icon: const Icon(Icons.location_searching),
          ),
          IconButton(
            tooltip: l10n.readAgain,
            onPressed: loading
                ? null
                : () => controller.loadDetails(widget.address),
            icon: const Icon(Icons.refresh),
          ),
          if (stored != null)
            PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: () => _rename(stored),
                  child: Text(l10n.rename),
                ),
                PopupMenuItem(
                  onTap: () => _confirmDelete(stored),
                  child: Text(l10n.deleteFromHistory),
                ),
              ],
            ),
        ],
        bottom: loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (loading) _Banner(text: l10n.readingDeviceData, loading: true),
          if (!loading && details?.gattError != null)
            _Banner(text: _gattMessage(l10n, details!.gattError!)),
          if (device == null && stored != null && details == null)
            _Banner(text: l10n.storedDataHint),
          _GeneralSection(
            address: widget.address,
            device: device,
            stored: stored,
            manufacturer: _manufacturer(controller, stored),
          ),
          _DeviceInfoSection(device: device, details: details, stored: stored),
          FirmwareSection(address: widget.address),
          if (stored != null) _HistorySection(stored: stored),
          _ServicesSection(device: device, details: details),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  ManufacturerInfo? _manufacturer(
    DevicesController controller,
    StoredDevice? stored,
  ) {
    final resolved = controller.manufacturerFor(widget.address);
    if (resolved != null) return resolved;
    final storedName = stored?.manufacturer;
    return storedName == null
        ? null
        : ManufacturerInfo(storedName, ManufacturerSource.device);
  }

  Future<void> _rename(StoredDevice stored) async {
    final l10n = AppLocalizations.of(context);
    final store = context.read<DeviceStore>();
    final input = TextEditingController(text: stored.customName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.rename),
        content: TextField(
          controller: input,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: stored.name ?? stored.address,
            helperText: l10n.renameHint,
          ),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    input.dispose();
    if (name != null) await store.setCustomName(stored.address, name);
  }

  Future<void> _confirmDelete(StoredDevice stored) async {
    final l10n = AppLocalizations.of(context);
    final store = context.read<DeviceStore>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteFromHistoryConfirm(stored.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await store.delete(stored.address);
      navigator.pop();
    }
  }

  String _gattMessage(AppLocalizations l10n, String code) => switch (code) {
    'not_supported' => l10n.gattNotSupported,
    'timeout' => l10n.gattTimeout,
    _ => l10n.gattFailed(code),
  };
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.loading = false});

  final String text;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            if (loading)
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GeneralSection extends StatelessWidget {
  const _GeneralSection({
    required this.address,
    required this.device,
    required this.stored,
    required this.manufacturer,
  });

  final String address;
  final BtDevice? device;
  final StoredDevice? stored;
  final ManufacturerInfo? manufacturer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final device = this.device;
    final connected = device?.connected ?? false;
    return InfoSection(
      title: l10n.sectionGeneral,
      children: [
        if (stored?.customName != null)
          InfoRow(label: l10n.fieldCustomName, value: stored?.customName),
        InfoRow(label: l10n.fieldName, value: device?.name ?? stored?.name),
        if (device?.alias != null && device?.alias != device?.name)
          InfoRow(label: l10n.fieldAlias, value: device?.alias),
        InfoRow(label: l10n.fieldAddress, value: address),
        InfoRow(
          label: l10n.fieldType,
          value: (device?.type ?? stored?.type)?.label(l10n),
        ),
        InfoRow(
          label: l10n.fieldCategory,
          value: (device?.category ?? stored?.category)?.label(l10n),
        ),
        InfoRow(
          label: l10n.fieldConnection,
          value: connected ? l10n.connected : l10n.notConnected,
          trailing: Icon(
            connected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
            size: 18,
          ),
        ),
        InfoRow(
          label: l10n.fieldManufacturer,
          value: manufacturer?.name,
          caption: switch (manufacturer?.source) {
            ManufacturerSource.device => l10n.manufacturerFromDevice,
            ManufacturerSource.name => l10n.manufacturerFromName,
            null => null,
          },
        ),
      ],
    );
  }
}

class _DeviceInfoSection extends StatelessWidget {
  const _DeviceInfoSection({
    required this.device,
    required this.details,
    required this.stored,
  });

  final BtDevice? device;
  final DeviceDetails? details;
  final StoredDevice? stored;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battery =
        details?.batteryLevel ?? device?.batteryLevel ?? stored?.batteryLevel;
    return InfoSection(
      title: l10n.sectionDeviceInfo,
      children: [
        InfoRow(
          label: l10n.fieldBattery,
          value: battery == null ? null : l10n.batteryPercent(battery),
          trailing: battery == null ? null : BatteryIcon(level: battery),
        ),
        InfoRow(label: l10n.fieldModel, value: details?.model ?? stored?.model),
        InfoRow(
          label: l10n.fieldFirmware,
          value: details?.firmwareRevision ?? stored?.firmwareVersion,
        ),
        InfoRow(label: l10n.fieldSoftware, value: details?.softwareRevision),
        InfoRow(label: l10n.fieldHardware, value: details?.hardwareRevision),
        InfoRow(label: l10n.fieldSerial, value: details?.serialNumber),
      ],
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({required this.stored});

  final StoredDevice stored;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lastConnected = stored.lastConnected;
    return InfoSection(
      title: l10n.historyTitle,
      children: [
        InfoRow(
          label: l10n.fieldFirstSeen,
          value: formatDateTime(context, stored.firstSeen),
        ),
        InfoRow(
          label: l10n.fieldLastSeen,
          value: formatDateTime(context, stored.lastSeen),
        ),
        InfoRow(
          label: l10n.fieldLastConnected,
          value: lastConnected == null
              ? null
              : formatDateTime(context, lastConnected),
        ),
      ],
    );
  }
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({required this.device, required this.details});

  final BtDevice? device;
  final DeviceDetails? details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uuids = <String>{
      ...?device?.uuids,
      ...?details?.uuids,
      ...?details?.services,
    }.map((u) => u.toLowerCase()).toSet().toList()..sort();

    return Card(
      child: ExpansionTile(
        title: Text(l10n.sectionServices),
        subtitle: Text('${uuids.length}'),
        children: [
          if (uuids.isEmpty)
            ListTile(title: Text(l10n.noServices))
          else
            for (final uuid in uuids)
              ListTile(
                dense: true,
                title: Text(serviceName(uuid) ?? uuid),
                subtitle: serviceName(uuid) == null ? null : Text(uuid),
              ),
        ],
      ),
    );
  }
}

class BatteryIcon extends StatelessWidget {
  const BatteryIcon({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final icon = switch (level) {
      >= 90 => Icons.battery_full,
      >= 70 => Icons.battery_6_bar,
      >= 50 => Icons.battery_4_bar,
      >= 30 => Icons.battery_3_bar,
      >= 15 => Icons.battery_2_bar,
      _ => Icons.battery_alert,
    };
    return Icon(
      icon,
      size: 18,
      color: level < 20 ? Theme.of(context).colorScheme.error : null,
    );
  }
}
