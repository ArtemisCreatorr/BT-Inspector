import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../permissions/permission_service.dart';

/// NFR-02: shows whether notifications are allowed, explains what happens otherwise and
/// lets the user allow them.
class NotificationPermissionTile extends StatefulWidget {
  const NotificationPermissionTile({super.key});

  @override
  State<NotificationPermissionTile> createState() =>
      _NotificationPermissionTileState();
}

class _NotificationPermissionTileState
    extends State<NotificationPermissionTile> {
  PermissionResult? _status;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _load);
    _load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final status = await context.read<PermissionService>().notificationStatus();
    if (mounted) setState(() => _status = status);
  }

  Future<void> _allow() async {
    final permissions = context.read<PermissionService>();
    if (_status == PermissionResult.permanentlyDenied) {
      await permissions.openSettings();
      return;
    }
    final status = await permissions.requestNotifications();
    if (mounted) setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = _status;
    if (status == null) return const SizedBox.shrink();
    final granted = status == PermissionResult.granted;

    return ListTile(
      leading: Icon(
        granted
            ? Icons.notifications_active_outlined
            : Icons.notifications_off_outlined,
      ),
      title: Text(
        granted ? l10n.notificationsAllowed : l10n.notificationsDenied,
      ),
      subtitle: Text(
        granted
            ? l10n.notificationsExplanation
            : '${l10n.notificationsExplanation} '
                  '${l10n.notificationsDeniedConsequence}',
      ),
      isThreeLine: !granted,
      trailing: granted
          ? null
          : TextButton(onPressed: _allow, child: Text(l10n.allowNotifications)),
    );
  }
}
