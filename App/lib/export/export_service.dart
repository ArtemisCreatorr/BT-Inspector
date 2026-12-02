import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../storage/stored_device.dart';
import 'history_exporter.dart';

/// FR-13: writes the history into a file in the app's documents folder and offers it
/// through the Android share sheet (save to Files / Drive, send by mail, ...).
class ExportService {
  const ExportService();

  Future<File> writeFile(
    List<StoredDevice> devices,
    ExportFormat format,
  ) async {
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .substring(0, 19)
        .replaceAll(':', '-');
    final file = File(
      p.join(dir.path, 'bt_inspector_history_$stamp.${format.extension}'),
    );
    return file.writeAsString(HistoryExporter.export(devices, format));
  }

  Future<File> exportAndShare(
    List<StoredDevice> devices,
    ExportFormat format, {
    String? subject,
  }) async {
    final file = await writeFile(devices, format);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: format.mimeType)],
        subject: subject,
      ),
    );
    return file;
  }
}
