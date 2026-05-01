import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/event.dart';

/// DatabaseService — manages the local SQLite database for
/// offline RSVP and saved-events functionality.
class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'campus_events.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE saved_events (
            id            TEXT PRIMARY KEY,
            title         TEXT NOT NULL,
            description   TEXT NOT NULL,
            venue         TEXT NOT NULL,
            date          TEXT NOT NULL,
            organizer_id  TEXT NOT NULL,
            organizer_name TEXT NOT NULL,
            category      TEXT NOT NULL,
            status        TEXT NOT NULL,
            image_url     TEXT,
            rsvp_count    INTEGER DEFAULT 0,
            is_rsvped     INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  /// Persist an event locally (upsert).
  static Future<void> saveEvent(Event event) async {
    final db = await database;
    await db.insert(
      'saved_events',
      event.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Remove a saved event by id.
  static Future<void> removeEvent(String id) async {
    final db = await database;
    await db.delete('saved_events', where: 'id = ?', whereArgs: [id]);
  }

  /// Retrieve all saved events ordered by date.
  static Future<List<Event>> getSavedEvents() async {
    final db = await database;
    final maps = await db.query('saved_events', orderBy: 'date ASC');
    return maps.map((m) {
      final e = Event.fromJson(Map<String, dynamic>.from(m));
      e.isSaved = true;
      return e;
    }).toList();
  }

  /// Return a set of ids of all saved events (for quick lookup).
  static Future<Set<String>> getSavedEventIds() async {
    final db = await database;
    final maps = await db.query('saved_events', columns: ['id']);
    return maps.map((m) => m['id'] as String).toSet();
  }

  /// Update the RSVP flag for a locally saved event.
  static Future<void> updateRsvp(String id, bool isRsvped) async {
    final db = await database;
    await db.update(
      'saved_events',
      {'is_rsvped': isRsvped ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Wipe the database (useful for logout / testing).
  static Future<void> clearAll() async {
    final db = await database;
    await db.delete('saved_events');
  }
}
