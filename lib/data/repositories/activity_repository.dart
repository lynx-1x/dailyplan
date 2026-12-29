import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/activity.dart';

class ActivityRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<List<Activity>> getByDate(String date) async {
    final db = await _db.database;
    final rows = await db.query('activities', where: 'date = ?', whereArgs: [date], orderBy: 'start_time ASC');
    return rows.map(Activity.fromMap).toList();
  }

  Future<List<Activity>> getPage({required int page, required int pageSize, String? status}) async {
    final db = await _db.database;
    final offset = page * pageSize;
    String where = '';
    List<dynamic> args = [];
    if (status != null) {
      where = 'status = ?';
      args.add(status);
    }
    final rows = await db.query(
      'activities',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC, start_time ASC',
      limit: pageSize,
      offset: offset,
    );
    return rows.map(Activity.fromMap).toList();
  }

  Future<Activity?> getById(String id) async {
    final db = await _db.database;
    final rows = await db.query('activities', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Activity.fromMap(rows.first);
  }

  Future<bool> hasConflict(String date, String start, String end, {String? excludeId}) async {
    final db = await _db.database;
    final rows = await db.query('activities', where: 'date = ?', whereArgs: [date]);
    for (final r in rows) {
      final a = Activity.fromMap(r);
      if (excludeId != null && a.id == excludeId) continue;
      if (start.compareTo(a.end) < 0 && end.compareTo(a.start) > 0) return true;
    }
    return false;
  }

  Future<String> create(Activity a) async {
    final db = await _db.database;
    final id = a.id.isEmpty ? _uuid.v4() : a.id;
    final map = a.toMap();
    map['id'] = id;
    await db.insert('activities', map);
    return id;
  }

  Future<void> update(Activity a) async {
    final db = await _db.database;
    await db.update('activities', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('prep_items', where: 'activity_id = ?', whereArgs: [id]);
    await db.delete('activities', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setStatus(String id, String status, {String reason = ''}) async {
    final db = await _db.database;
    await db.update('activities', {'status': status, 'skip_reason': reason}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countByDate(String date) async {
    final db = await _db.database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM activities WHERE date = ?', [date]);
    return Sqflite.firstIntValue(r) ?? 0;
  }

  Future<int> countDoneByDate(String date) async {
    final db = await _db.database;
    final r = await db.rawQuery("SELECT COUNT(*) as c FROM activities WHERE date = ? AND status = 'done'", [date]);
    return Sqflite.firstIntValue(r) ?? 0;
  }
}
