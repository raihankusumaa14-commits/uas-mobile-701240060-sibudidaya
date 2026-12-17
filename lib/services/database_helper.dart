
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/kolam_model.dart';
import '../models/ikan_model.dart';
import '../models/pakan_model.dart';
import '../models/pertumbuhan_model.dart';
import '../models/kualitas_air_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;
  static Future<Database>? _databaseFuture;

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (_databaseFuture != null) {
      return _databaseFuture!;
    }

    final future = _initDatabase();
    _databaseFuture = future;

    try {
      final db = await future;
      _database = db;
      return db;
    } catch (_) {
      _databaseFuture = null;
      rethrow;
    } finally {
      if (_database != null) {
        _databaseFuture = null;
      }
    }
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sibudidaya.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kolam (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            panjang REAL NOT NULL,
            lebar REAL NOT NULL,
            kedalaman REAL NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE ikan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kolam_id INTEGER NOT NULL,
            nama_ikan TEXT NOT NULL,
            jumlah INTEGER NOT NULL,
            tanggal_tebar TEXT NOT NULL,
            keterangan TEXT,
            FOREIGN KEY (kolam_id) REFERENCES kolam(id)
              ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE pakan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kolam_id INTEGER NOT NULL,
            jenis_pakan TEXT NOT NULL,
            jumlah REAL NOT NULL,
            satuan TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            keterangan TEXT,
            FOREIGN KEY (kolam_id) REFERENCES kolam(id)
              ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE pertumbuhan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ikan_id INTEGER NOT NULL,
            berat REAL NOT NULL,
            panjang REAL NOT NULL,
            tanggal TEXT NOT NULL,
            keterangan TEXT,
            FOREIGN KEY (ikan_id) REFERENCES ikan(id)
              ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE kualitas_air (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kolam_id INTEGER NOT NULL,
            suhu REAL NOT NULL,
            ph REAL NOT NULL,
            tanggal TEXT NOT NULL,
            keterangan TEXT,
            FOREIGN KEY (kolam_id) REFERENCES kolam(id)
              ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  void _validasiId(int? id) {
    if (id == null || id <= 0) {
      throw ArgumentError('ID data tidak valid.');
    }
  }

  void _validasiHasilUpdate(int hasil, String namaTabel) {
    if (hasil == 0) {
      throw StateError(
        'Data $namaTabel tidak ditemukan atau sudah dihapus.',
      );
    }
  }

  // ==================== DATA KOLAM ====================

  Future<int> insertKolam(KolamModel data) async {
    final db = await database;
    return db.insert('kolam', data.toMap());
  }

  Future<List<KolamModel>> getAllKolam() async {
    final db = await database;
    final result = await db.query(
      'kolam',
      orderBy: 'id DESC',
    );

    return result.map((e) => KolamModel.fromMap(e)).toList();
  }

  Future<int> updateKolam(KolamModel data) async {
    _validasiId(data.id);

    final db = await database;
    final hasil = await db.update(
      'kolam',
      data.toMap(),
      where: 'id = ?',
      whereArgs: [data.id],
    );

    _validasiHasilUpdate(hasil, 'kolam');
    return hasil;
  }

  Future<int> deleteKolam(int id) async {
    _validasiId(id);

    final db = await database;
    return db.delete(
      'kolam',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== DATA IKAN ====================

  Future<int> insertIkan(IkanModel data) async {
    final db = await database;
    return db.insert('ikan', data.toMap());
  }

  Future<List<IkanModel>> getAllIkan() async {
    final db = await database;
    final result = await db.query(
      'ikan',
      orderBy: 'id DESC',
    );

    return result.map((e) => IkanModel.fromMap(e)).toList();
  }

  Future<int> updateIkan(IkanModel data) async {
    _validasiId(data.id);

    final db = await database;
    final hasil = await db.update(
      'ikan',
      data.toMap(),
      where: 'id = ?',
      whereArgs: [data.id],
    );

    _validasiHasilUpdate(hasil, 'ikan');
    return hasil;
  }

  Future<int> deleteIkan(int id) async {
    _validasiId(id);

    final db = await database;
    return db.delete(
      'ikan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== DATA PAKAN ====================

  Future<int> insertPakan(PakanModel data) async {
    final db = await database;
    return db.insert('pakan', data.toMap());
  }

  Future<List<PakanModel>> getAllPakan() async {
    final db = await database;
    final result = await db.query(
      'pakan',
      orderBy: 'id DESC',
    );

    return result.map((e) => PakanModel.fromMap(e)).toList();
  }

  Future<int> updatePakan(PakanModel data) async {
    _validasiId(data.id);

    final db = await database;
    final hasil = await db.update(
      'pakan',
      data.toMap(),
      where: 'id = ?',
      whereArgs: [data.id],
    );

    _validasiHasilUpdate(hasil, 'pakan');
    return hasil;
  }

  Future<int> deletePakan(int id) async {
    _validasiId(id);

    final db = await database;
    return db.delete(
      'pakan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== DATA PERTUMBUHAN ====================

  Future<int> insertPertumbuhan(PertumbuhanModel data) async {
    final db = await database;
    return db.insert('pertumbuhan', data.toMap());
  }

  Future<List<PertumbuhanModel>> getAllPertumbuhan() async {
    final db = await database;
    final result = await db.query(
      'pertumbuhan',
      orderBy: 'id DESC',
    );

    return result
        .map((e) => PertumbuhanModel.fromMap(e))
        .toList();
  }

  Future<int> updatePertumbuhan(PertumbuhanModel data) async {
    _validasiId(data.id);

    final db = await database;
    final hasil = await db.update(
      'pertumbuhan',
      data.toMap(),
      where: 'id = ?',
      whereArgs: [data.id],
    );

    _validasiHasilUpdate(hasil, 'pertumbuhan');
    return hasil;
  }

  Future<int> deletePertumbuhan(int id) async {
    _validasiId(id);

    final db = await database;
    return db.delete(
      'pertumbuhan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== DATA KUALITAS AIR ====================

  Future<int> insertKualitasAir(KualitasAirModel data) async {
    final db = await database;
    return db.insert('kualitas_air', data.toMap());
  }

  Future<List<KualitasAirModel>> getAllKualitasAir() async {
    final db = await database;
    final result = await db.query(
      'kualitas_air',
      orderBy: 'id DESC',
    );

    return result
        .map((e) => KualitasAirModel.fromMap(e))
        .toList();
  }

  Future<int> updateKualitasAir(KualitasAirModel data) async {
    _validasiId(data.id);

    final db = await database;
    final hasil = await db.update(
      'kualitas_air',
      data.toMap(),
      where: 'id = ?',
      whereArgs: [data.id],
    );

    _validasiHasilUpdate(hasil, 'kualitas_air');
    return hasil;
  }

  Future<int> deleteKualitasAir(int id) async {
    _validasiId(id);

    final db = await database;
    return db.delete(
      'kualitas_air',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
