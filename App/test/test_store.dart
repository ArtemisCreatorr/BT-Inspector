import 'package:bt_inspector/storage/device_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens a [DeviceStore] on an in-memory SQLite database.
Future<DeviceStore> openTestStore() {
  sqfliteFfiInit();
  return DeviceStore.open(
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
  );
}
