import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

import '../db/database_helper.dart';
import '../../core/constants/app_constants.dart';

class ApiRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<Map<String, dynamic>>> fetchTips(int page) async {
    final cached = await _getCached(page);
    if (cached.isNotEmpty) return cached;
    try {
      final url = Uri.parse('${AppConstants.apiBase}/posts?_page=$page&_limit=${AppConstants.pageSize}');
      final res = await http.get(url);
      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body) as List<dynamic>;
      final items = decoded.map((e) {
        final m = e as Map<String, dynamic>;
        return {'id': m['id'], 'title': m['title'], 'body': m['body']};
      }).toList();
      await _cache(page, items);
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getCached(int page) async {
    final db = await _db.database;
    final rows = await db.query('tips_cache', where: 'page = ?', whereArgs: [page]);
    if (rows.isEmpty) return [];
    return rows.map((r) => {'id': r['id'], 'title': r['title'], 'body': r['body']}).toList();
  }

  Future<void> _cache(int page, List<Map<String, dynamic>> items) async {
    final db = await _db.database;
    final batch = db.batch();
    for (final it in items) {
      batch.insert('tips_cache', {
        'page': page,
        'title': it['title'],
        'body': it['body'],
        'fetched_at': DateTime.now().toIso8601String(),
      });
    }
    await batch.commit(noResult: true);
  }
}
