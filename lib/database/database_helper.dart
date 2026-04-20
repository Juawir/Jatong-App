import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';
import '../models/agenda_model.dart';
import '../models/journal_model.dart';
import '../models/snap_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('momentum_blue.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        subtitle TEXT,
        is_completed INTEGER DEFAULT 0,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE agendas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        date TEXT NOT NULL,
        time TEXT,
        color INTEGER DEFAULT ${0xFF2E6BC6},
        alarm_enabled INTEGER DEFAULT 1,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE journals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        date TEXT NOT NULL,
        week INTEGER,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE snaps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_path TEXT NOT NULL,
        location TEXT,
        date TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // No seed data — user wants clean start
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add alarm_enabled column if upgrading from v1
      try {
        await db.execute(
          'ALTER TABLE agendas ADD COLUMN alarm_enabled INTEGER DEFAULT 1',
        );
      } catch (_) {
        // Column might already exist
      }
      // Clear old seed data
      await db.delete('tasks');
      await db.delete('agendas');
      await db.delete('journals');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS snaps (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          image_path TEXT NOT NULL,
          location TEXT,
          date TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');
    }
  }

  // ─── TASK CRUD ──────────────────────────────────────────────

  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert(
      'tasks',
      task.toMap()..remove('id')..remove('created_at'),
    );
  }

  Future<List<Task>> getTasksByDateAndCategory(
    String date,
    String category,
  ) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'date = ? AND category = ?',
      whereArgs: [date, category],
      orderBy: 'created_at ASC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  Future<List<Task>> getTasksByDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'category ASC, created_at ASC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  Future<List<Task>> getUpcomingTasks(String afterDate) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'date > ?',
      whereArgs: [afterDate],
      orderBy: 'date ASC, created_at ASC',
      limit: 10,
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'date ASC, created_at ASC');
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toMap()..remove('created_at'),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> toggleTask(int id, bool isCompleted) async {
    final db = await database;
    return await db.update(
      'tasks',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  /// Returns completion stats: {total, completed, percentage}
  Future<Map<String, dynamic>> getCompletionStats(String date) async {
    final db = await database;
    final total =
        (await db.query('tasks', where: 'date = ?', whereArgs: [date])).length;
    final completed = (await db.query(
      'tasks',
      where: 'date = ? AND is_completed = 1',
      whereArgs: [date],
    )).length;
    return {
      'total': total,
      'completed': completed,
      'percentage': total > 0 ? (completed / total * 100).round() : 0,
    };
  }

  // ─── AGENDA CRUD ──────────────────────────────────────────────

  Future<int> insertAgenda(Agenda agenda) async {
    final db = await database;
    return await db.insert(
      'agendas',
      agenda.toMap()..remove('id')..remove('created_at'),
    );
  }

  Future<List<Agenda>> getAgendasByDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'agendas',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'time ASC',
    );
    return maps.map((map) => Agenda.fromMap(map)).toList();
  }

  Future<List<Agenda>> getAllAgendas() async {
    final db = await database;
    final maps = await db.query('agendas', orderBy: 'date ASC, time ASC');
    return maps.map((map) => Agenda.fromMap(map)).toList();
  }

  /// Returns list of dates that have agendas in the given month
  Future<List<String>> getAgendaDatesInMonth(int year, int month) async {
    final db = await database;
    final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
    final endDate = month == 12
        ? '${year + 1}-01-01'
        : '$year-${(month + 1).toString().padLeft(2, '0')}-01';
    final maps = await db.rawQuery(
      'SELECT DISTINCT date FROM agendas WHERE date >= ? AND date < ?',
      [startDate, endDate],
    );
    return maps.map((m) => m['date'] as String).toList();
  }

  Future<int> updateAgenda(Agenda agenda) async {
    final db = await database;
    return await db.update(
      'agendas',
      agenda.toMap()..remove('created_at'),
      where: 'id = ?',
      whereArgs: [agenda.id],
    );
  }

  Future<int> deleteAgenda(int id) async {
    final db = await database;
    return await db.delete('agendas', where: 'id = ?', whereArgs: [id]);
  }

  // ─── JOURNAL CRUD ──────────────────────────────────────────────

  Future<int> insertJournal(Journal journal) async {
    final db = await database;
    return await db.insert(
      'journals',
      journal.toMap()..remove('id')..remove('created_at'),
    );
  }

  Future<List<Journal>> getAllJournals() async {
    final db = await database;
    final maps = await db.query(
      'journals',
      orderBy: 'date DESC, created_at DESC',
    );
    return maps.map((map) => Journal.fromMap(map)).toList();
  }

  Future<List<Journal>> getJournalsByWeek(int week) async {
    final db = await database;
    final maps = await db.query(
      'journals',
      where: 'week = ?',
      whereArgs: [week],
      orderBy: 'date DESC',
    );
    return maps.map((map) => Journal.fromMap(map)).toList();
  }

  Future<int> updateJournal(Journal journal) async {
    final db = await database;
    return await db.update(
      'journals',
      journal.toMap()..remove('created_at'),
      where: 'id = ?',
      whereArgs: [journal.id],
    );
  }

  Future<int> deleteJournal(int id) async {
    final db = await database;
    return await db.delete('journals', where: 'id = ?', whereArgs: [id]);
  }

  // ─── SNAP CRUD ──────────────────────────────────────────────

  Future<int> insertSnap(Snap snap) async {
    final db = await database;
    return await db.insert(
      'snaps',
      snap.toMap()..remove('id')..remove('created_at'),
    );
  }

  Future<List<Snap>> getAllSnaps() async {
    final db = await database;
    final maps = await db.query(
      'snaps',
      orderBy: 'date DESC, created_at DESC',
    );
    return maps.map((map) => Snap.fromMap(map)).toList();
  }

  Future<List<Snap>> getRecentSnaps({int limit = 5}) async {
    final db = await database;
    final maps = await db.query(
      'snaps',
      orderBy: 'date DESC, created_at DESC',
      limit: limit,
    );
    return maps.map((map) => Snap.fromMap(map)).toList();
  }

  Future<int> deleteSnap(int id) async {
    final db = await database;
    return await db.delete('snaps', where: 'id = ?', whereArgs: [id]);
  }

  // ─── UTILITY ──────────────────────────────────────────────

  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
