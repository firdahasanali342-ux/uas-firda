// ============================================================
// SERVICE: DbService  (#5 Local Storage - SQLite)
// Menyimpan data peminjaman secara PERMANEN di database lokal.
//
// CROSS-PLATFORM:
//  - HP / emulator / desktop  -> paket `sqflite` (native)
//  - Web (Edge/Chrome)        -> paket `sqflite_common_ffi_web`
// Pemilihan otomatis lewat pengecekan kIsWeb.
//
// CATATAN WEB: sebelum run di web, jalankan sekali:
//   dart run sqflite_common_ffi_web:setup
// (menyalin file worker + sqlite3.wasm ke folder web/).
// ============================================================

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart' as p;

import '../models/peminjaman_model.dart';

class DbService {
  DbService._();
  static final DbService instance = DbService._();

  static const String _dbName = 'bukuku.db';
  static const String _table = 'peminjaman';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    if (kIsWeb) {
      // Gunakan factory khusus web (WASM sqlite).
      databaseFactory = databaseFactoryFfiWeb;
      return databaseFactory.openDatabase(
        _dbName,
        options: OpenDatabaseOptions(version: 1, onCreate: _onCreate),
      );
    }
    // Mobile / desktop: lokasi default database sqflite.
    final path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        nim TEXT NOT NULL,
        judul TEXT NOT NULL,
        durasi TEXT NOT NULL,
        catatan TEXT,
        tanggal TEXT NOT NULL
      )
    ''');
  }

  // CREATE
  Future<int> tambahPeminjaman(Peminjaman data) async {
    final db = await database;
    return db.insert(_table, data.toMap());
  }

  // READ (semua, terbaru dulu)
  Future<List<Peminjaman>> semuaPeminjaman() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'id DESC');
    return rows.map(Peminjaman.fromMap).toList();
  }

  // DELETE (satu baris)
  Future<int> hapusPeminjaman(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  // COUNT
  Future<int> jumlahPeminjaman() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) AS c FROM $_table');
    return Sqflite.firstIntValue(r) ?? 0;
  }
}
