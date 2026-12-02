import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'BT Inspector'**
  String get appTitle;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesTitle;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'not available'**
  String get notAvailable;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @noPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'No paired devices found. Pair a device in the Android Bluetooth settings first.'**
  String get noPairedDevices;

  /// No description provided for @openBluetoothSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Bluetooth settings'**
  String get openBluetoothSettings;

  /// No description provided for @bluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is turned off'**
  String get bluetoothOff;

  /// No description provided for @bluetoothOffHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth to see your paired devices.'**
  String get bluetoothOffHint;

  /// No description provided for @bluetoothUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This phone has no Bluetooth adapter.'**
  String get bluetoothUnavailable;

  /// No description provided for @errorLoadingDevices.
  ///
  /// In en, this message translates to:
  /// **'Could not load devices: {message}'**
  String errorLoadingDevices(String message);

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission needed'**
  String get permissionTitle;

  /// No description provided for @permissionExplanation.
  ///
  /// In en, this message translates to:
  /// **'BT Inspector needs the \"Nearby devices\" permission to list your paired Bluetooth devices and to read their battery level and firmware version.'**
  String get permissionExplanation;

  /// No description provided for @permissionDeniedConsequence.
  ///
  /// In en, this message translates to:
  /// **'If you deny it, the device list stays empty and no data can be read from your devices.'**
  String get permissionDeniedConsequence;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant permission'**
  String get grantPermission;

  /// No description provided for @permissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'The permission was denied permanently. You can turn it on in the app settings.'**
  String get permissionPermanentlyDenied;

  /// No description provided for @openAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get openAppSettings;

  /// No description provided for @deviceDetails.
  ///
  /// In en, this message translates to:
  /// **'Device details'**
  String get deviceDetails;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @sectionDeviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device information'**
  String get sectionDeviceInfo;

  /// No description provided for @sectionServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get sectionServices;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldAlias.
  ///
  /// In en, this message translates to:
  /// **'Name in Android'**
  String get fieldAlias;

  /// No description provided for @fieldAddress.
  ///
  /// In en, this message translates to:
  /// **'MAC address'**
  String get fieldAddress;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Device type'**
  String get fieldType;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection state'**
  String get fieldConnection;

  /// No description provided for @fieldManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get fieldManufacturer;

  /// No description provided for @fieldBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery level'**
  String get fieldBattery;

  /// No description provided for @fieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// No description provided for @fieldFirmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware version'**
  String get fieldFirmware;

  /// No description provided for @fieldSoftware.
  ///
  /// In en, this message translates to:
  /// **'Software version'**
  String get fieldSoftware;

  /// No description provided for @fieldHardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware revision'**
  String get fieldHardware;

  /// No description provided for @fieldSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get fieldSerial;

  /// No description provided for @batteryPercent.
  ///
  /// In en, this message translates to:
  /// **'{level} %'**
  String batteryPercent(int level);

  /// No description provided for @manufacturerFromDevice.
  ///
  /// In en, this message translates to:
  /// **'reported by the device'**
  String get manufacturerFromDevice;

  /// No description provided for @manufacturerFromName.
  ///
  /// In en, this message translates to:
  /// **'derived from the device name'**
  String get manufacturerFromName;

  /// No description provided for @readingDeviceData.
  ///
  /// In en, this message translates to:
  /// **'Reading device data…'**
  String get readingDeviceData;

  /// No description provided for @readAgain.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get readAgain;

  /// No description provided for @gattNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Classic Bluetooth device: battery and firmware are only shown if the device reports them to Android.'**
  String get gattNotSupported;

  /// No description provided for @gattTimeout.
  ///
  /// In en, this message translates to:
  /// **'The device did not answer in time. Make sure it is switched on and nearby.'**
  String get gattTimeout;

  /// No description provided for @gattFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read all data over Bluetooth Low Energy ({code}).'**
  String gattFailed(String code);

  /// No description provided for @noServices.
  ///
  /// In en, this message translates to:
  /// **'No services known'**
  String get noServices;

  /// No description provided for @typeClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get typeClassic;

  /// No description provided for @typeLe.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Low Energy'**
  String get typeLe;

  /// No description provided for @typeDual.
  ///
  /// In en, this message translates to:
  /// **'Dual mode (Classic + LE)'**
  String get typeDual;

  /// No description provided for @typeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get typeUnknown;

  /// No description provided for @categoryAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get categoryAudio;

  /// No description provided for @categoryComputer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get categoryComputer;

  /// No description provided for @categoryPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get categoryPhone;

  /// No description provided for @categoryWearable.
  ///
  /// In en, this message translates to:
  /// **'Wearable'**
  String get categoryWearable;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryImaging.
  ///
  /// In en, this message translates to:
  /// **'Imaging'**
  String get categoryImaging;

  /// No description provided for @categoryToy.
  ///
  /// In en, this message translates to:
  /// **'Toy'**
  String get categoryToy;

  /// No description provided for @categoryNetworking.
  ///
  /// In en, this message translates to:
  /// **'Networking'**
  String get categoryNetworking;

  /// No description provided for @categoryGamepad.
  ///
  /// In en, this message translates to:
  /// **'Game controller'**
  String get categoryGamepad;

  /// No description provided for @categoryKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get categoryKeyboard;

  /// No description provided for @categoryMouse.
  ///
  /// In en, this message translates to:
  /// **'Mouse'**
  String get categoryMouse;

  /// No description provided for @categoryPeripheral.
  ///
  /// In en, this message translates to:
  /// **'Input device'**
  String get categoryPeripheral;

  /// No description provided for @categoryUnknown.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryUnknown;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices stored yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Every device that appears in the device list is saved here, so you can look it up later even when it is not connected.'**
  String get historyEmptyHint;

  /// No description provided for @firmwareShort.
  ///
  /// In en, this message translates to:
  /// **'FW {version}'**
  String firmwareShort(String version);

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen: {date}'**
  String lastSeen(String date);

  /// No description provided for @fieldFirstSeen.
  ///
  /// In en, this message translates to:
  /// **'First seen'**
  String get fieldFirstSeen;

  /// No description provided for @fieldLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get fieldLastSeen;

  /// No description provided for @fieldLastConnected.
  ///
  /// In en, this message translates to:
  /// **'Last connected'**
  String get fieldLastConnected;

  /// No description provided for @storedDataHint.
  ///
  /// In en, this message translates to:
  /// **'This device is not paired at the moment. The values below were stored when it was last seen.'**
  String get storedDataHint;

  /// No description provided for @permissionHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Devices that were already stored stay visible in the history.'**
  String get permissionHistoryHint;

  /// No description provided for @deleteFromHistory.
  ///
  /// In en, this message translates to:
  /// **'Remove from history'**
  String get deleteFromHistory;

  /// No description provided for @deleteFromHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the history?'**
  String deleteFromHistoryConfirm(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get delete;

  /// No description provided for @sectionFirmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get sectionFirmware;

  /// No description provided for @fieldInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed version'**
  String get fieldInstalledVersion;

  /// No description provided for @fieldLatestVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get fieldLatestVersion;

  /// No description provided for @fieldReleaseDate.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get fieldReleaseDate;

  /// No description provided for @fieldLastCheck.
  ///
  /// In en, this message translates to:
  /// **'Last check'**
  String get fieldLastCheck;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @checkAllForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check all devices for updates'**
  String get checkAllForUpdates;

  /// No description provided for @enterVersionManually.
  ///
  /// In en, this message translates to:
  /// **'Enter installed version'**
  String get enterVersionManually;

  /// No description provided for @enterVersionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1.2.0 – you find it in the manufacturer app'**
  String get enterVersionHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @firmwareUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get firmwareUpToDate;

  /// No description provided for @firmwareUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available: {version}'**
  String firmwareUpdateAvailable(String version);

  /// No description provided for @firmwareUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer not supported. Supported: {list}'**
  String firmwareUnsupported(String list);

  /// No description provided for @firmwareUnknownManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer unknown, so the firmware cannot be checked.'**
  String get firmwareUnknownManufacturer;

  /// No description provided for @firmwareUnknownInstalled.
  ///
  /// In en, this message translates to:
  /// **'The device does not report its firmware version. Enter it to compare.'**
  String get firmwareUnknownInstalled;

  /// No description provided for @firmwareNoCatalogEntry.
  ///
  /// In en, this message translates to:
  /// **'No firmware information for this model yet.'**
  String get firmwareNoCatalogEntry;

  /// No description provided for @firmwareOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The firmware check is unavailable, but the device list and history keep working.'**
  String get firmwareOffline;

  /// No description provided for @firmwareNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The firmware database is not configured in this build.'**
  String get firmwareNotConfigured;

  /// No description provided for @firmwareError.
  ///
  /// In en, this message translates to:
  /// **'Firmware check failed: {message}'**
  String firmwareError(String message);

  /// No description provided for @firmwareNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get firmwareNotChecked;

  /// No description provided for @firmwareCheckDone.
  ///
  /// In en, this message translates to:
  /// **'Firmware check finished: {count, plural, =0{no updates available} =1{1 update available} other{{count} updates available}}.'**
  String firmwareCheckDone(int count);

  /// No description provided for @notificationFirmwareTitle.
  ///
  /// In en, this message translates to:
  /// **'New firmware for {device}'**
  String notificationFirmwareTitle(String device);

  /// No description provided for @notificationFirmwareBody.
  ///
  /// In en, this message translates to:
  /// **'Version {latest} is available (installed: {installed}).'**
  String notificationFirmwareBody(String latest, String installed);

  /// No description provided for @notificationFirmwareBodyShort.
  ///
  /// In en, this message translates to:
  /// **'Version {latest} is available.'**
  String notificationFirmwareBodyShort(String latest);

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsExplanation.
  ///
  /// In en, this message translates to:
  /// **'BT Inspector notifies you when new firmware is available for one of your devices.'**
  String get notificationsExplanation;

  /// No description provided for @notificationsDeniedConsequence.
  ///
  /// In en, this message translates to:
  /// **'If you deny it, you get no notifications. Available updates are still shown in the app.'**
  String get notificationsDeniedConsequence;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed.'**
  String get notificationsAllowed;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed.'**
  String get notificationsDenied;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @renameHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the device name'**
  String get renameHint;

  /// No description provided for @fieldCustomName.
  ///
  /// In en, this message translates to:
  /// **'Your name for it'**
  String get fieldCustomName;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Mark as favourite'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFavorite;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, address, manufacturer'**
  String get searchHint;

  /// No description provided for @filterConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get filterConnected;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort: {order}'**
  String sortBy(String order);

  /// No description provided for @sortConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected first'**
  String get sortConnected;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sortType;

  /// No description provided for @sortLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get sortLastSeen;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No devices match your search or filter.'**
  String get noMatches;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear filter'**
  String get clearFilter;

  /// No description provided for @notificationBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'{device}: battery low'**
  String notificationBatteryTitle(String device);

  /// No description provided for @notificationBatteryBody.
  ///
  /// In en, this message translates to:
  /// **'Only {level} % left. Charge it soon.'**
  String notificationBatteryBody(int level);

  /// No description provided for @lowBatteryWarning.
  ///
  /// In en, this message translates to:
  /// **'Low battery warning'**
  String get lowBatteryWarning;

  /// No description provided for @lowBatteryWarningHint.
  ///
  /// In en, this message translates to:
  /// **'Notify when a device drops below {percent} %.'**
  String lowBatteryWarningHint(int percent);

  /// No description provided for @lowBatteryThreshold.
  ///
  /// In en, this message translates to:
  /// **'Warn below'**
  String get lowBatteryThreshold;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export history'**
  String get export;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportCsv;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'Export as JSON'**
  String get exportJson;

  /// No description provided for @exportSubject.
  ///
  /// In en, this message translates to:
  /// **'BT Inspector device history'**
  String get exportSubject;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {message}'**
  String exportFailed(String message);

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get scanTitle;

  /// No description provided for @startScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get startScan;

  /// No description provided for @stopScan.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopScan;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get scanning;

  /// No description provided for @scanEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scan yet'**
  String get scanEmpty;

  /// No description provided for @scanEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Scan to search for Bluetooth Low Energy devices nearby. The scan stops after 30 seconds.'**
  String get scanEmptyHint;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Scan failed ({code}).'**
  String scanFailed(String code);

  /// No description provided for @unknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get unknownDevice;

  /// No description provided for @rssiValue.
  ///
  /// In en, this message translates to:
  /// **'{rssi} dBm'**
  String rssiValue(int rssi);

  /// No description provided for @findDevice.
  ///
  /// In en, this message translates to:
  /// **'Find device'**
  String get findDevice;

  /// No description provided for @findTitle.
  ///
  /// In en, this message translates to:
  /// **'Find {device}'**
  String findTitle(String device);

  /// No description provided for @findSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for the signal…'**
  String get findSearching;

  /// No description provided for @findLost.
  ///
  /// In en, this message translates to:
  /// **'Signal lost'**
  String get findLost;

  /// No description provided for @findVeryClose.
  ///
  /// In en, this message translates to:
  /// **'Very close'**
  String get findVeryClose;

  /// No description provided for @findNear.
  ///
  /// In en, this message translates to:
  /// **'Near'**
  String get findNear;

  /// No description provided for @findFar.
  ///
  /// In en, this message translates to:
  /// **'Far'**
  String get findFar;

  /// No description provided for @findVeryFar.
  ///
  /// In en, this message translates to:
  /// **'Very far'**
  String get findVeryFar;

  /// No description provided for @findDistance.
  ///
  /// In en, this message translates to:
  /// **'about {meters} m'**
  String findDistance(String meters);

  /// No description provided for @findHint.
  ///
  /// In en, this message translates to:
  /// **'Walk around: the circle grows and turns green as you get closer. Works with devices that send Bluetooth Low Energy signals; many devices stop sending while they are connected.'**
  String get findHint;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
