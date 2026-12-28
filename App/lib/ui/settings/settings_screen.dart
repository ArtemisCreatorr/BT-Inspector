import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../settings/settings_controller.dart';
import 'notification_permission_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsController>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          _SectionHeader(l10n.themeTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_outlined),
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_outlined),
                  label: Text(l10n.themeDark),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_outlined),
                  label: Text(l10n.themeSystem),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) =>
                  settings.setThemeMode(selection.single),
            ),
          ),
          _SectionHeader(l10n.languageTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: '',
                  icon: const Icon(Icons.phone_android),
                  label: Text(l10n.languageSystem),
                ),
                ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
                ButtonSegment(value: 'de', label: Text(l10n.languageGerman)),
                ButtonSegment(value: 'zh', label: Text(l10n.languageChinese)),
              ],
              selected: {settings.locale?.languageCode ?? ''},
              onSelectionChanged: (selection) {
                final code = selection.single;
                settings.setLocale(code.isEmpty ? null : Locale(code));
              },
            ),
          ),
          _SectionHeader(l10n.notificationsTitle),
          const NotificationPermissionTile(),
          SwitchListTile(
            secondary: const Icon(Icons.battery_alert_outlined),
            title: Text(l10n.lowBatteryWarning),
            subtitle: Text(
              l10n.lowBatteryWarningHint(settings.lowBatteryThreshold),
            ),
            value: settings.lowBatteryWarning,
            onChanged: settings.setLowBatteryWarning,
          ),
          ListTile(
            enabled: settings.lowBatteryWarning,
            leading: const SizedBox(),
            title: Text(l10n.lowBatteryThreshold),
            trailing: DropdownButton<int>(
              value: settings.lowBatteryThreshold,
              onChanged: settings.lowBatteryWarning
                  ? (value) => settings.setLowBatteryThreshold(value!)
                  : null,
              items: [
                for (final percent in SettingsController.lowBatteryThresholds)
                  DropdownMenuItem(
                    value: percent,
                    child: Text(l10n.batteryPercent(percent)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
