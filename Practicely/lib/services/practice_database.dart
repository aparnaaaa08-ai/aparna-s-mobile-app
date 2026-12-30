import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/practice_profile.dart';
import '../models/practice_session.dart';

class PracticeDatabase {
  PracticeDatabase._();

  static final PracticeDatabase instance = PracticeDatabase._();

  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database async {
    if (_database case final database?) return database;
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    final database = await openDatabase(
      path.join(directory, 'practicely.db'),
      version: 1,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE practice_sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            practiced_at TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL CHECK(duration_minutes > 0),
            notes TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE practice_profile (
            id INTEGER PRIMARY KEY CHECK(id = 1),
            name TEXT NOT NULL,
            focus TEXT NOT NULL,
            daily_goal_minutes INTEGER NOT NULL CHECK(daily_goal_minutes > 0),
            weekly_goal_minutes INTEGER,
            monthly_goal_minutes INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE app_settings (
            setting_key TEXT PRIMARY KEY,
            setting_value TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE practice_profile ADD COLUMN weekly_goal_minutes INTEGER',
          );
          await db.execute(
            'ALTER TABLE practice_profile ADD COLUMN monthly_goal_minutes INTEGER',
          );
        }
      },
    );
    _database = database;
    return database;
  }

  Future<bool> hasCompletedOnboarding() async {
    final rows = await (await database).query(
      'app_settings',
      columns: ['setting_value'],
      where: 'setting_key = ?',
      whereArgs: ['onboarding_complete'],
      limit: 1,
    );
    return rows.isNotEmpty && rows.first['setting_value'] == '1';
  }

  Future<void> completeOnboarding() async {
    await (await database).insert('app_settings', {
      'setting_key': 'onboarding_complete',
      'setting_value': '1',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<PracticeProfile?> getProfile() async {
    final rows = await (await database).query(
      'practice_profile',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    return rows.isEmpty ? null : PracticeProfile.fromRow(rows.first);
  }

  Future<void> saveProfile(PracticeProfile profile) async {
    await (await database).insert('practice_profile', {
      'id': 1,
      ...profile.toRow(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<PracticeSession>> getSessions() async {
    final rows = await (await database).query(
      'practice_sessions',
      orderBy: 'practiced_at DESC, id DESC',
    );
    return rows.map(PracticeSession.fromRow).toList();
  }

  Future<int> addSession(PracticeSession session) async {
    return (await database).insert('practice_sessions', session.toRow());
  }

  Future<void> updateSession(PracticeSession session) async {
    final id = session.id;
    if (id == null) throw ArgumentError('A saved session ID is required.');
    await (await database).update(
      'practice_sessions',
      session.toRow(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteSession(int id) async {
    await (await database).delete(
      'practice_sessions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
