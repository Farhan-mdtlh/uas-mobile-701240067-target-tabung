import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/saving_target.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('target_tabung.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE targets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL,
        deadline TEXT NOT NULL,
        category TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertTarget(SavingTarget target) async {
    final db = await instance.database;
    return await db.insert('targets', target.toMap());
  }

  Future<List<SavingTarget>> getAllTargets() async {
    final db = await instance.database;
    final result = await db.query('targets', orderBy: 'id DESC');
    return result.map((json) => SavingTarget.fromMap(json)).toList();
  }

  Future<int> updateTarget(SavingTarget target) async {
    final db = await instance.database;
    return await db.update(
      'targets',
      target.toMap(),
      where: 'id = ?',
      whereArgs: [target.id],
    );
  }

  Future<int> deleteTarget(int id) async {
    final db = await instance.database;
    return await db.delete(
      'targets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}