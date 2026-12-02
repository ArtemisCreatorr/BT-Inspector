import 'package:flutter/material.dart';

import '../bluetooth/bt_device.dart';
import '../l10n/generated/app_localizations.dart';

/// Localised labels and icons for Bluetooth enums.
extension BtDeviceTypeLabel on BtDeviceType {
  String label(AppLocalizations l10n) => switch (this) {
    BtDeviceType.classic => l10n.typeClassic,
    BtDeviceType.le => l10n.typeLe,
    BtDeviceType.dual => l10n.typeDual,
    BtDeviceType.unknown => l10n.typeUnknown,
  };
}

extension DeviceCategoryLabel on DeviceCategory {
  String label(AppLocalizations l10n) => switch (this) {
    DeviceCategory.audio => l10n.categoryAudio,
    DeviceCategory.computer => l10n.categoryComputer,
    DeviceCategory.phone => l10n.categoryPhone,
    DeviceCategory.wearable => l10n.categoryWearable,
    DeviceCategory.health => l10n.categoryHealth,
    DeviceCategory.imaging => l10n.categoryImaging,
    DeviceCategory.toy => l10n.categoryToy,
    DeviceCategory.networking => l10n.categoryNetworking,
    DeviceCategory.gamepad => l10n.categoryGamepad,
    DeviceCategory.keyboard => l10n.categoryKeyboard,
    DeviceCategory.mouse => l10n.categoryMouse,
    DeviceCategory.peripheral => l10n.categoryPeripheral,
    DeviceCategory.unknown => l10n.categoryUnknown,
  };

  IconData get icon => switch (this) {
    DeviceCategory.audio => Icons.headphones,
    DeviceCategory.computer => Icons.laptop,
    DeviceCategory.phone => Icons.smartphone,
    DeviceCategory.wearable => Icons.watch,
    DeviceCategory.health => Icons.monitor_heart_outlined,
    DeviceCategory.imaging => Icons.print_outlined,
    DeviceCategory.toy => Icons.toys_outlined,
    DeviceCategory.networking => Icons.router_outlined,
    DeviceCategory.gamepad => Icons.sports_esports,
    DeviceCategory.keyboard => Icons.keyboard,
    DeviceCategory.mouse => Icons.mouse,
    DeviceCategory.peripheral => Icons.devices_other,
    DeviceCategory.unknown => Icons.bluetooth,
  };
}

/// Human readable names for well-known Bluetooth service UUIDs.
const Map<String, String> knownServiceNames = {
  '1800': 'Generic Access',
  '1801': 'Generic Attribute',
  '180a': 'Device Information',
  '180d': 'Heart Rate',
  '180f': 'Battery',
  '1812': 'Human Interface Device',
  '1108': 'Headset',
  '110a': 'Audio Source',
  '110b': 'Audio Sink',
  '110c': 'A/V Remote Control Target',
  '110e': 'A/V Remote Control',
  '111e': 'Handsfree',
  '111f': 'Handsfree Audio Gateway',
  '1124': 'Human Interface Device (Classic)',
  '112f': 'Phonebook Access',
  '1132': 'Message Access',
  '1200': 'PnP Information',
  '184e': 'Audio Stream Control',
  '1850': 'Published Audio Capabilities',
  'fe2c': 'Google Fast Pair',
  'fe95': 'Xiaomi',
  'fee0': 'Xiaomi / Huami',
};

/// Returns a readable name for a 128-bit UUID if it is a known 16-bit Bluetooth UUID.
String? serviceName(String uuid) {
  final lower = uuid.toLowerCase();
  const baseSuffix = '-0000-1000-8000-00805f9b34fb';
  if (lower.length == 36 &&
      lower.startsWith('0000') &&
      lower.endsWith(baseSuffix)) {
    return knownServiceNames[lower.substring(4, 8)];
  }
  return null;
}
