import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// On-device SQLite store for everything personal: notebook entries, the
/// offline-download index, the prayer journal and Bible highlights.
/// Nothing here ever leaves the phone.
class LocalStore {
  LocalStore._();
  static final LocalStore instance = LocalStore._();

  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    return openDatabase(
      p.join(dir.path, 'mcci_local.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE notes (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL DEFAULT '',
            body TEXT NOT NULL DEFAULT '',
            tags TEXT NOT NULL DEFAULT '',
            scripture_ref TEXT,
            color INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE downloads (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            speaker TEXT,
            kind TEXT NOT NULL,            -- audio | video
            path TEXT NOT NULL,
            source_url TEXT NOT NULL,
            bytes INTEGER NOT NULL DEFAULT 0,
            downloaded_at INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE prayer_journal (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            body TEXT NOT NULL DEFAULT '',
            answered INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE highlights (
            ref TEXT PRIMARY KEY,          -- translation:book:chapter:verse
            color INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          )''');
      },
    );
  }

  // ---- generic helpers ---------------------------------------------------
  Future<List<Map<String, Object?>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async =>
      (await db)
          .query(table, where: where, whereArgs: whereArgs, orderBy: orderBy);

  Future<void> upsert(String table, Map<String, Object?> values) async =>
      (await db)
          .insert(table, values, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> deleteById(String table, String id) async =>
      (await db).delete(table, where: 'id = ?', whereArgs: [id]);

  Future<void> delete(String table, String where, List<Object?> args) async =>
      (await db).delete(table, where: where, whereArgs: args);
}
