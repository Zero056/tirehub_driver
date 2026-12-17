import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Durable offline queue of GPS points (survives app restarts and dead zones).
class LocationQueue {
  Database? _db;
  // Browser preview: SQLite is not available, keep the queue in memory.
  final _memory = <String, Map<String, dynamic>>{};

  Future<Database> get _open async => _db ??= await openDatabase(
        p.join(await getDatabasesPath(), 'tirehub_locations.db'),
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE points(
            client_event_id TEXT PRIMARY KEY,
            assignment TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            accuracy REAL, speed REAL, heading REAL,
            recorded_at TEXT NOT NULL
          )'''),
      );

  Future<void> add(Map<String, dynamic> point) async {
    if (kIsWeb) {
      _memory.putIfAbsent(point['client_event_id'] as String, () => point);
      return;
    }
    await (await _open).insert('points', point, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, dynamic>>> batch([int limit = 200]) async {
    if (kIsWeb) return _memory.values.take(limit).toList();
    return (await _open).query('points', orderBy: 'recorded_at ASC', limit: limit);
  }

  /// Remove points the server accepted, saw as duplicate, or permanently rejected.
  Future<void> remove(Iterable<String> ids) async {
    if (kIsWeb) {
      ids.forEach(_memory.remove);
      return;
    }
    final db = await _open;
    final batch = db.batch();
    for (final id in ids) {
      batch.delete('points', where: 'client_event_id = ?', whereArgs: [id]);
    }
    await batch.commit(noResult: true);
  }

  Future<int> count() async {
    if (kIsWeb) return _memory.length;
    return Sqflite.firstIntValue(await (await _open).rawQuery('SELECT COUNT(*) FROM points')) ?? 0;
  }
}
