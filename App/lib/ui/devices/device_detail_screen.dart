import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bluetooth/bt_device.dart';
import '../../bluetooth/device_details.dart';
import '../../bluetooth/manufacturer_resolver.dart';
import '../../devices/devices_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../labels.dart';
import '../widgets/info_row.dart';

/// FR-02: everything the device exposes. Reads battery and device information on open.
class DeviceDetailScreen extends StatefulWidget {
  const DeviceDetailScreen({super.key, required this.address});

  final String address;

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DevicesController>().loadDetails(widget.address);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<DevicesController>();
    final device = controller.deviceFor(widget.address);
    final details = controller.detailsFor(widget.address);
    final loading = controller.isLoadingDetails(widget.address);

    return Scaffold(
      appBar: AppBar(
        title: Text(device?.displayName ?? l10n.deviceDetails),
        actions: [
          IconButton(
            tooltip: l10n.readAgain,
            onPressed: loading
                ? null
                : () => controller.loadDetails(widget.address),
            icon: const Icon(Icons.refresh),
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
          _GeneralSection(
            address: widget.address,
            device: device,
            manufacturer: controller.manufacturerFor(widget.address),
          ),
          _DeviceInfoSection(device: device, details: details),
          _ServicesSection(device: device, details: details),
          const SizedBox(height: 24),
        ],
      ),
    );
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
    required this.manufacturer,
  });

  final String address;
  final BtDevice? device;
  final ManufacturerInfo? manufacturer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final device = this.device;
    return InfoSection(
      title: l10n.sectionGeneral,
      children: [
        InfoRow(label: l10n.fieldName, value: device?.name),
        if (device?.alias != null && device?.alias != device?.name)
          InfoRow(label: l10n.fieldAlias, value: device?.alias),
        InfoRow(label: l10n.fieldAddress, value: address),
        InfoRow(label: l10n.fieldType, value: device?.type.label(l10n)),
        InfoRow(label: l10n.fieldCategory, value: device?.category.label(l10n)),
        InfoRow(
          label: l10n.fieldConnection,
          value: device == null
              ? null
              : (device.connected ? l10n.connected : l10n.notConnected),
          trailing: device == null
              ? null
              : Icon(
                  device.connected
                      ? Icons.bluetooth_connected
                      : Icons.bluetooth_disabled,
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
  const _DeviceInfoSection({required this.device, required this.details});

  final BtDevice? device;
  final DeviceDetails? details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battery = details?.batteryLevel ?? device?.batteryLevel;
    return InfoSection(
      title: l10n.sectionDeviceInfo,
      children: [
        InfoRow(
          label: l10n.fieldBattery,
          value: battery == null ? null : l10n.batteryPercent(battery),
          trailing: battery == null ? null : BatteryIcon(level: battery),
        ),
        InfoRow(label: l10n.fieldModel, value: details?.model),
        InfoRow(label: l10n.fieldFirmware, value: details?.firmwareRevision),
        InfoRow(label: l10n.fieldSoftware, value: details?.softwareRevision),
        InfoRow(label: l10n.fieldHardware, value: details?.hardwareRevision),
        InfoRow(label: l10n.fieldSerial, value: details?.serialNumber),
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
