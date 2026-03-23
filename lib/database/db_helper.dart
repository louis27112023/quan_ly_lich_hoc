import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import '../models/schedule.dart';
import '../models/study_session.dart';
import '../models/grade.dart';
import '../models/exam.dart';

class DatabaseHelper {
  // Singleton pattern - ensures only one instance
  static const _databaseVersion = 7;
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal() {
    _initFactoryForWeb();
  }

  static Database? _database;

  // Initialize database factory for web
  void _initFactoryForWeb() {
    if (kIsWeb) {
      // Use NoWebWorker and dynamically load the WASM binary from Github releases
      // to bypass the local web/sqlite3.wasm file requirement.
      databaseFactory = createDatabaseFactoryFfiWeb(
        options: SqfliteFfiWebOptions(
          sharedWorkerUri: null,
          sqlite3WasmUri: Uri.parse(
              'https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.4.6/sqlite3.wasm'),
        ),
      );
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = kIsWeb
        ? 'schedules.db'
        : join(await getDatabasesPath(), 'schedules.db');
    return await openDatabase(
      path,
      version: _databaseVersion, // v7: Added targetMajors to schedules
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE schedules(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        time TEXT,
        date TEXT,
        description TEXT,
        category TEXT DEFAULT 'other',
        recurrenceType TEXT DEFAULT 'none',
        recurrenceDays TEXT DEFAULT '[]',
        recurrenceEndDate TEXT,
        parentId INTEGER,
        notes TEXT DEFAULT '',
        homework TEXT DEFAULT '[]',
        attachmentUrl TEXT,
        userId TEXT DEFAULT '',
        targetMajors TEXT DEFAULT ''
      )
    ''');
    await _createNewTables(db);
    await _createUsersTable(db);
  }

  Future<void> _createNewTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS study_sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        scheduleId INTEGER,
        subjectName TEXT,
        startTime TEXT,
        endTime TEXT,
        durationMinutes INTEGER,
        type TEXT DEFAULT 'focus',
        userId TEXT DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS grades(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subjectName TEXT,
        score REAL,
        maxScore REAL DEFAULT 10.0,
        type TEXT DEFAULT 'assignment',
        date TEXT,
        weight REAL DEFAULT 1.0,
        note TEXT,
        userId TEXT DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS exams(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subjectName TEXT,
        examDate TEXT,
        examTime TEXT,
        location TEXT,
        notes TEXT,
        type TEXT DEFAULT 'midterm',
        userId TEXT DEFAULT ''
      )
    ''');
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users(
        uid TEXT PRIMARY KEY,
        email TEXT,
        displayName TEXT,
        major TEXT DEFAULT 'Chưa phân loại'
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN category TEXT DEFAULT "other"',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN recurrenceType TEXT DEFAULT "none"',
      );
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN recurrenceDays TEXT DEFAULT "[]"',
      );
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN recurrenceEndDate TEXT',
      );
      await db.execute('ALTER TABLE schedules ADD COLUMN parentId INTEGER');
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN notes TEXT DEFAULT ""',
      );
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN homework TEXT DEFAULT "[]"',
      );
      await db.execute('ALTER TABLE schedules ADD COLUMN attachmentUrl TEXT');
    }
    if (oldVersion < 4) {
      await _createNewTables(db);
    }
    if (oldVersion < 5) {
      // Add userId column to all existing tables
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN userId TEXT DEFAULT ""',
      );
      await db.execute(
        'ALTER TABLE study_sessions ADD COLUMN userId TEXT DEFAULT ""',
      );
      await db.execute('ALTER TABLE grades ADD COLUMN userId TEXT DEFAULT ""');
      await db.execute('ALTER TABLE exams ADD COLUMN userId TEXT DEFAULT ""');
      await _createUsersTable(db);
    }
    if (oldVersion < 6) {
      // Add major column to users table
      await db.execute(
        'ALTER TABLE users ADD COLUMN major TEXT DEFAULT "Chưa phân loại"',
      );
    }
    if (oldVersion < 7) {
      // Add targetMajors column to schedules table
      await db.execute(
        'ALTER TABLE schedules ADD COLUMN targetMajors TEXT DEFAULT ""',
      );
    }
  }

  // ==================== USERS ====================
  Future<void> insertUser(Map<String, dynamic> userMap) async {
    Database db = await database;
    await db.insert(
      'users',
      {
        'uid': userMap['uid'],
        'email': userMap['email'],
        'displayName': userMap['displayName'],
        'major': userMap['major'] ?? 'Chưa phân loại',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore, // Don't overwrite on login
    );
  }

  Future<void> updateUserMajor(String uid, String major) async {
    Database db = await database;
    await db.update(
      'users',
      {'major': major},
      where: 'uid = ?',
      whereArgs: [uid],
    );
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    if (kIsWeb) return [];
    Database db = await database;
    return await db.query('users', orderBy: 'displayName ASC');
  }

  Future<Map<String, dynamic>?> getUserByUid(String uid) async {
    if (kIsWeb) return null;
    Database db = await database;
    final results = await db.query('users', where: 'uid = ?', whereArgs: [uid]);
    return results.isNotEmpty ? results.first : null;
  }

  // ==================== SCHEDULES ====================
  Future<int> insertSchedule(Schedule schedule) async {
    Database db = await database;
    return await db.insert(
      'schedules',
      schedule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Schedule>> getSchedules({String? userId}) async {
    if (kIsWeb) return [];
    Database db = await database;
    final List<Map<String, dynamic>> maps;
    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        'schedules',
        where: 'userId = ?',
        whereArgs: [userId],
      );
    } else {
      maps = await db.query('schedules');
    }
    return List.generate(maps.length, (i) => Schedule.fromMap(maps[i]));
  }

  Future<List<Schedule>> getSchedulesByCategory(
    SubjectCategory category, {
    String? userId,
  }) async {
    if (kIsWeb) return [];
    Database db = await database;
    String where = 'category = ?';
    List<dynamic> args = [category.name];
    if (userId != null && userId.isNotEmpty) {
      where += ' AND userId = ?';
      args.add(userId);
    }
    final List<Map<String, dynamic>> maps = await db.query(
      'schedules',
      where: where,
      whereArgs: args,
    );
    return List.generate(maps.length, (i) => Schedule.fromMap(maps[i]));
  }

  Future<int> updateSchedule(Schedule schedule) async {
    Database db = await database;
    return await db.update(
      'schedules',
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
  }

  Future<void> deleteSchedule(int id) async {
    Database db = await database;
    await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllSchedules() async {
    Database db = await database;
    await db.delete('schedules');
  }

  Future<Map<SubjectCategory, int>> getCategoryStatistics({
    String? userId,
  }) async {
    if (kIsWeb) return {};
    Database db = await database;
    String sql = 'SELECT category, COUNT(*) as count FROM schedules';
    List<dynamic>? args;
    if (userId != null && userId.isNotEmpty) {
      sql += ' WHERE userId = ?';
      args = [userId];
    }
    sql += ' GROUP BY category';
    final List<Map<String, dynamic>> result = await db.rawQuery(sql, args);

    Map<SubjectCategory, int> stats = {};
    for (var row in result) {
      final category = SubjectCategory.fromString(row['category']);
      stats[category] = row['count'] as int;
    }
    return stats;
  }

  // ==================== STUDY SESSIONS ====================
  Future<int> insertStudySession(StudySession session) async {
    if (kIsWeb) return 1;
    Database db = await database;
    return await db.insert('study_sessions', session.toMap());
  }

  Future<List<StudySession>> getStudySessions({String? userId}) async {
    if (kIsWeb) return [];
    Database db = await database;
    final List<Map<String, dynamic>> maps;
    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        'study_sessions',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'startTime DESC',
      );
    } else {
      maps = await db.query('study_sessions', orderBy: 'startTime DESC');
    }
    return maps.map((m) => StudySession.fromMap(m)).toList();
  }

  Future<List<StudySession>> getTodayStudySessions({String? userId}) async {
    if (kIsWeb) return [];
    Database db = await database;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day).toIso8601String();
    final todayEnd = DateTime(
      now.year,
      now.month,
      now.day,
      23,
      59,
      59,
    ).toIso8601String();
    String where = 'startTime >= ? AND startTime <= ?';
    List<dynamic> args = [todayStart, todayEnd];
    if (userId != null && userId.isNotEmpty) {
      where += ' AND userId = ?';
      args.add(userId);
    }
    final maps = await db.query(
      'study_sessions',
      where: where,
      whereArgs: args,
    );
    return maps.map((m) => StudySession.fromMap(m)).toList();
  }

  Future<int> getTotalStudyMinutesToday({String? userId}) async {
    final sessions = await getTodayStudySessions(userId: userId);
    int total = 0;
    for (var s in sessions) {
      if (s.type == SessionType.focus) {
        total += s.durationMinutes;
      }
    }
    return total;
  }

  // ==================== GRADES ====================
  Future<int> insertGrade(Grade grade) async {
    if (kIsWeb) return 1;
    Database db = await database;
    return await db.insert('grades', grade.toMap());
  }

  Future<List<Grade>> getGrades({String? userId}) async {
    if (kIsWeb) return [];
    Database db = await database;
    final List<Map<String, dynamic>> maps;
    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        'grades',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'date DESC',
      );
    } else {
      maps = await db.query('grades', orderBy: 'date DESC');
    }
    return maps.map((m) => Grade.fromMap(m)).toList();
  }

  Future<List<Grade>> getGradesBySubject(
    String subjectName, {
    String? userId,
  }) async {
    if (kIsWeb) return [];
    Database db = await database;
    String where = 'subjectName = ?';
    List<dynamic> args = [subjectName];
    if (userId != null && userId.isNotEmpty) {
      where += ' AND userId = ?';
      args.add(userId);
    }
    final maps = await db.query(
      'grades',
      where: where,
      whereArgs: args,
      orderBy: 'date DESC',
    );
    return maps.map((m) => Grade.fromMap(m)).toList();
  }

  Future<void> deleteGrade(int id) async {
    if (kIsWeb) return;
    Database db = await database;
    await db.delete('grades', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== EXAMS ====================
  Future<int> insertExam(Exam exam) async {
    if (kIsWeb) return 1;
    Database db = await database;
    return await db.insert('exams', exam.toMap());
  }

  Future<List<Exam>> getExams({String? userId}) async {
    if (kIsWeb) return [];
    Database db = await database;
    final List<Map<String, dynamic>> maps;
    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        'exams',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'examDate ASC',
      );
    } else {
      maps = await db.query('exams', orderBy: 'examDate ASC');
    }
    return maps.map((m) => Exam.fromMap(m)).toList();
  }

  Future<List<Exam>> getUpcomingExams({String? userId}) async {
    final allExams = await getExams(userId: userId);
    return allExams.where((e) => !e.isPast).toList();
  }

  Future<void> deleteExam(int id) async {
    if (kIsWeb) return;
    Database db = await database;
    await db.delete('exams', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateExam(Exam exam) async {
    if (kIsWeb) return 1;
    Database db = await database;
    return await db.update(
      'exams',
      exam.toMap(),
      where: 'id = ?',
      whereArgs: [exam.id],
    );
  }
}
