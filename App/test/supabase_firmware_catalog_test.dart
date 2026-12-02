import 'dart:convert';
import 'dart:io';

import 'package:bt_inspector/firmware/firmware_catalog.dart';
import 'package:bt_inspector/firmware/supabase_firmware_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Matcher throwsCatalogError(CatalogErrorKind kind) => throwsA(
  isA<FirmwareCatalogException>().having((e) => e.kind, 'kind', kind),
);

void main() {
  SupabaseFirmwareCatalog catalogWith(MockClient client) =>
      SupabaseFirmwareCatalog(
        baseUrl: 'https://example.supabase.co',
        anonKey: 'key',
        client: client,
      );

  test('queries the REST API and parses rows', () async {
    late http.Request request;
    final catalog = catalogWith(
      MockClient((r) async {
        request = r;
        return http.Response(
          jsonEncode([
            {
              'manufacturer': 'kz',
              'model': 'az09',
              'latest_version': '1.2.0',
              'release_date': '2026-06-01',
              'release_notes': 'Fixes',
              'download_url': null,
            },
          ]),
          200,
        );
      }),
    );

    final releases = await catalog.releasesFor('kz');

    expect(request.url.path, '/rest/v1/firmware_versions');
    expect(request.url.queryParameters['manufacturer'], 'eq.kz');
    expect(request.headers['apikey'], 'key');
    expect(releases.single.version, '1.2.0');
    expect(releases.single.releaseDate, DateTime(2026, 6, 1));
  });

  test('caches results per manufacturer', () async {
    var calls = 0;
    final catalog = catalogWith(
      MockClient((_) async {
        calls++;
        return http.Response('[]', 200);
      }),
    );

    await catalog.releasesFor('kz');
    await catalog.releasesFor('kz');

    expect(calls, 1);
  });

  test('maps network errors to offline', () {
    final catalog = catalogWith(
      MockClient((_) async => throw const SocketException('no network')),
    );
    expect(
      catalog.releasesFor('kz'),
      throwsCatalogError(CatalogErrorKind.offline),
    );
  });

  test('maps HTTP errors to server errors', () {
    final catalog = catalogWith(
      MockClient((_) async => http.Response('nope', 401)),
    );
    expect(
      catalog.releasesFor('kz'),
      throwsCatalogError(CatalogErrorKind.server),
    );
  });

  test('is not configured without URL or key', () {
    final catalog = SupabaseFirmwareCatalog(baseUrl: '', anonKey: '');
    expect(
      catalog.releasesFor('kz'),
      throwsCatalogError(CatalogErrorKind.notConfigured),
    );
  });
}
