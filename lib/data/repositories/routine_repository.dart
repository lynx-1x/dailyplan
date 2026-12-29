import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/routine.dart';

class RoutineRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<List<Routine>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('routines', orderBy: 'title ASC');
    return rows.map(Routine.fromMap).toList();
  }

  Future<String> create(Routine r) async {
    final db = await _db.database;
    final id = r.id.isEmpty ? _uuid.v4() : r.id;
    final map = r.toMap();
    map['id'] = id;
    await db.insert('routines', map);
    return id;
  }

  Future<void> update(Routine r) async {
    final db = await _db.database;
    await db.update('routines', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('routines', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setActive(String id, int active) async {
    final db = await _db.database;
    await db.update('routines', {'active': active}, where: 'id = ?', whereArgs: [id]);
  }
}
