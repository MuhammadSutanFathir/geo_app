import 'package:geo_app/data/model/location_history.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabaseService {
  static const String _databaseName = 'location-history.db';
  static const String _tableName = 'location';
  static const int _version = 1;

  Future<void> createTables(Database database) async {
    await database.execute("""CREATE TABLE $_tableName(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        latitude REAL,
        longitude REAL,
        address TEXT
     )
     """);
  }

  Future<Database> _initializeDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _version,
      onCreate: (Database database, int version) async {
        await createTables(database);
      },
    );
  }

  Future<int> insertItem(LocationHistory locationHistory) async {
    final db = await _initializeDb();

    final data = locationHistory.toJson();
    final id = await db.insert(
      _tableName,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return id;
  }

  Future<List<LocationHistory>> getAllItems() async {
    final db = await _initializeDb();
    final results = await db.query(_tableName, orderBy: 'date DESC');

    return results.map((result) => LocationHistory.fromJson(result)).toList();
  }
}
