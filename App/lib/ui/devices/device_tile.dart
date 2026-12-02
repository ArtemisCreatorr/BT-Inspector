import 'package:flutter/material.dart';

import '../../bluetooth/bt_device.dart';
import '../../l10n/generated/app_localizations.dart';
import '../labels.dart';

/// List entry for a paired device: icon, name, address and a connection badge.
class DeviceTile extends StatelessWidget {
  const DeviceTile({super.key, required this.device, this.onTap});

  final BtDevice device;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: device.connected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          foregroundColor: device.connected
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
          child: Icon(device.category.icon),
        ),
        title: Text(
          device.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${device.address} · ${device.category.label(l10n)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: ConnectionBadge(connected: device.connected),
      ),
    );
  }
}

class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge({super.key, required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = connected ? Colors.green.shade600 : scheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          connected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          connected ? l10n.connected : l10n.notConnected,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: color),
        ),
      ],
    );
  }
}
