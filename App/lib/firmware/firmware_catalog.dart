/// A firmware version published by a manufacturer, as stored in the online catalog.
class FirmwareRelease {
  const FirmwareRelease({
    required this.manufacturer,
    required this.model,
    required this.version,
    this.releaseDate,
    this.notes,
    this.downloadUrl,
  });

  /// Provider id, e.g. `xiaomi`.
  final String manufacturer;

  /// Model key, or `*` for an entry that applies to all models of the manufacturer.
  final String model;
  final String version;
  final DateTime? releaseDate;
  final String? notes;
  final String? downloadUrl;

  factory FirmwareRelease.fromJson(Map<String, Object?> json) =>
      FirmwareRelease(
        manufacturer: json['manufacturer']! as String,
        model: json['model']! as String,
        version: json['latest_version']! as String,
        releaseDate: DateTime.tryParse(json['release_date'] as String? ?? ''),
        notes: json['release_notes'] as String?,
        downloadUrl: json['download_url'] as String?,
      );
}

enum CatalogErrorKind {
  /// No internet connection (NFR-03).
  offline,

  /// No backend URL / key was configured at build time.
  notConfigured,

  /// The server answered with an error or invalid data.
  server,
}

class FirmwareCatalogException implements Exception {
  const FirmwareCatalogException(this.kind, [this.message]);

  final CatalogErrorKind kind;
  final String? message;

  @override
  String toString() => 'FirmwareCatalogException($kind, $message)';
}

/// Source of the latest known firmware versions (the "API" catalogue topic).
abstract interface class FirmwareCatalog {
  /// All releases known for one manufacturer.
  /// Throws [FirmwareCatalogException] if the catalog cannot be reached.
  Future<List<FirmwareRelease>> releasesFor(String manufacturerId);
}
