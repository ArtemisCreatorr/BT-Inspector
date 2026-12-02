// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'BT Inspector';

  @override
  String get devicesTitle => 'Geräte';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get notAvailable => 'nicht verfügbar';

  @override
  String get connected => 'Verbunden';

  @override
  String get notConnected => 'Nicht verbunden';

  @override
  String get noPairedDevices =>
      'Keine gekoppelten Geräte gefunden. Koppeln Sie zuerst ein Gerät in den Bluetooth-Einstellungen von Android.';

  @override
  String get openBluetoothSettings => 'Bluetooth-Einstellungen öffnen';

  @override
  String get bluetoothOff => 'Bluetooth ist ausgeschaltet';

  @override
  String get bluetoothOffHint =>
      'Schalten Sie Bluetooth ein, um Ihre gekoppelten Geräte zu sehen.';

  @override
  String get bluetoothUnavailable => 'Dieses Smartphone hat kein Bluetooth.';

  @override
  String errorLoadingDevices(String message) {
    return 'Geräte konnten nicht geladen werden: $message';
  }

  @override
  String get permissionTitle => 'Bluetooth-Berechtigung benötigt';

  @override
  String get permissionExplanation =>
      'BT Inspector benötigt die Berechtigung „Geräte in der Nähe“, um Ihre gekoppelten Bluetooth-Geräte aufzulisten und deren Akkustand und Firmware-Version auszulesen.';

  @override
  String get permissionDeniedConsequence =>
      'Wenn Sie sie ablehnen, bleibt die Geräteliste leer und es können keine Daten von Ihren Geräten gelesen werden.';

  @override
  String get grantPermission => 'Berechtigung erteilen';

  @override
  String get permissionPermanentlyDenied =>
      'Die Berechtigung wurde dauerhaft abgelehnt. Sie können sie in den App-Einstellungen aktivieren.';

  @override
  String get openAppSettings => 'App-Einstellungen öffnen';

  @override
  String get deviceDetails => 'Gerätedetails';

  @override
  String get sectionGeneral => 'Allgemein';

  @override
  String get sectionDeviceInfo => 'Geräteinformationen';

  @override
  String get sectionServices => 'Dienste';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldAlias => 'Name in Android';

  @override
  String get fieldAddress => 'MAC-Adresse';

  @override
  String get fieldType => 'Gerätetyp';

  @override
  String get fieldCategory => 'Kategorie';

  @override
  String get fieldConnection => 'Verbindungsstatus';

  @override
  String get fieldManufacturer => 'Hersteller';

  @override
  String get fieldBattery => 'Akkustand';

  @override
  String get fieldModel => 'Modell';

  @override
  String get fieldFirmware => 'Firmware-Version';

  @override
  String get fieldSoftware => 'Software-Version';

  @override
  String get fieldHardware => 'Hardware-Revision';

  @override
  String get fieldSerial => 'Seriennummer';

  @override
  String batteryPercent(int level) {
    return '$level %';
  }

  @override
  String get manufacturerFromDevice => 'vom Gerät gemeldet';

  @override
  String get manufacturerFromName => 'aus dem Gerätenamen abgeleitet';

  @override
  String get readingDeviceData => 'Gerätedaten werden gelesen…';

  @override
  String get readAgain => 'Erneut lesen';

  @override
  String get gattNotSupported =>
      'Klassisches Bluetooth-Gerät: Akku und Firmware werden nur angezeigt, wenn das Gerät sie an Android meldet.';

  @override
  String get gattTimeout =>
      'Das Gerät hat nicht rechtzeitig geantwortet. Stellen Sie sicher, dass es eingeschaltet und in der Nähe ist.';

  @override
  String gattFailed(String code) {
    return 'Nicht alle Daten konnten über Bluetooth Low Energy gelesen werden ($code).';
  }

  @override
  String get noServices => 'Keine Dienste bekannt';

  @override
  String get typeClassic => 'Klassisch';

  @override
  String get typeLe => 'Bluetooth Low Energy';

  @override
  String get typeDual => 'Dual-Modus (Klassisch + LE)';

  @override
  String get typeUnknown => 'Unbekannt';

  @override
  String get categoryAudio => 'Audio';

  @override
  String get categoryComputer => 'Computer';

  @override
  String get categoryPhone => 'Telefon';

  @override
  String get categoryWearable => 'Wearable';

  @override
  String get categoryHealth => 'Gesundheit';

  @override
  String get categoryImaging => 'Bildgebung';

  @override
  String get categoryToy => 'Spielzeug';

  @override
  String get categoryNetworking => 'Netzwerk';

  @override
  String get categoryGamepad => 'Controller';

  @override
  String get categoryKeyboard => 'Tastatur';

  @override
  String get categoryMouse => 'Maus';

  @override
  String get categoryPeripheral => 'Eingabegerät';

  @override
  String get categoryUnknown => 'Sonstiges';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get themeTitle => 'Darstellung';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get historyEmpty => 'Noch keine Geräte gespeichert';

  @override
  String get historyEmptyHint =>
      'Jedes Gerät aus der Geräteliste wird hier gespeichert, sodass Sie es später nachschlagen können, auch wenn es nicht verbunden ist.';

  @override
  String firmwareShort(String version) {
    return 'FW $version';
  }

  @override
  String lastSeen(String date) {
    return 'Zuletzt gesehen: $date';
  }

  @override
  String get fieldFirstSeen => 'Zuerst gesehen';

  @override
  String get fieldLastSeen => 'Zuletzt gesehen';

  @override
  String get fieldLastConnected => 'Zuletzt verbunden';

  @override
  String get storedDataHint =>
      'Dieses Gerät ist gerade nicht gekoppelt. Die folgenden Werte wurden gespeichert, als es zuletzt gesehen wurde.';

  @override
  String get permissionHistoryHint =>
      'Bereits gespeicherte Geräte bleiben im Verlauf sichtbar.';

  @override
  String get deleteFromHistory => 'Aus dem Verlauf entfernen';

  @override
  String deleteFromHistoryConfirm(String name) {
    return '$name aus dem Verlauf entfernen?';
  }

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Entfernen';

  @override
  String get sectionFirmware => 'Firmware';

  @override
  String get fieldInstalledVersion => 'Installierte Version';

  @override
  String get fieldLatestVersion => 'Neueste Version';

  @override
  String get fieldReleaseDate => 'Veröffentlicht';

  @override
  String get fieldLastCheck => 'Letzte Prüfung';

  @override
  String get checkForUpdates => 'Nach Updates suchen';

  @override
  String get checkAllForUpdates => 'Alle Geräte auf Updates prüfen';

  @override
  String get enterVersionManually => 'Installierte Version eingeben';

  @override
  String get enterVersionHint =>
      'z. B. 1.2.0 – steht in der App des Herstellers';

  @override
  String get save => 'Speichern';

  @override
  String get firmwareUpToDate => 'Aktuell';

  @override
  String firmwareUpdateAvailable(String version) {
    return 'Update verfügbar: $version';
  }

  @override
  String firmwareUnsupported(String list) {
    return 'Hersteller wird nicht unterstützt. Unterstützt: $list';
  }

  @override
  String get firmwareUnknownManufacturer =>
      'Hersteller unbekannt, daher kann die Firmware nicht geprüft werden.';

  @override
  String get firmwareUnknownInstalled =>
      'Das Gerät meldet seine Firmware-Version nicht. Geben Sie sie zum Vergleichen ein.';

  @override
  String get firmwareNoCatalogEntry =>
      'Für dieses Modell gibt es noch keine Firmware-Informationen.';

  @override
  String get firmwareOffline =>
      'Keine Internetverbindung. Die Firmware-Prüfung ist nicht verfügbar, Geräteliste und Verlauf funktionieren weiterhin.';

  @override
  String get firmwareNotConfigured =>
      'Die Firmware-Datenbank ist in diesem Build nicht konfiguriert.';

  @override
  String firmwareError(String message) {
    return 'Firmware-Prüfung fehlgeschlagen: $message';
  }

  @override
  String get firmwareNotChecked => 'Noch nicht geprüft';

  @override
  String firmwareCheckDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Updates verfügbar',
      one: '1 Update verfügbar',
      zero: 'keine Updates verfügbar',
    );
    return 'Firmware-Prüfung abgeschlossen: $_temp0.';
  }

  @override
  String notificationFirmwareTitle(String device) {
    return 'Neue Firmware für $device';
  }

  @override
  String notificationFirmwareBody(String latest, String installed) {
    return 'Version $latest ist verfügbar (installiert: $installed).';
  }

  @override
  String notificationFirmwareBodyShort(String latest) {
    return 'Version $latest ist verfügbar.';
  }

  @override
  String get notificationsTitle => 'Benachrichtigungen';

  @override
  String get notificationsExplanation =>
      'BT Inspector benachrichtigt Sie, wenn für eines Ihrer Geräte neue Firmware verfügbar ist.';

  @override
  String get notificationsDeniedConsequence =>
      'Wenn Sie ablehnen, erhalten Sie keine Benachrichtigungen. Verfügbare Updates werden weiterhin in der App angezeigt.';

  @override
  String get notificationsAllowed => 'Benachrichtigungen sind erlaubt.';

  @override
  String get notificationsDenied => 'Benachrichtigungen sind nicht erlaubt.';

  @override
  String get allowNotifications => 'Benachrichtigungen erlauben';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get rename => 'Umbenennen';

  @override
  String get renameHint => 'Leer lassen, um den Gerätenamen zu verwenden';

  @override
  String get fieldCustomName => 'Ihr Name dafür';

  @override
  String get addFavorite => 'Als Favorit markieren';

  @override
  String get removeFavorite => 'Aus Favoriten entfernen';

  @override
  String get searchHint => 'Name, Adresse, Hersteller suchen';

  @override
  String get filterConnected => 'Verbunden';

  @override
  String sortBy(String order) {
    return 'Sortierung: $order';
  }

  @override
  String get sortConnected => 'Verbundene zuerst';

  @override
  String get sortName => 'Name';

  @override
  String get sortType => 'Typ';

  @override
  String get sortLastSeen => 'Zuletzt gesehen';

  @override
  String get noMatches =>
      'Keine Geräte passen zu Ihrer Suche oder Ihrem Filter.';

  @override
  String get clearFilter => 'Filter zurücksetzen';

  @override
  String notificationBatteryTitle(String device) {
    return '$device: Akku schwach';
  }

  @override
  String notificationBatteryBody(int level) {
    return 'Nur noch $level %. Bitte bald aufladen.';
  }

  @override
  String get lowBatteryWarning => 'Warnung bei schwachem Akku';

  @override
  String lowBatteryWarningHint(int percent) {
    return 'Benachrichtigen, wenn ein Gerät unter $percent % fällt.';
  }

  @override
  String get lowBatteryThreshold => 'Warnen unter';

  @override
  String get export => 'Verlauf exportieren';

  @override
  String get exportCsv => 'Als CSV exportieren';

  @override
  String get exportJson => 'Als JSON exportieren';

  @override
  String get exportSubject => 'BT Inspector Geräteverlauf';

  @override
  String exportFailed(String message) {
    return 'Export fehlgeschlagen: $message';
  }

  @override
  String get scanTitle => 'In der Nähe';

  @override
  String get startScan => 'Suchen';

  @override
  String get stopScan => 'Stopp';

  @override
  String get scanning => 'Geräte werden gesucht…';

  @override
  String get scanEmpty => 'Noch keine Suche';

  @override
  String get scanEmptyHint =>
      'Tippen Sie auf „Suchen“, um Bluetooth-Low-Energy-Geräte in der Nähe zu finden. Die Suche endet nach 30 Sekunden.';

  @override
  String scanFailed(String code) {
    return 'Suche fehlgeschlagen ($code).';
  }

  @override
  String get unknownDevice => 'Unbekanntes Gerät';

  @override
  String rssiValue(int rssi) {
    return '$rssi dBm';
  }

  @override
  String get findDevice => 'Gerät finden';

  @override
  String findTitle(String device) {
    return '$device finden';
  }

  @override
  String get findSearching => 'Signal wird gesucht…';

  @override
  String get findLost => 'Signal verloren';

  @override
  String get findVeryClose => 'Sehr nah';

  @override
  String get findNear => 'Nah';

  @override
  String get findFar => 'Weit';

  @override
  String get findVeryFar => 'Sehr weit';

  @override
  String findDistance(String meters) {
    return 'etwa $meters m';
  }

  @override
  String get findHint =>
      'Gehen Sie umher: Der Kreis wird größer und grün, je näher Sie kommen. Funktioniert mit Geräten, die Bluetooth-Low-Energy-Signale senden; viele Geräte senden nicht, solange sie verbunden sind.';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';
}
