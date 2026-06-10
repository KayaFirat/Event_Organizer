import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/event_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'events.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE events (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT,
            location TEXT,
            dateTime TEXT NOT NULL,
            isRepetitive INTEGER NOT NULL DEFAULT 0,
            repeatType TEXT NOT NULL DEFAULT 'once',
            customDays TEXT NOT NULL DEFAULT '',
            notificationEnabled INTEGER NOT NULL DEFAULT 1,
            alarmEnabled INTEGER NOT NULL DEFAULT 0,
            alarmOffset TEXT NOT NULL DEFAULT '30min',
            alarmCustomTime TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertEvent(EventModel e) async {
    final db = await database;
    await db.insert(
      'events',
      e.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateEvent(EventModel e) async {
    final db = await database;
    await db.update('events', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
  }

  Future<void> deleteEvent(String id) async {
    final db = await database;
    await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<EventModel>> getAllEvents() async {
    final db = await database;
    final rows = await db.query('events', orderBy: 'dateTime ASC');
    return rows.map(EventModel.fromMap).toList();
  }
}
