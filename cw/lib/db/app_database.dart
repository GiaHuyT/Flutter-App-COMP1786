import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/hike.dart';
import '../models/observation.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'mhike.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE hikes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          location TEXT NOT NULL,
          date INTEGER NOT NULL,
          parkingAvailable INTEGER NOT NULL,
          lengthKm REAL NOT NULL,
          difficulty TEXT NOT NULL,
          description TEXT,
          elevationGain INTEGER,
          trailType TEXT,
          depth INTEGER
        );
        ''');
        await db.execute('''
        CREATE TABLE observations(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          hikeId INTEGER NOT NULL,
          observation TEXT NOT NULL,
          time INTEGER NOT NULL,
          comments TEXT,
          FOREIGN KEY(hikeId) REFERENCES hikes(id) ON DELETE CASCADE
        );
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE hikes ADD COLUMN depth INTEGER');
        }
      },
    );
  }

  Future<int> insertHike(Hike hike) async {
    final db = await database;
    return db.insert('hikes', hike.toMap());
  }

  Future<int> updateHike(Hike hike) async {
    final db = await database;
    return db.update('hikes', hike.toMap(), where: 'id = ?', whereArgs: [hike.id]);
  }

  Future<int> deleteHike(int id) async {
    final db = await database;
    return db.delete('hikes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Hike>> getAllHikes() async {
    final db = await database;
    final rows = await db.query('hikes', orderBy: 'date DESC');
    return rows.map((r) => Hike.fromMap(r)).toList();
  }

  Future<Hike?> getHike(int id) async {
    final db = await database;
    final rows = await db.query('hikes', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Hike.fromMap(rows.first);
  }

  Future<void> reset() async {
    final db = await database;
    await db.delete('observations');
    await db.delete('hikes');
  }

  Future<int> insertObservation(Observation obs) async {
    final db = await database;
    return db.insert('observations', obs.toMap());
  }

  Future<int> updateObservation(Observation obs) async {
    final db = await database;
    return db.update('observations', obs.toMap(), where: 'id = ?', whereArgs: [obs.id]);
  }

  Future<int> deleteObservation(int id) async {
    final db = await database;
    return db.delete('observations', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Observation>> getObservationsForHike(int hikeId) async {
    final db = await database;
    final rows = await db.query('observations', where: 'hikeId = ?', whereArgs: [hikeId], orderBy: 'time DESC');
    return rows.map((r) => Observation.fromMap(r)).toList();
  }

  Future<List<Hike>> searchHikes({
    String? name,
    String? location,
    double? minLengthKm,
    double? maxLengthKm,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];
    if (name != null && name.isNotEmpty) {
      where.add('name LIKE ?');
      args.add('%$name%');
    }
    if (location != null && location.isNotEmpty) {
      where.add('location LIKE ?');
      args.add('%$location%');
    }
    if (minLengthKm != null) {
      where.add('lengthKm >= ?');
      args.add(minLengthKm);
    }
    if (maxLengthKm != null) {
      where.add('lengthKm <= ?');
      args.add(maxLengthKm);
    }
    if (fromDate != null) {
      where.add('date >= ?');
      args.add(fromDate.millisecondsSinceEpoch);
    }
    if (toDate != null) {
      where.add('date <= ?');
      args.add(toDate.millisecondsSinceEpoch);
    }
    final rows = await db.query(
      'hikes',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: where.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
    return rows.map((r) => Hike.fromMap(r)).toList();
  }
}