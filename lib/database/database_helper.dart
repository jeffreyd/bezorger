import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/package.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bezorger.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE packages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        label TEXT NOT NULL,
        shippingCompany TEXT NOT NULL,
        trackingNumber TEXT NOT NULL,
        dateAdded TEXT NOT NULL,
        expectedDaysUntilDelivery INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE packages ADD COLUMN trackingNumber TEXT NOT NULL DEFAULT ""');
    }
  }

  Future<Package> create(Package package) async {
    final db = await database;
    final id = await db.insert('packages', package.toMap());
    return package.copyWith(id: id);
  }

  Future<Package?> read(int id) async {
    final db = await database;
    final maps = await db.query(
      'packages',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Package.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Package>> readAll() async {
    final db = await database;
    final maps = await db.query('packages', orderBy: 'expectedDaysUntilDelivery ASC');
    return maps.map((map) => Package.fromMap(map)).toList();
  }

  Future<int> update(Package package) async {
    final db = await database;
    return db.update(
      'packages',
      package.toMap(),
      where: 'id = ?',
      whereArgs: [package.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete(
      'packages',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
