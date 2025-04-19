import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class MedicationDatabaseHelper {
  static final MedicationDatabaseHelper _instance =
  MedicationDatabaseHelper._internal();
  factory MedicationDatabaseHelper() => _instance;

  static Database? _database;

  MedicationDatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'medication_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE medications (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            image_path TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertMedication(String name, String imagePath) async {
    final db = await database;
    await db.insert(
      'medications',
      {'name': name, 'image_path': imagePath},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getImagePath(String name) async {
    final db = await database;
    final result = await db.query(
      'medications',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first['image_path'] as String?;
    }
    return null;
  }
}