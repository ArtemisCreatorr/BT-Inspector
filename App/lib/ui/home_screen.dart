import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import 'devices/devices_screen.dart';
import 'history/history_screen.dart';

/// Bottom navigation between the live device list and the stored history.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DevicesScreen(), HistoryScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.bluetooth),
            selectedIcon: const Icon(Icons.bluetooth_connected),
            label: l10n.devicesTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: l10n.historyTitle,
          ),
        ],
      ),
    );
  }
}
