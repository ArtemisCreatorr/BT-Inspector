import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../bluetooth/bt_device.dart';
import 'stored_device.dart';

/// SQLite storage of every device the app has seen (FR-05).
///
/// Keeps an in-memory copy of all rows so the history screen can be rebuilt synchronously,
/// and notifies listeners after every write.
class DeviceStore extends ChangeNotifier {
  DeviceStore._(this._db);

  static const _fileName = 'devices.db';
  static const _version = 4;
  static const _table = 'devices';

  final Database _db;
  List<StoredDevice> _devices = const [];

  /// All stored devices, favourites first, then most recently seen first.
  List<StoredDevice> get devices => _devices;

  static Future<DeviceStore> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath =
        path ?? p.join(await dbFactory.getDatabasesPath(), _fileName);
    final db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    final store = DeviceStore._(db);
    await store._reload();
    return store;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        address          TEXT PRIMARY KEY,
        name             TEXT,
        manufacturer     TEXT,
        model            TEXT,
        device_type      TEXT,
        category         TEXT,
        firmware_version TEXT,
        battery_level    INTEGER,
        first_seen       INTEGER NOT NULL,
        last_seen        INTEGER NOT NULL,
        last_connected   INTEGER
      )
    ''');
    await _onUpgrade(db, 1, version);
  }

  /// Schema changes of later versions go here, one `if (from < n)` block per version.
  static Future<void> _onUpgrade(Database db, int from, int to) async {
    if (from < 2) {
      // Result of the last firmware check (FR-03).
      await db.execute('ALTER TABLE $_table ADD COLUMN latest_version TEXT');
      await db.execute('ALTER TABLE $_table ADD COLUMN firmware_status TEXT');
      await db.execute(
        'ALTER TABLE $_table ADD COLUMN firmware_checked_at INTEGER',
      );
    }
    if (from < 3) {
      // Firmware version the user was last notified about (FR-04).
      await db.execute('ALTER TABLE $_table ADD COLUMN notified_version TEXT');
    }
    if (from < 4) {
      // Custom name and favourites (FR-07).
      await db.execute('ALTER TABLE $_table ADD COLUMN custom_name TEXT');
      await db.execute(
        'ALTER TABLE $_table ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  StoredDevice? byAddress(String address) {
    for (final device in _devices) {
      if (device.address == address) return device;
    }
    return null;
  }

  /// Saves the devices of the latest paired-device list. Existing values are kept when
  /// the new list does not know them (e.g. a device without a name).
  Future<void> saveSeen(Iterable<BtDevice> devices, {DateTime? now}) async {
    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final batch = _db.batch();
    for (final device in devices) {
      batch.rawInsert(
        '''
        INSERT INTO $_table
          (address, name, device_type, category, battery_level,
           first_seen, last_seen, last_connected)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(address) DO UPDATE SET
          name           = COALESCE(excluded.name, name),
          device_type    = CASE WHEN excluded.device_type = 'unknown'
                                THEN device_type ELSE excluded.device_type END,
          category       = CASE WHEN excluded.category = 'unknown'
                                THEN category ELSE excluded.category END,
          battery_level  = COALESCE(excluded.battery_level, battery_level),
          last_seen      = excluded.last_seen,
          last_connected = COALESCE(excluded.last_connected, last_connected)
        ''',
        [
          device.address,
          _nonEmpty(device.alias) ?? _nonEmpty(device.name),
          device.type.name,
          device.category.name,
          device.batteryLevel,
          timestamp,
          timestamp,
          device.connected ? timestamp : null,
        ],
      );
    }
    await batch.commit(noResult: true);
    await _reload();
  }

  /// Stores values read from the device itself. Only known values overwrite stored ones.
  Future<void> saveDetails(
    String address, {
    String? manufacturer,
    String? model,
    String? firmwareVersion,
    int? batteryLevel,
  }) async {
    final values = <String, Object?>{
      'manufacturer': ?_nonEmpty(manufacturer),
      'model': ?_nonEmpty(model),
      'firmware_version': ?_nonEmpty(firmwareVersion),
      'battery_level': ?batteryLevel,
    };
    if (values.isEmpty) return;
    await _db.update(
      _table,
      values,
      where: 'address = ?',
      whereArgs: [address],
    );
    await _reload();
  }

  /// Remembers the result of a firmware check.
  Future<void> saveFirmwareCheck(
    String address, {
    required String status,
    String? latestVersion,
    required DateTime checkedAt,
  }) async {
    await _db.update(
      _table,
      {
        'firmware_status': status,
        'latest_version': latestVersion,
        'firmware_checked_at': checkedAt.millisecondsSinceEpoch,
      },
      where: 'address = ?',
      whereArgs: [address],
    );
    await _reload();
  }

  /// Remembers that the user was notified about [version], so it is notified only once.
  Future<void> saveNotifiedVersion(String address, String version) async {
    await _db.update(
      _table,
      {'notified_version': version},
      where: 'address = ?',
      whereArgs: [address],
    );
    await _reload();
  }

  /// FR-07: a name chosen by the user; null or empty restores the device name.
  Future<void> setCustomName(String address, String? name) async {
    await _db.update(
      _table,
      {'custom_name': _nonEmpty(name)},
      where: 'address = ?',
      whereArgs: [address],
    );
    await _reload();
  }

  /// FR-07: favourites are listed on top.
  Future<void> setFavorite(String address, bool favorite) async {
    await _db.update(
      _table,
      {'is_favorite': favorite ? 1 : 0},
      where: 'address = ?',
      whereArgs: [address],
    );
    await _reload();
  }

  Future<void> delete(String address) async {
    await _db.delete(_table, where: 'address = ?', whereArgs: [address]);
    await _reload();
  }

  Future<void> close() => _db.close();

  Future<void> _reload() async {
    final rows = await _db.query(
      _table,
      orderBy: 'is_favorite DESC, last_seen DESC',
    );
    _devices = rows.map(StoredDevice.fromRow).toList(growable: false);
    notifyListeners();
  }

  static String? _nonEmpty(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();
}
