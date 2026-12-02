import 'package:bt_inspector/bluetooth/scan_result.dart';
import 'package:bt_inspector/devices/scan_controller.dart';
import 'package:bt_inspector/l10n/generated/app_localizations.dart';
import 'package:bt_inspector/ui/find/find_device_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

void main() {
  testWidgets('signal meter reacts to the device signal (FR-10)', (
    tester,
  ) async {
    final api = FakeBluetoothApi();
    final scan = ScanController(api: api, permissions: FakePermissionService());
    addTearDown(scan.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: scan,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FindDeviceScreen(address: 'AA', name: 'Band'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Looking for the signal…'), findsOneWidget);
    expect(scan.isScanning, isTrue);

    api.scanEvents
      ..add(BleScanResult(address: 'BB', rssi: -40, receivedAt: DateTime.now()))
      ..add(
        BleScanResult(address: 'AA', rssi: -45, receivedAt: DateTime.now()),
      );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Very close'), findsOneWidget);
    expect(find.text('92 %'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    expect(scan.isScanning, isFalse);
  });
}
