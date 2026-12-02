import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../settings/settings_screen.dart';

/// App bar action that opens the settings screen.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).settingsTitle,
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
      icon: const Icon(Icons.settings_outlined),
    );
  }
}
