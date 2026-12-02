import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'firmware_catalog.dart';

/// Reads the latest firmware versions from the `firmware_versions` table of a Supabase
/// project through its REST API (PostgREST). See `supabase/firmware_versions.sql`.
///
/// Results are cached per manufacturer for [cacheDuration] so that checking many devices
/// in a row only causes one request per manufacturer.
class SupabaseFirmwareCatalog implements FirmwareCatalog {
  SupabaseFirmwareCatalog({
    required this.baseUrl,
    required this.anonKey,
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
    this.cacheDuration = const Duration(minutes: 10),
  }) : _client = client ?? http.Client();

  static const table = 'firmware_versions';

  final String baseUrl;
  final String anonKey;
  final Duration timeout;
  final Duration cacheDuration;
  final http.Client _client;
  final Map<String, (DateTime, List<FirmwareRelease>)> _cache = {};

  bool get isConfigured => baseUrl.isNotEmpty && anonKey.isNotEmpty;

  @override
  Future<List<FirmwareRelease>> releasesFor(String manufacturerId) async {
    if (!isConfigured) {
      throw const FirmwareCatalogException(CatalogErrorKind.notConfigured);
    }
    final cached = _cache[manufacturerId];
    if (cached != null &&
        DateTime.now().difference(cached.$1) < cacheDuration) {
      return cached.$2;
    }

    final uri = Uri.parse('$baseUrl/rest/v1/$table').replace(
      queryParameters: {
        'select': 'manufacturer,model,latest_version,release_date,release_notes,download_url',
        'manufacturer': 'eq.$manufacturerId',
      },
    );

    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'apikey': anonKey,
              'Authorization': 'Bearer $anonKey',
              'Accept': 'application/json',
            },
          )
          .timeout(timeout);
    } on SocketException catch (e) {
      throw FirmwareCatalogException(CatalogErrorKind.offline, e.message);
    } on http.ClientException catch (e) {
      throw FirmwareCatalogException(CatalogErrorKind.offline, e.message);
    } on TimeoutException {
      throw const FirmwareCatalogException(CatalogErrorKind.offline, 'timeout');
    }

    if (response.statusCode != 200) {
      throw FirmwareCatalogException(
        CatalogErrorKind.server,
        'HTTP ${response.statusCode}',
      );
    }
    try {
      final rows = (jsonDecode(response.body) as List<Object?>)
          .cast<Map<String, Object?>>();
      final releases = rows
          .map(FirmwareRelease.fromJson)
          .toList(growable: false);
      _cache[manufacturerId] = (DateTime.now(), releases);
      return releases;
    } on Object catch (e) {
      throw FirmwareCatalogException(CatalogErrorKind.server, '$e');
    }
  }
}
