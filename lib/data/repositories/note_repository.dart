import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/daily_note.dart';

class NoteRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<DailyNote?> getByDate(String date) async {
    final db = await _db.database;
    final rows = await db.query('daily_notes', where: 'date = ?', whereArgs: [date]);
    if (rows.isEmpty) return null;
    return DailyNote.fromMap(rows.first);
  }

  Future<void> save(DailyNote n) async {
    final db = await _db.database;
    final existing = await getByDate(n.date);
    if (existing == null) {
      await db.insert('daily_notes', n.toMap());
    } else {
      await db.update('daily_notes', n.toMap(), where: 'date = ?', whereArgs: [n.date]);
    }
  }
}
