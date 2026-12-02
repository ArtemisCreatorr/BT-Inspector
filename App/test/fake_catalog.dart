import 'package:bt_inspector/firmware/firmware_catalog.dart';

class FakeCatalog implements FirmwareCatalog {
  FakeCatalog(this.releases);

  final List<FirmwareRelease> releases;
  CatalogErrorKind? failWith;
  int requests = 0;

  @override
  Future<List<FirmwareRelease>> releasesFor(String manufacturerId) async {
    requests++;
    if (failWith != null) throw FirmwareCatalogException(failWith!);
    return releases.where((r) => r.manufacturer == manufacturerId).toList();
  }
}

FirmwareRelease release(String manufacturer, String model, String version) =>
    FirmwareRelease(manufacturer: manufacturer, model: model, version: version);
