import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'pomodoro_database.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla de sesiones Pomodoro
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firebase_id TEXT,
        start_time TEXT NOT NULL,
        end_time TEXT,
        duration INTEGER NOT NULL,
        type TEXT NOT NULL,
        is_completed BOOLEAN DEFAULT FALSE,
        task_description TEXT,
        productivity_rating INTEGER,
        notes TEXT,
        is_synced BOOLEAN DEFAULT FALSE,
        synced_at TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Tabla de estadísticas diarias
    await db.execute('''
      CREATE TABLE daily_statistics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        pomodoros_completed INTEGER DEFAULT 0,
        total_work_time INTEGER DEFAULT 0,
        total_break_time INTEGER DEFAULT 0,
        productivity_avg REAL DEFAULT 0.0,
        goal_achieved BOOLEAN DEFAULT FALSE,
        created_at TEXT NOT NULL
      )
    ''');

    // Tabla de configuración
    await db.execute('''
      CREATE TABLE app_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Tabla de tareas
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT,
        priority INTEGER DEFAULT 1,
        estimated_pomodoros INTEGER DEFAULT 1,
        completed_pomodoros INTEGER DEFAULT 0,
        is_completed BOOLEAN DEFAULT FALSE,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Insertar configuraciones por defecto
    await _insertDefaultSettings(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Manejar actualizaciones de base de datos aquí
  }

  Future<void> _insertDefaultSettings(Database db) async {
    final now = DateTime.now().toIso8601String();
    
    await db.insert('app_settings', {
      'key': 'pomodoro_duration',
      'value': '25',
      'updated_at': now,
    });
    
    await db.insert('app_settings', {
      'key': 'short_break_duration',
      'value': '5',
      'updated_at': now,
    });
    
    await db.insert('app_settings', {
      'key': 'long_break_duration',
      'value': '15',
      'updated_at': now,
    });
    
    await db.insert('app_settings', {
      'key': 'daily_goal',
      'value': '8',
      'updated_at': now,
    });
  }

  // Métodos para sesiones
  Future<int> insertSession(Map<String, dynamic> session) async {
    final db = await database;
    return await db.insert('sessions', session);
  }

  Future<int> saveSession(Map<String, dynamic> session) async {
    final db = await database;
    return await db.insert(
      'sessions',
      session,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedSessions() async {
    final db = await database;
    return await db.query(
      'sessions',
      where: 'is_synced = ? OR is_synced IS NULL',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
  }

  Future<void> markSessionAsSynced(int id) async {
    final db = await database;
    await db.update(
      'sessions',
      {'is_synced': 1, 'synced_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getSessions({
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    final db = await database;
    
    String where = '';
    List<dynamic> whereArgs = [];
    
    if (startDate != null) {
      where += 'start_time >= ?';
      whereArgs.add(startDate.toIso8601String());
    }
    
    if (endDate != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'start_time <= ?';
      whereArgs.add(endDate.toIso8601String());
    }
    
    return await db.query(
      'sessions',
      where: where.isEmpty ? null : where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'created_at DESC',
      limit: limit,
    );
  }

  Future<int> updateSession(int id, Map<String, dynamic> session) async {
    final db = await database;
    return await db.update(
      'sessions',
      session,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSession(int id) async {
    final db = await database;
    return await db.delete(
      'sessions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Obtener sesiones entre fechas (para estadísticas)
  Future<List<dynamic>> getSessionsBetween(DateTime start, DateTime end) async {
    final db = await database;
    final sessions = await db.query(
      'sessions',
      where: 'start_time >= ? AND start_time < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'start_time DESC',
    );
    
    // Convertir a objetos PomodoroSession
    return sessions.map((map) {
      return _sessionFromMap(map);
    }).toList();
  }

  // Obtener sesiones recientes
  Future<List<dynamic>> getRecentSessions({int limit = 10}) async {
    final db = await database;
    final sessions = await db.query(
      'sessions',
      orderBy: 'start_time DESC',
      limit: limit,
    );
    
    // Convertir a objetos PomodoroSession
    return sessions.map((map) {
      return _sessionFromMap(map);
    }).toList();
  }

  // Helper para convertir Map a objeto session
  dynamic _sessionFromMap(Map<String, dynamic> map) {
    // Crear un objeto dinámico con los campos necesarios
    return {
      'id': map['id'],
      'startTime': DateTime.parse(map['start_time'] as String),
      'endTime': map['end_time'] != null ? DateTime.parse(map['end_time'] as String) : null,
      'duration': map['duration'] as int,
      'type': _getTypeFromString(map['type'] as String),
      'isCompleted': (map['is_completed'] as int) == 1,
      'taskDescription': map['task_description'] as String?,
      'productivityRating': map['productivity_rating'] as int?,
      'notes': map['notes'] as String?,
    };
  }

  // Helper para convertir string a tipo
  dynamic _getTypeFromString(String type) {
    // Retornar un objeto que simule el enum
    return type;
  }

  // Métodos para estadísticas diarias
  Future<int> insertDailyStatistics(Map<String, dynamic> stats) async {
    final db = await database;
    return await db.insert('daily_statistics', stats);
  }

  Future<Map<String, dynamic>> getDailyStats() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    final result = await db.query(
      'daily_statistics',
      where: 'date = ?',
      whereArgs: [today],
    );
    
    if (result.isNotEmpty) {
      return result.first;
    }
    
    // Retornar estadísticas por defecto si no existen
    return {
      'date': today,
      'pomodoros_completed': 0,
      'total_work_time': 0,
      'total_break_time': 0,
      'productivity_avg': 0.0,
      'goal_achieved': 0, // Convertir bool a int
    };
  }

  Future<Map<String, dynamic>?> getDailyStatistics(DateTime date) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];
    
    final result = await db.query(
      'daily_statistics',
      where: 'date = ?',
      whereArgs: [dateStr],
    );
    
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> updateDailyStatistics(String date, Map<String, dynamic> stats) async {
    final db = await database;
    return await db.update(
      'daily_statistics',
      stats,
      where: 'date = ?',
      whereArgs: [date],
    );
  }

  Future<List<Map<String, dynamic>>> getWeeklyStatistics(DateTime startDate) async {
    final db = await database;
    final endDate = startDate.add(const Duration(days: 7));
    
    return await db.query(
      'daily_statistics',
      where: 'date >= ? AND date < ?',
      whereArgs: [
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0],
      ],
      orderBy: 'date ASC',
    );
  }

  // Métodos para tareas
  Future<int> insertTask(Map<String, dynamic> task) async {
    final db = await database;
    return await db.insert('tasks', task);
  }

  Future<List<Map<String, dynamic>>> getTasks({bool? isCompleted}) async {
    final db = await database;
    
    String where = '';
    List<dynamic> whereArgs = [];
    
    if (isCompleted != null) {
      where = 'is_completed = ?';
      whereArgs.add(isCompleted ? 1 : 0);
    }
    
    return await db.query(
      'tasks',
      where: where.isEmpty ? null : where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'created_at DESC',
    );
  }

  Future<int> updateTask(int id, Map<String, dynamic> task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Métodos para configuración
  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    
    return result.isNotEmpty ? result.first['value'] as String : null;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    await db.insert(
      'app_settings',
      {
        'key': key,
        'value': value,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Métodos de utilidad
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('sessions');
    await db.delete('daily_statistics');
    await db.delete('tasks');
    // No eliminamos app_settings para mantener la configuración
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
