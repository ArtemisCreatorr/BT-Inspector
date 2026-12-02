import 'dart:convert';

import '../storage/stored_device.dart';

enum ExportFormat {
  csv('csv', 'text/csv'),
  json('json', 'application/json');

  const ExportFormat(this.extension, this.mimeType);

  final String extension;
  final String mimeType;
}

/// FR-13: turns the device history into CSV or JSON.
abstract final class HistoryExporter {
  static const _columns = [
    'address',
    'name',
    'custom_name',
    'manufacturer',
    'model',
    'type',
    'category',
    'firmware_version',
    'latest_version',
    'firmware_status',
    'battery_level',
    'favorite',
    'first_seen',
    'last_seen',
    'last_connected',
  ];

  static String export(List<StoredDevice> devices, ExportFormat format) =>
      switch (format) {
        ExportFormat.csv => toCsv(devices),
        ExportFormat.json => toJson(devices),
      };

  /// RFC 4180 CSV with a header row; dates in ISO 8601.
  static String toCsv(List<StoredDevice> devices) {
    final lines = [
      _columns.join(','),
      for (final device in devices)
        _columns.map((c) => _csvField(_row(device)[c])).join(','),
    ];
    return '${lines.join('\r\n')}\r\n';
  }

  static String toJson(List<StoredDevice> devices) =>
      const JsonEncoder.withIndent('  ').convert({
        'exportedAt': DateTime.now().toIso8601String(),
        'devices': [for (final device in devices) _row(device)],
      });

  static Map<String, Object?> _row(StoredDevice d) => {
    'address': d.address,
    'name': d.name,
    'custom_name': d.customName,
    'manufacturer': d.manufacturer,
    'model': d.model,
    'type': d.type.name,
    'category': d.category.name,
    'firmware_version': d.firmwareVersion,
    'latest_version': d.latestVersion,
    'firmware_status': d.firmwareStatus,
    'battery_level': d.batteryLevel,
    'favorite': d.isFavorite,
    'first_seen': d.firstSeen.toIso8601String(),
    'last_seen': d.lastSeen.toIso8601String(),
    'last_connected': d.lastConnected?.toIso8601String(),
  };

  static String _csvField(Object? value) {
    if (value == null) return '';
    final text = '$value';
    final needsQuotes =
        text.contains(',') ||
        text.contains('"') ||
        text.contains('\n') ||
        text.contains('\r');
    return needsQuotes ? '"${text.replaceAll('"', '""')}"' : text;
  }
}
