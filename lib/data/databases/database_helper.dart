import 'package:absensi_with_location/data/models/location_models.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'attendance.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE locations (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          latitude REAL,
          longitude REAL
        )
      ''');
        await db.execute('''
          CREATE TABLE attendance (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            location_id INTEGER,
            created_at TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertAttendance(String name, int locationId) async {
    final db = await database;
    await db.insert('attendance', {
      'name': name,
      'location_id': locationId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> insertLocation(LocationModel location) async {
    final db = await database;
    await db.insert('locations', location.toMap());
  }

  Future<List<LocationModel>> getLocations() async {
    final db = await database;
    final result = await db.query('locations');
    return result.map((e) => LocationModel.fromMap(e)).toList();
  }
}
