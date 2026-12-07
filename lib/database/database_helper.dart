import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/birthday_model.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static const _databaseName = 'birthday_reminder.db';
  static const _tableName = 'birthdays';
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            Birthday_ID INTEGER PRIMARY KEY AUTOINCREMENT,
            Name TEXT NOT NULL,
            Date_of_Birth TEXT NOT NULL,
            Phone_Number TEXT,
            Notes TEXT,
            Reminder_Time TEXT
          )
        ''');
      },
    );
    return _database!;
  }

  Future<int> insert(Birthday birthday) async {
    final db = await database;
    return db.insert(_tableName, birthday.toMap()..remove('Birthday_ID'));
  }

  Future<int> update(Birthday birthday) async {
    if (birthday.id == null) {
      throw ArgumentError('Cannot update a birthday without an id.');
    }
    final db = await database;
    return db.update(
      _tableName,
      birthday.toMap()..remove('Birthday_ID'),
      where: 'Birthday_ID = ?',
      whereArgs: [birthday.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_tableName, where: 'Birthday_ID = ?', whereArgs: [id]);
  }

  Future<List<Birthday>> getAll() async {
    final db = await database;
    final rows = await db.query(_tableName, orderBy: 'Name COLLATE NOCASE');
    return rows.map(Birthday.fromMap).toList(growable: false);
  }

  Future<Birthday?> getById(int id) async {
    final db = await database;
    final rows = await db.query(
      _tableName,
      where: 'Birthday_ID = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Birthday.fromMap(rows.first);
  }

  Future<List<Birthday>> search(String query) async {
    final db = await database;
    final rows = await db.query(
      _tableName,
      where: 'Name LIKE ?',
      whereArgs: ['%${query.trim()}%'],
      orderBy: 'Name COLLATE NOCASE',
    );
    return rows.map(Birthday.fromMap).toList(growable: false);
  }
}
