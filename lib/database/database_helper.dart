
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/kegiatan_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('posyanduku.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE kegiatan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_kegiatan TEXT NOT NULL,
        jenis_kegiatan TEXT NOT NULL,
        lokasi TEXT NOT NULL,
        penanggung_jawab TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        waktu TEXT NOT NULL,
        keterangan TEXT
      )
    ''');
  }

  // CREATE
  Future<int> tambahKegiatan(Kegiatan kegiatan) async {
    final db = await database;

    return db.insert(
      'kegiatan',
      kegiatan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ
  Future<List<Kegiatan>> getSemuaKegiatan() async {
    final db = await database;

    final hasil = await db.query(
      'kegiatan',
      orderBy: 'tanggal DESC, waktu DESC',
    );

    return hasil.map((data) => Kegiatan.fromMap(data)).toList();
  }

  // UPDATE
  Future<int> updateKegiatan(Kegiatan kegiatan) async {
    final db = await database;

    return db.update(
      'kegiatan',
      kegiatan.toMap(),
      where: 'id = ?',
      whereArgs: [kegiatan.id],
    );
  }

  // DELETE
  Future<int> hapusKegiatan(int id) async {
    final db = await database;

    return db.delete(
      'kegiatan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
