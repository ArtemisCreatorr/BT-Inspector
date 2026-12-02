// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BT Inspector';

  @override
  String get devicesTitle => 'Devices';

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Retry';

  @override
  String get notAvailable => 'not available';

  @override
  String get connected => 'Connected';

  @override
  String get notConnected => 'Not connected';

  @override
  String get noPairedDevices =>
      'No paired devices found. Pair a device in the Android Bluetooth settings first.';

  @override
  String get openBluetoothSettings => 'Open Bluetooth settings';

  @override
  String get bluetoothOff => 'Bluetooth is turned off';

  @override
  String get bluetoothOffHint =>
      'Turn on Bluetooth to see your paired devices.';

  @override
  String get bluetoothUnavailable => 'This phone has no Bluetooth adapter.';

  @override
  String errorLoadingDevices(String message) {
    return 'Could not load devices: $message';
  }

  @override
  String get permissionTitle => 'Bluetooth permission needed';

  @override
  String get permissionExplanation =>
      'BT Inspector needs the \"Nearby devices\" permission to list your paired Bluetooth devices and to read their battery level and firmware version.';

  @override
  String get permissionDeniedConsequence =>
      'If you deny it, the device list stays empty and no data can be read from your devices.';

  @override
  String get grantPermission => 'Grant permission';

  @override
  String get permissionPermanentlyDenied =>
      'The permission was denied permanently. You can turn it on in the app settings.';

  @override
  String get openAppSettings => 'Open app settings';

  @override
  String get deviceDetails => 'Device details';

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionDeviceInfo => 'Device information';

  @override
  String get sectionServices => 'Services';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldAlias => 'Name in Android';

  @override
  String get fieldAddress => 'MAC address';

  @override
  String get fieldType => 'Device type';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldConnection => 'Connection state';

  @override
  String get fieldManufacturer => 'Manufacturer';

  @override
  String get fieldBattery => 'Battery level';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldFirmware => 'Firmware version';

  @override
  String get fieldSoftware => 'Software version';

  @override
  String get fieldHardware => 'Hardware revision';

  @override
  String get fieldSerial => 'Serial number';

  @override
  String batteryPercent(int level) {
    return '$level %';
  }

  @override
  String get manufacturerFromDevice => 'reported by the device';

  @override
  String get manufacturerFromName => 'derived from the device name';

  @override
  String get readingDeviceData => 'Reading device data…';

  @override
  String get readAgain => 'Read again';

  @override
  String get gattNotSupported =>
      'Classic Bluetooth device: battery and firmware are only shown if the device reports them to Android.';

  @override
  String get gattTimeout =>
      'The device did not answer in time. Make sure it is switched on and nearby.';

  @override
  String gattFailed(String code) {
    return 'Could not read all data over Bluetooth Low Energy ($code).';
  }

  @override
  String get noServices => 'No services known';

  @override
  String get typeClassic => 'Classic';

  @override
  String get typeLe => 'Bluetooth Low Energy';

  @override
  String get typeDual => 'Dual mode (Classic + LE)';

  @override
  String get typeUnknown => 'Unknown';

  @override
  String get categoryAudio => 'Audio';

  @override
  String get categoryComputer => 'Computer';

  @override
  String get categoryPhone => 'Phone';

  @override
  String get categoryWearable => 'Wearable';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryImaging => 'Imaging';

  @override
  String get categoryToy => 'Toy';

  @override
  String get categoryNetworking => 'Networking';

  @override
  String get categoryGamepad => 'Game controller';

  @override
  String get categoryKeyboard => 'Keyboard';

  @override
  String get categoryMouse => 'Mouse';

  @override
  String get categoryPeripheral => 'Input device';

  @override
  String get categoryUnknown => 'Other';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get themeTitle => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No devices stored yet';

  @override
  String get historyEmptyHint =>
      'Every device that appears in the device list is saved here, so you can look it up later even when it is not connected.';

  @override
  String firmwareShort(String version) {
    return 'FW $version';
  }

  @override
  String lastSeen(String date) {
    return 'Last seen: $date';
  }

  @override
  String get fieldFirstSeen => 'First seen';

  @override
  String get fieldLastSeen => 'Last seen';

  @override
  String get fieldLastConnected => 'Last connected';

  @override
  String get storedDataHint =>
      'This device is not paired at the moment. The values below were stored when it was last seen.';

  @override
  String get permissionHistoryHint =>
      'Devices that were already stored stay visible in the history.';

  @override
  String get deleteFromHistory => 'Remove from history';

  @override
  String deleteFromHistoryConfirm(String name) {
    return 'Remove $name from the history?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Remove';

  @override
  String get sectionFirmware => 'Firmware';

  @override
  String get fieldInstalledVersion => 'Installed version';

  @override
  String get fieldLatestVersion => 'Latest version';

  @override
  String get fieldReleaseDate => 'Released';

  @override
  String get fieldLastCheck => 'Last check';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkAllForUpdates => 'Check all devices for updates';

  @override
  String get enterVersionManually => 'Enter installed version';

  @override
  String get enterVersionHint =>
      'e.g. 1.2.0 – you find it in the manufacturer app';

  @override
  String get save => 'Save';

  @override
  String get firmwareUpToDate => 'Up to date';

  @override
  String firmwareUpdateAvailable(String version) {
    return 'Update available: $version';
  }

  @override
  String firmwareUnsupported(String list) {
    return 'Manufacturer not supported. Supported: $list';
  }

  @override
  String get firmwareUnknownManufacturer =>
      'Manufacturer unknown, so the firmware cannot be checked.';

  @override
  String get firmwareUnknownInstalled =>
      'The device does not report its firmware version. Enter it to compare.';

  @override
  String get firmwareNoCatalogEntry =>
      'No firmware information for this model yet.';

  @override
  String get firmwareOffline =>
      'No internet connection. The firmware check is unavailable, but the device list and history keep working.';

  @override
  String get firmwareNotConfigured =>
      'The firmware database is not configured in this build.';

  @override
  String firmwareError(String message) {
    return 'Firmware check failed: $message';
  }

  @override
  String get firmwareNotChecked => 'Not checked yet';

  @override
  String firmwareCheckDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates available',
      one: '1 update available',
      zero: 'no updates available',
    );
    return 'Firmware check finished: $_temp0.';
  }

  @override
  String notificationFirmwareTitle(String device) {
    return 'New firmware for $device';
  }

  @override
  String notificationFirmwareBody(String latest, String installed) {
    return 'Version $latest is available (installed: $installed).';
  }

  @override
  String notificationFirmwareBodyShort(String latest) {
    return 'Version $latest is available.';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsExplanation =>
      'BT Inspector notifies you when new firmware is available for one of your devices.';

  @override
  String get notificationsDeniedConsequence =>
      'If you deny it, you get no notifications. Available updates are still shown in the app.';

  @override
  String get notificationsAllowed => 'Notifications are allowed.';

  @override
  String get notificationsDenied => 'Notifications are not allowed.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notNow => 'Not now';

  @override
  String get rename => 'Rename';

  @override
  String get renameHint => 'Leave empty to use the device name';

  @override
  String get fieldCustomName => 'Your name for it';

  @override
  String get addFavorite => 'Mark as favourite';

  @override
  String get removeFavorite => 'Remove from favourites';

  @override
  String get searchHint => 'Search name, address, manufacturer';

  @override
  String get filterConnected => 'Connected';

  @override
  String sortBy(String order) {
    return 'Sort: $order';
  }

  @override
  String get sortConnected => 'Connected first';

  @override
  String get sortName => 'Name';

  @override
  String get sortType => 'Type';

  @override
  String get sortLastSeen => 'Last seen';

  @override
  String get noMatches => 'No devices match your search or filter.';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String notificationBatteryTitle(String device) {
    return '$device: battery low';
  }

  @override
  String notificationBatteryBody(int level) {
    return 'Only $level % left. Charge it soon.';
  }

  @override
  String get lowBatteryWarning => 'Low battery warning';

  @override
  String lowBatteryWarningHint(int percent) {
    return 'Notify when a device drops below $percent %.';
  }

  @override
  String get lowBatteryThreshold => 'Warn below';

  @override
  String get export => 'Export history';

  @override
  String get exportCsv => 'Export as CSV';

  @override
  String get exportJson => 'Export as JSON';

  @override
  String get exportSubject => 'BT Inspector device history';

  @override
  String exportFailed(String message) {
    return 'Export failed: $message';
  }

  @override
  String get scanTitle => 'Nearby';

  @override
  String get startScan => 'Scan';

  @override
  String get stopScan => 'Stop';

  @override
  String get scanning => 'Searching for devices…';

  @override
  String get scanEmpty => 'No scan yet';

  @override
  String get scanEmptyHint =>
      'Tap Scan to search for Bluetooth Low Energy devices nearby. The scan stops after 30 seconds.';

  @override
  String scanFailed(String code) {
    return 'Scan failed ($code).';
  }

  @override
  String get unknownDevice => 'Unknown device';

  @override
  String rssiValue(int rssi) {
    return '$rssi dBm';
  }

  @override
  String get findDevice => 'Find device';

  @override
  String findTitle(String device) {
    return 'Find $device';
  }

  @override
  String get findSearching => 'Looking for the signal…';

  @override
  String get findLost => 'Signal lost';

  @override
  String get findVeryClose => 'Very close';

  @override
  String get findNear => 'Near';

  @override
  String get findFar => 'Far';

  @override
  String get findVeryFar => 'Very far';

  @override
  String findDistance(String meters) {
    return 'about $meters m';
  }

  @override
  String get findHint =>
      'Walk around: the circle grows and turns green as you get closer. Works with devices that send Bluetooth Low Energy signals; many devices stop sending while they are connected.';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';
}
