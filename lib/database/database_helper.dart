import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/sleep_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    _database ??= await _initDB('sleep_analyzer.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, fileName);
    return openDatabase(path,
        version: 2, onCreate: _createDB, onUpgrade: _upgradeDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sleep_entries (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        date            TEXT    NOT NULL,
        bedTime         TEXT    NOT NULL,
        wakeTime        TEXT    NOT NULL,
        durationMinutes INTEGER NOT NULL,
        quality         INTEGER NOT NULL,
        mood            TEXT    NOT NULL,
        notes           TEXT,
        createdAt       TEXT    NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  // Runs when existing users upgrade from version 1 → 2
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS settings (
          key   TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
    }
  }

  // ── CRUD ─────────────────────────────────────────────────────────────────
  Future<int> insertEntry(SleepEntry entry) async {
    final db = await database;
    return db.insert('sleep_entries', entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// ✏️ NEW — update an existing entry (keeps original id & createdAt)
  Future<int> updateEntry(SleepEntry entry) async {
    final db = await database;
    return db.update(
      'sleep_entries',
      entry.toMap(),
      where:     'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<List<SleepEntry>> getAllEntries() async {
    final db   = await database;
    final maps = await db.query('sleep_entries', orderBy: 'date DESC, createdAt DESC');
    return maps.map(SleepEntry.fromMap).toList();
  }

  Future<SleepEntry?> getLatestEntry() async {
    final db   = await database;
    final maps = await db.query('sleep_entries', orderBy: 'createdAt DESC', limit: 1);
    return maps.isEmpty ? null : SleepEntry.fromMap(maps.first);
  }

  Future<List<SleepEntry>> getEntriesForLastDays(int days) async {
    final db     = await database;
    final cutStr = DateTime.now()
        .subtract(Duration(days: days))
        .toIso8601String()
        .substring(0, 10);
    final maps = await db.query('sleep_entries',
        where: 'date >= ?', whereArgs: [cutStr], orderBy: 'date ASC');
    return maps.map(SleepEntry.fromMap).toList();
  }

  Future<Map<String, dynamic>> getStats() async {
    final all = await getAllEntries();
    if (all.isEmpty) {
      return {'totalNights': 0, 'avgDuration': 0.0, 'avgQuality': 0.0,
              'bestNight': null, 'worstNight': null};
    }
    final totalMin    = all.fold(0, (s, e) => s + e.durationMinutes);
    final avgDuration = totalMin / all.length;
    final avgQuality  = all.fold(0, (s, e) => s + e.quality) / all.length;
    final sorted      = List<SleepEntry>.from(all)
      ..sort((a, b) => b.quality.compareTo(a.quality));
    return {
      'totalNights': all.length,
      'avgDuration': avgDuration,
      'avgQuality':  avgQuality,
      'bestNight':   sorted.first,
      'worstNight':  sorted.last,
    };
  }

  Future<int> deleteEntry(int id) async {
    final db = await database;
    return db.delete('sleep_entries', where: 'id = ?', whereArgs: [id]);
  }

  // ── 🔥 Streak ─────────────────────────────────────────────────────────────
  Future<int> getSleepStreak() async {
    final all = await getAllEntries();
    if (all.isEmpty) return 0;

    final dateSet = all.map((e) => e.date).toSet();
    String ds(DateTime d) => d.toIso8601String().substring(0, 10);

    final today = DateTime.now();
    // Start from today; if nothing logged today, start from yesterday
    DateTime start = today;
    if (!dateSet.contains(ds(today))) {
      start = today.subtract(const Duration(days: 1));
      if (!dateSet.contains(ds(start))) return 0;
    }

    int streak = 0;
    DateTime check = start;
    for (int i = 0; i < 365; i++) {
      if (dateSet.contains(ds(check))) {
        streak++;
        check = check.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  // ── 🎯 Sleep Goal ─────────────────────────────────────────────────────────
  Future<double> getSleepGoalHours() async {
    final db   = await database;
    final maps = await db.query('settings',
        where: 'key = ?', whereArgs: ['sleep_goal_hours']);
    if (maps.isEmpty) return 8.0;
    return double.tryParse(maps.first['value'] as String) ?? 8.0;
  }

  Future<void> setSleepGoalHours(double hours) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': 'sleep_goal_hours', 'value': hours.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
// ── 🔔 Bedtime Reminder Settings ─────────────────────────────────────────
  Future<Map<String, dynamic>> getBedtimeReminderSettings() async {
    final db   = await database;
    final maps = await db.query(
      'settings',
      where: "key IN ('reminder_enabled', 'reminder_hour', 'reminder_minute')",
    );
    final m = {for (final r in maps) r['key'] as String: r['value'] as String};
    return {
      'enabled': m['reminder_enabled'] == 'true',
      'hour':    int.tryParse(m['reminder_hour']   ?? '') ?? 22,
      'minute':  int.tryParse(m['reminder_minute'] ?? '') ?? 0,
    };
  }

  Future<void> saveBedtimeReminder({
    required bool enabled,
    required int  hour,
    required int  minute,
  }) async {
    final db    = await database;
    final batch = db.batch();
    for (final entry in {
      'reminder_enabled': enabled.toString(),
      'reminder_hour':    hour.toString(),
      'reminder_minute':  minute.toString(),
    }.entries) {
      batch.insert(
        'settings',
        {'key': entry.key, 'value': entry.value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}