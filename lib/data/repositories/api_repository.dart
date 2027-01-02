import '../tips_content.dart';

class ApiRepository {
  /// Mengembalikan tips perencanaan harian dalam bahasa Indonesia.
  /// Data dibagi per halaman [pageSize] item, tanpa jaringan dan tanpa cache lama.
  Future<List<Map<String, dynamic>>> fetchTips(int page) async {
    const pageSize = 15;
    final start = (page - 1) * pageSize;
    if (start >= kTipsIndonesia.length) return [];
    final end = (start + pageSize).clamp(0, kTipsIndonesia.length);
    return kTipsIndonesia.sublist(start, end).map((e) {
      return {
        'id': e['title'].hashCode,
        'title': e['title'],
        'body': e['body'],
      };
    }).toList();
  }
}