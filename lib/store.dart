import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'agenda.dart';

class Store {
  final Database db;
  Store(this.db);
  static Future<Store> open({String path = 'dailyplan_v2.db'}) async => Store(
    await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT,day TEXT NOT NULL,title TEXT,category TEXT,place TEXT,note TEXT,reason TEXT,series TEXT,start INTEGER,finish INTEGER CHECK(finish>start),reminder INTEGER,priority INTEGER,status INTEGER,items TEXT)',
        );
        await db.execute('CREATE INDEX schedule ON tasks(day,start)');
        await db.execute(
          'CREATE TABLE journal(day TEXT PRIMARY KEY,answers TEXT)',
        );
        await db.execute('CREATE TABLE cache(k TEXT PRIMARY KEY,v TEXT)');
      },
    ),
  );
  Future<String?> get(String k) async {
    final rows = await db.query('cache', where: 'k=?', whereArgs: [k]);
    return rows.isEmpty ? null : rows.first['v'] as String;
  }

  Future<void> put(String k, String v) async {
    await db.insert('cache', {
      'k': k,
      'v': v,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Agenda>> between(DateTime from, DateTime to) async =>
      (await db.query(
        'tasks',
        where: 'day BETWEEN ? AND ?',
        whereArgs: [keyOf(from), keyOf(to)],
        orderBy: 'day,start',
      )).map(Agenda.read).toList();
  Future<void> save(List<Agenda> tasks) => db.transaction((tx) async {
    for (final t in tasks) {
      t.validate();
      final matches = await tx.query(
        'tasks',
        columns: ['title'],
        where: 'day=? AND start<? AND finish>? AND id!=?',
        whereArgs: [keyOf(t.date), t.end, t.start, t.id ?? -1],
        limit: 1,
      );
      if (matches.isNotEmpty)
        throw 'Bentrok dengan “${matches.first['title']}” pada ${keyOf(t.date)}. Pilih jam lain.';
      if (t.id == null) {
        await tx.insert('tasks', t.row);
      } else if (await tx.update(
            'tasks',
            t.row,
            where: 'id=?',
            whereArgs: [t.id],
          ) !=
          1) {
        throw 'Agenda sudah dihapus.';
      }
    }
  });
  Future<void> remove(Agenda a, bool future) async {
    if (future && a.series.isNotEmpty) {
      await db.delete(
        'tasks',
        where: 'series=? AND day>=?',
        whereArgs: [a.series, keyOf(a.date)],
      );
    } else {
      await db.delete('tasks', where: 'id=?', whereArgs: [a.id]);
    }
  }

  Future<List<String>> readJournal(DateTime day) async {
    final rows = await db.query(
      'journal',
      where: 'day=?',
      whereArgs: [keyOf(day)],
    );
    return rows.isEmpty
        ? ['', '', '']
        : List<String>.from(jsonDecode(rows.first['answers'] as String));
  }

  Future<void> journal(DateTime day, List<String> answers) async {
    if (answers.length != 3 || answers.any((e) => e.length > 500))
      throw 'Maksimal 500 karakter per jawaban.';
    if (answers.every((e) => e.trim().isEmpty)) {
      await db.delete('journal', where: 'day=?', whereArgs: [keyOf(day)]);
      return;
    }
    await db.insert('journal', {
      'day': keyOf(day),
      'answers': jsonEncode(answers),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, String>> holidays(int year, {http.Client? client}) async {
    final cache = await get('holidays$year');
    if (cache != null) return Map<String, String>.from(jsonDecode(cache));
    final c = client ?? http.Client();
    try {
      final res = await c
          .get(Uri.https('api-harilibur.pages.dev', '/api', {'year': '$year'}))
          .timeout(const Duration(seconds: 7));
      if (res.statusCode != 200) return {};
      final data = <String, String>{};
      for (final item in jsonDecode(utf8.decode(res.bodyBytes)) as List) {
        if (item['is_national_holiday'] != true) continue;
        final d = (item['holiday_date'] as String)
            .split('-')
            .map(int.parse)
            .toList();
        if (d.first == year)
          data[keyOf(DateTime(d[0], d[1], d[2]))] =
              item['holiday_name'] as String;
      }
      if (data.isNotEmpty) await put('holidays$year', jsonEncode(data));
      return data;
    } catch (_) {
      return {};
    } finally {
      if (client == null) c.close();
    }
  }
}
