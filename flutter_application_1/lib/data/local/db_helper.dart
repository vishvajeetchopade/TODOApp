import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static DBHelper? _instance;
  static Database? _db;

  DBHelper._private();

  static DBHelper getInstance() {
    _instance ??= DBHelper._private();
    return _instance!;
  }

  // Table & Column names
  static const String TABLE_NOTE = "note";
  static const String COLUMN_NOTE_SNO = "sno";
  static const String COLUMN_NOTE_TITLE = "title";
  static const String COLUMN_NOTE_DESC = "desc";

  Future<Database> get db async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    Directory dir = await getApplicationDocumentsDirectory();
    String path = join(dir.path, "notes.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE $TABLE_NOTE(
          $COLUMN_NOTE_SNO INTEGER PRIMARY KEY AUTOINCREMENT,
          $COLUMN_NOTE_TITLE TEXT,
          $COLUMN_NOTE_DESC TEXT
        )
        ''');
      },
    );
  }

  // INSERT
  Future<bool> addNote({required String title, required String desc}) async {
    final database = await db;
    int rows = await database.insert(TABLE_NOTE, {
      COLUMN_NOTE_TITLE: title,
      COLUMN_NOTE_DESC: desc,
    });
    return rows > 0;
  }

  // READ
  Future<List<Map<String, dynamic>>> getAllNotes() async {
    final database = await db;
    return await database.query(TABLE_NOTE);
  }

  // UPDATE
  Future<bool> updateNote({
    required int sno,
    required String title,
    required String desc,
  }) async {
    final database = await db;
    int rows = await database.update(
      TABLE_NOTE,
      {COLUMN_NOTE_TITLE: title, COLUMN_NOTE_DESC: desc},
      where: "$COLUMN_NOTE_SNO = ?",
      whereArgs: [sno],
    );
    return rows > 0;
  }

  // DELETE
  Future<bool> deleteNote({required int sno}) async {
    final database = await db;
    int rows = await database.delete(
      TABLE_NOTE,
      where: "$COLUMN_NOTE_SNO = ?",
      whereArgs: [sno],
    );
    return rows > 0;
  }
}
