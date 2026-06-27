import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'progress_item.dart';

class ProgressDatabase {
  ProgressDatabase._();

  static final ProgressDatabase instance = ProgressDatabase._();

  static const _databaseName = 'skripsi_tracker.db';
  static const _databaseVersion = 1;

  static const tableProgress = 'progress';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _databaseName);

    final db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
    _database = db;
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableProgress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT,
        bab TEXT,
        tanggal TEXT,
        status TEXT,
        catatan TEXT
      )
    ''');
  }

  Future<List<ProgressItem>> getAllProgress() async {
    final db = await database;
    final rows = await db.query(
      tableProgress,
      orderBy: 'tanggal DESC, id DESC',
    );
    return rows.map(ProgressItem.fromMap).toList();
  }

  Future<int> insertProgress(ProgressItem item) async {
    final db = await database;
    return db.insert(
      tableProgress,
      item.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateProgress(ProgressItem item) async {
    final db = await database;
    return db.update(
      tableProgress,
      item.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteProgress(int id) async {
    final db = await database;
    return db.delete(
      tableProgress,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
