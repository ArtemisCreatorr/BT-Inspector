# BT Inspector

<img src="docs/app_icon.png" alt="App icon" width="96" align="right">

A Flutter app for Android that lists the user's Bluetooth devices, shows all data the
devices expose and checks whether newer firmware is available for supported
manufacturers.

Author: Artem

- **Framework:** Flutter / Dart
- **Platform:** Android 12 (API 31) or newer
- **Native access:** self-written Kotlin module, called from Dart through a
  `MethodChannel` (device list, device data) and an `EventChannel` (BLE scan)

## Features

| ID | Requirement | Where |
|----|-------------|-------|
| FR-01 | Paired devices, connected ones marked and listed first | `ui/devices/devices_screen.dart`, `BluetoothModule.kt` |
| FR-02 | Name, MAC, type, connection state, manufacturer, battery, firmware (Battery Service, Device Information Service); missing values shown as "not available" | `ui/devices/device_detail_screen.dart`, `GattDetailsReader.kt` |
| FR-03 | Firmware check: "up to date", "update available" or "manufacturer not supported" | `firmware/` |
| FR-04 | Local notification when new firmware is found for a stored device (once per version) | `notifications/notification_service.dart`, `firmware/firmware_controller.dart` |
| FR-05 | Every seen device stored in SQLite; history screen | `storage/`, `ui/history/history_screen.dart` |
| FR-06 | Light, dark or system theme, remembered | `settings/settings_controller.dart`, `ui/settings/settings_screen.dart` |
| FR-07 | Rename devices, favourites on top | `storage/device_store.dart`, device detail screen |
| FR-08 | Search, filter (connected, category) and sort (connected, name, type, last seen) | `devices/device_query.dart`, `ui/widgets/device_filter_bar.dart` |
| FR-09 | BLE scan with signal strength (RSSI) | `BleScanner.kt`, `ui/scan/scan_screen.dart` |
| FR-10 | "Find my device": animated live signal meter | `ui/find/find_device_screen.dart` |
| FR-11 | Low battery notification (threshold adjustable, default 20 %) | `notifications/low_battery_monitor.dart` |
| FR-12 | English and German UI with a language switch | `lib/l10n/*.arb` |
| FR-13 | Export of the history as CSV or JSON (share sheet) | `export/` |
| FR-14 | Periodic background check | not implemented, see [Limitations](#limitations) |
| FR-15 | Own adaptive app icon and Android 12 splash screen | `android/app/src/main/res/` |

| ID | Non-functional requirement | How |
|----|----------------------------|-----|
| NFR-01 | Android 12+ | `minSdk = 31` |
| NFR-02 | Runtime permissions with explanation | `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT` (device list) and `POST_NOTIFICATIONS` (dialog on first start, settings screen); each explains what happens if it is denied |
| NFR-03 | Works offline | Device list and history do not need the network; the firmware check reports "No internet connection" and keeps the last known result |
| NFR-04 | Strategy pattern for manufacturers | one `FirmwareProvider` subclass per manufacturer |
| NFR-05 | Numeric version comparison | `firmware/version_comparator.dart` (`1.10.0` > `1.9.0`) |
| NFR-06 | Bluetooth never blocks the UI | native work on a background executor or asynchronous GATT callbacks; loading indicators while reading |

### Catalogue topics

| Topic | Covered by |
|-------|-----------|
| Native module | Kotlin `BluetoothModule`, `GattDetailsReader`, `BleScanner` (no ready-made Bluetooth package) |
| Persistence | SQLite via `sqflite` (`DeviceStore`, schema migrations v1 to v4) |
| API | Supabase REST API (`SupabaseFirmwareCatalog`) |
| Local notifications | `flutter_local_notifications` |
| Theme | Light / dark / system |
| Animations | Find my device signal meter |
| Multilingualism | English / German |
| Documents / file system | CSV / JSON export |
| Design | App icon and splash screen |

## Project structure

```
android/app/src/main/kotlin/de/artem/bt_inspector/
  MainActivity.kt              registers the native module
  bluetooth/BluetoothModule.kt MethodChannel: adapter state, paired devices, device details
  bluetooth/GattDetailsReader.kt  reads Battery and Device Information Service over GATT
  bluetooth/BleScanner.kt      EventChannel: BLE advertisements with RSSI
lib/
  bluetooth/     Dart side of the channels, models, manufacturer detection
  devices/       controllers for the device list and the scan, search/filter/sort
  firmware/      catalog, providers (strategy pattern), version comparison, check logic
  storage/       SQLite storage of seen devices
  notifications/ local notifications, low battery monitor
  export/        CSV / JSON export
  settings/      theme, language, notification and battery settings
  ui/            screens and widgets
  l10n/          translations (app_en.arb, app_de.arb)
supabase/firmware_versions.sql   table, access policy and sample rows of the firmware catalog
test/            unit and widget tests
```

### Adding a manufacturer (NFR-04)

1. Create a class in `lib/firmware/providers/` that extends `CatalogFirmwareProvider`,
   with an `id`, a `manufacturerName` and a `modelKey()` that maps a device to the
   model key used in the catalog.
2. Add it to the list in `providers/providers.dart`.
3. Add rows with that `id` to the `firmware_versions` table.

If the manufacturer cannot be recognised from the device name yet, add a name pattern
in `bluetooth/manufacturer_resolver.dart`.

## Setup

Requirements: Flutter 3.47 or newer and Android Studio with the Android SDK
(compile SDK 37), a phone with Android 12 or newer. The emulator has no Bluetooth.

```sh
cd App
flutter pub get
flutter run --dart-define-from-file=config.json
```

### Firmware catalog (Supabase)

1. Create a free project on [supabase.com](https://supabase.com).
2. Run `supabase/firmware_versions.sql` in its SQL editor. It creates the
   `firmware_versions` table, allows read-only access with the public key and adds
   sample rows. **The versions in the sample rows are examples; keep them in sync with
   the manufacturers' release notes.**
3. Copy `config.example.json` to `config.json` (ignored by git) and enter the project
   URL and the anon key from *Project Settings → API*.

Without `config.json` the app still works; the firmware check then shows that the
firmware database is not configured.

## Tests

```sh
flutter analyze
flutter test
```

The tests cover the channel parsing, the controllers, the SQLite storage including
migrations (in-memory database via `sqflite_common_ffi`), the firmware providers and
version comparison, the Supabase client (mock HTTP), notifications, the export and the
find-my-device screen.

## Supported manufacturers and test devices

| Manufacturer | Recognised by | Installed firmware |
|--------------|---------------|--------------------|
| Xiaomi (Smart Band, Redmi Watch) | Device Information Service or name ("Mi Smart Band", "Redmi Watch", ...) | read over BLE if the device exposes it |
| KZ earphones | name ("KZ-AZ09", "KZ AZ15", ...) | classic Bluetooth only: enter the version from the KZ app by hand |
| Microsoft Xbox controllers | Device Information Service or name ("Xbox Wireless Controller") | read over BLE (Device Information Service) |

All other manufacturers are recognised where possible (Apple, Samsung, Sony, JBL, ...)
and shown as "not supported" in the firmware check.

**When does the firmware check run?** Once on every app start for all stored devices,
and manually from the device details ("Check for updates") or the history ("Check all
devices for updates").

## Limitations

- **FR-14 (background check)** is not implemented. It would need a background worker
  (e.g. WorkManager) that opens the database and shows notifications without the UI;
  the check on app start covers the main use case.
- Many devices only expose battery level and firmware over BLE. Classic devices
  (headphones) report the battery to Android only while connected, and their firmware
  has to be entered by hand.
- Connected BLE devices often stop advertising, so the scan and "Find my device" may not
  see them until they are disconnected.
- The distance shown in "Find my device" is a rough estimate from the signal strength.
