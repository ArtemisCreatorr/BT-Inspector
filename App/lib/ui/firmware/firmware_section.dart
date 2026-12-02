import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../firmware/firmware_controller.dart';
import '../../firmware/firmware_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../storage/device_store.dart';
import '../formatting.dart';
import '../widgets/info_row.dart';

/// Localised text and icon for a firmware status.
String firmwareStatusText(
  AppLocalizations l10n,
  FirmwareStatus status, {
  String? latestVersion,
  String? message,
  List<String> supported = const [],
}) => switch (status) {
  FirmwareStatus.upToDate => l10n.firmwareUpToDate,
  FirmwareStatus.updateAvailable => l10n.firmwareUpdateAvailable(
    latestVersion ?? '?',
  ),
  FirmwareStatus.unsupportedManufacturer => l10n.firmwareUnsupported(
    supported.join(', '),
  ),
  FirmwareStatus.unknownManufacturer => l10n.firmwareUnknownManufacturer,
  FirmwareStatus.unknownInstalledVersion => l10n.firmwareUnknownInstalled,
  FirmwareStatus.noCatalogEntry => l10n.firmwareNoCatalogEntry,
  FirmwareStatus.offline => l10n.firmwareOffline,
  FirmwareStatus.notConfigured => l10n.firmwareNotConfigured,
  FirmwareStatus.error => l10n.firmwareError(message ?? ''),
};

IconData firmwareStatusIcon(FirmwareStatus status) => switch (status) {
  FirmwareStatus.upToDate => Icons.verified_outlined,
  FirmwareStatus.updateAvailable => Icons.system_update,
  FirmwareStatus.offline => Icons.cloud_off,
  FirmwareStatus.error || FirmwareStatus.notConfigured => Icons.error_outline,
  _ => Icons.help_outline,
};

Color firmwareStatusColor(BuildContext context, FirmwareStatus status) {
  final scheme = Theme.of(context).colorScheme;
  return switch (status) {
    FirmwareStatus.upToDate => Colors.green.shade600,
    FirmwareStatus.updateAvailable => scheme.tertiary,
    FirmwareStatus.offline ||
    FirmwareStatus.error ||
    FirmwareStatus.notConfigured => scheme.error,
    _ => scheme.outline,
  };
}

/// FR-03: installed vs. latest firmware with a manual check button.
class FirmwareSection extends StatelessWidget {
  const FirmwareSection({super.key, required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firmware = context.watch<FirmwareController>();
    final stored = context.watch<DeviceStore>().byAddress(address);
    if (stored == null) return const SizedBox.shrink();

    final result = firmware.resultFor(address);
    final status = firmware.statusFor(address);
    final checking = firmware.isChecking(address);
    final installed = result?.installedVersion ?? stored.firmwareVersion;
    final latest = result?.latest?.version ?? stored.latestVersion;
    final releaseDate = result?.latest?.releaseDate;
    final checkedAt = result?.checkedAt ?? stored.firmwareCheckedAt;
    final notes = result?.latest?.notes;

    return InfoSection(
      title: l10n.sectionFirmware,
      children: [
        InfoRow(
          label: l10n.fieldInstalledVersion,
          value: installed,
          trailing: IconButton(
            tooltip: l10n.enterVersionManually,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => _enterVersion(context, installed),
          ),
        ),
        InfoRow(label: l10n.fieldLatestVersion, value: latest, caption: notes),
        if (releaseDate != null)
          InfoRow(
            label: l10n.fieldReleaseDate,
            value: MaterialLocalizations.of(context)
                .formatMediumDate(releaseDate),
          ),
        InfoRow(
          label: l10n.fieldLastCheck,
          value: checkedAt == null
              ? l10n.firmwareNotChecked
              : formatDateTime(context, checkedAt),
        ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  firmwareStatusIcon(status),
                  color: firmwareStatusColor(context, status),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    firmwareStatusText(
                      l10n,
                      status,
                      latestVersion: latest,
                      message: result?.message,
                      supported: firmware.supportedManufacturers,
                    ),
                    style: TextStyle(
                      color: firmwareStatusColor(context, status),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: FilledButton.tonalIcon(
            onPressed: checking ? null : () => firmware.check(address),
            icon: checking
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.system_update_alt),
            label: Text(l10n.checkForUpdates),
          ),
        ),
      ],
    );
  }

  Future<void> _enterVersion(BuildContext context, String? current) async {
    final l10n = AppLocalizations.of(context);
    final firmware = context.read<FirmwareController>();
    final input = TextEditingController(text: current);
    final version = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.enterVersionManually),
        content: TextField(
          controller: input,
          autofocus: true,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(hintText: l10n.enterVersionHint),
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
    if (version != null && version.trim().isNotEmpty) {
      await firmware.setInstalledVersion(address, version.trim());
    }
  }
}
