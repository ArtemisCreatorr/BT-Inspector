# BT Inspector

<img src="App/docs/app_icon.png" alt="App icon" width="96" align="right">

An Android app that lists your Bluetooth devices, shows all data the devices expose
(name, address, type, connection state, manufacturer, battery level, firmware version,
services) and is prepared to check whether newer firmware is available for supported
manufacturers.

Author: Artem · Module "Mobile Anwendungen"

- **Framework:** Flutter / Dart
- **Platform:** Android 12 (API 31) or newer
- **Native access:** self-written Kotlin module, called from Dart through a
  `MethodChannel` (device list, device data) and an `EventChannel` (BLE scan)

## Download and install

The ready-to-install app is in this repository:

**[`release/BT-Inspector-v1.0.0.apk`](release/BT-Inspector-v1.0.0.apk)** (about 54 MB)

1. Open the file on GitHub and click **Download raw file**, or copy it to the phone.
2. Open the APK on the phone and allow installing apps from this source when Android asks.
3. Start **BT Inspector** and grant the "Nearby devices" permission.

The APK is signed with the Flutter debug key, which is fine for installing it directly;
publishing in the Play Store would need an own signing key.

## Test status

- Tested on a **Xiaomi 15T**; the app runs and works as described below.
- Tested **only with the local database** (SQLite on the phone).
- **Firmware data from manufacturers:** no way was found to request the latest firmware
  versions from the manufacturers themselves, since they offer no public interface
  for it. The app therefore contains the firmware check logic and a connection to a
  self-maintained online catalog (Supabase, see [below](#optional-firmware-catalog-supabase)),
  but that catalog was not set up for the tested version. The firmware check then shows
  *"The firmware database is not configured in this build."*
- **Reading information about Bluetooth devices works** without any of this: paired
  devices, connection state, device details, battery and firmware version (if the
  device exposes them), history, scan and "Find my device".

## Features

| ID | Requirement | Status |
|----|-------------|--------|
| FR-01 | Paired devices, connected ones marked and listed first | ✅ |
| FR-02 | Name, MAC address, type, connection state, manufacturer, battery and firmware (BLE Battery Service, Device Information Service); missing values shown as "not available" | ✅ |
| FR-03 | Firmware check: "up to date", "update available" or "manufacturer not supported" | ✅ implemented; needs the online catalog (not set up in the tested version) |
| FR-04 | Local notification when new firmware is found for a stored device (once per version) | ✅ implemented; depends on FR-03 |
| FR-05 | Every seen device stored in SQLite, history screen also for disconnected devices | ✅ |
| FR-06 | Light, dark or system theme, remembered | ✅ |
| FR-07 | Rename devices, favourites on top | ✅ |
| FR-08 | Search, filter (connected, category) and sort (connected, name, type, last seen) | ✅ |
| FR-09 | BLE scan for devices nearby with signal strength (RSSI) | ✅ |
| FR-10 | "Find my device": animated live signal meter | ✅ |
| FR-11 | Low battery notification (threshold adjustable, default 20 %) | ✅ |
| FR-12 | English and German UI with a language switch | ✅ |
| FR-13 | Export of the history as CSV or JSON (share sheet) | ✅ |
| FR-14 | Periodic firmware check in the background | ❌ not implemented, see [Limitations](#limitations) |
| FR-15 | Own adaptive app icon and Android 12 splash screen | ✅ |

| ID | Non-functional requirement | How |
|----|----------------------------|-----|
| NFR-01 | Android 12 or newer, tested on a real phone | `minSdk = 31`; tested on a Xiaomi 15T |
| NFR-02 | Runtime permissions with explanation | `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT` (device list) and `POST_NOTIFICATIONS` (dialog on first start, settings screen); each explains what happens if it is denied |
| NFR-03 | Works without internet | Device list and history need no network; the firmware check reports "No internet connection" and keeps the last known result |
| NFR-04 | New manufacturers as new provider classes | strategy pattern, one `FirmwareProvider` subclass per manufacturer |
| NFR-05 | Numeric version comparison | `1.10.0` is newer than `1.9.0` (`version_comparator.dart`) |
| NFR-06 | Bluetooth never blocks the UI | native work on a background executor or in asynchronous GATT callbacks; loading indicators while reading |

### Catalogue topics

| Topic | Covered by |
|-------|-----------|
| Native module | Kotlin `BluetoothModule`, `GattDetailsReader`, `BleScanner` (no ready-made Bluetooth package) |
| Persistence | SQLite via `sqflite` (`DeviceStore`, schema migrations v1 to v4) |
| API | Supabase REST API for the firmware catalog (`SupabaseFirmwareCatalog`) |
| Local notifications | `flutter_local_notifications` (firmware updates, low battery) |
| Theme | Light / dark / system |
| Animations | "Find my device" signal meter |
| Multilingualism | English / German |
| Documents / file system | CSV / JSON export |
| Design | App icon and splash screen |

## Using the app

- **Devices:** paired devices with connection state and battery. Tap a device for its
  details; they are read over Bluetooth Low Energy when the device supports it.
- **Nearby:** scans for BLE devices with their signal strength for 30 seconds. Tap a
  device to read its data, long-press it to find it.
- **History:** every device the app has seen, also when it is no longer connected.
  Export as CSV / JSON, check all devices for firmware updates.
- **Device details:** rename, mark as favourite, "Find device", enter the installed
  firmware version by hand (for devices that do not report it), remove from history.
- **Settings:** theme, language, notifications, low battery warning.

## Supported manufacturers for the firmware check

| Manufacturer | Recognised by | Installed firmware |
|--------------|---------------|--------------------|
| Xiaomi (Smart Band, Redmi Watch) | Device Information Service or name ("Mi Smart Band", "Redmi Watch", ...) | read over BLE if the device exposes it |
| KZ earphones | name ("KZ-AZ09", "KZ AZ15", ...) | classic Bluetooth only: enter the version from the KZ app by hand |
| Microsoft Xbox controllers | Device Information Service or name ("Xbox Wireless Controller") | read over BLE (Device Information Service) |

Other manufacturers are recognised where possible (Apple, Samsung, Sony, JBL, ...) and
shown as "not supported". The check runs once on every app start and manually from the
device details or the history.

## Architecture

```
App/android/app/src/main/kotlin/de/artem/bt_inspector/
  MainActivity.kt                  registers the native module
  bluetooth/BluetoothModule.kt     MethodChannel: adapter state, paired devices, device details
  bluetooth/GattDetailsReader.kt   reads Battery and Device Information Service over GATT
  bluetooth/BleScanner.kt          EventChannel: BLE advertisements with RSSI
App/lib/
  bluetooth/      Dart side of the channels, models, manufacturer detection
  devices/        controllers for the device list and the scan, search/filter/sort
  firmware/       catalog, providers (strategy pattern), version comparison, check logic
  storage/        SQLite storage of seen devices
  notifications/  local notifications, low battery monitor
  export/         CSV / JSON export
  settings/       theme, language, notification and battery settings
  ui/             screens and widgets
  l10n/           translations (app_en.arb, app_de.arb)
App/supabase/firmware_versions.sql   table, access policy and sample rows of the catalog
App/test/        unit and widget tests
Docs/            requirements
release/         installable APK
```

State is managed with `provider` and `ChangeNotifier` controllers. The Kotlin module
returns plain maps over the channels; the Dart side turns them into typed models.

### Adding a manufacturer (NFR-04)

1. Create a class in `App/lib/firmware/providers/` that extends `CatalogFirmwareProvider`,
   with an `id`, a `manufacturerName` and a `modelKey()` that maps a device to the model
   key used in the catalog.
2. Add it to the list in `providers/providers.dart`.
3. Add rows with that `id` to the `firmware_versions` table.

If the manufacturer is not recognised from the device name yet, add a pattern in
`App/lib/bluetooth/manufacturer_resolver.dart`.

## Building from source

Requirements: Flutter 3.47 or newer, Android Studio with the Android SDK (platform 37)
and NDK 28.2, a phone with Android 12 or newer (the emulator has no Bluetooth).

```sh
cd App
flutter pub get
flutter run                      # run on a connected phone (USB debugging on)
flutter build apk --release      # build the APK
```

The built APK is written to `App/build/app/outputs/flutter-apk/app-release.apk`; the copy
in `release/` is that file renamed to `BT-Inspector-v1.0.0.apk`.

### Optional: firmware catalog (Supabase)

1. Create a free project on [supabase.com](https://supabase.com).
2. Run [`App/supabase/firmware_versions.sql`](App/supabase/firmware_versions.sql) in its
   SQL editor. It creates the `firmware_versions` table, allows read-only access with the
   public key and adds sample rows. The versions in the sample rows are examples and have
   to be maintained by hand.
3. Copy `App/config.example.json` to `App/config.json` (ignored by git) and enter the
   project URL and the anon key from *Project Settings → API*.
4. Build or run with `--dart-define-from-file=config.json`.

## Tests

```sh
cd App
flutter analyze
flutter test
```

57 tests cover the channel parsing, the controllers, the SQLite storage including
migrations (in-memory database via `sqflite_common_ffi`), the firmware providers and
version comparison, the Supabase client (mock HTTP), notifications, the export and the
"Find my device" screen.

## Limitations

- **No firmware data from manufacturers:** manufacturers offer no public interface for
  their latest firmware versions. The catalog has to be maintained by hand and was not
  set up in the tested version.
- **FR-14 (background check)** is not implemented. It would need a background worker
  (e.g. WorkManager) that runs without the UI; the check on app start covers the main use.
- Many devices expose battery level and firmware only over BLE. Classic devices
  (headphones) report the battery to Android only while connected, and their firmware
  has to be entered by hand.
- Connected BLE devices often stop advertising, so the scan and "Find my device" may not
  see them until they are disconnected.
- The distance in "Find my device" is a rough estimate from the signal strength.
