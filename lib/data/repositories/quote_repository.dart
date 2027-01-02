import 'dart:convert';

import 'package:http/http.dart' as http;

/// Mengambil kutipan motivasi dari API publik eksternal (ZenQuotes).
/// Dipakai untuk memenuhi kebutuhan minimal 1 External Public API.
class QuoteRepository {
  Future<Map<String, String>?> fetchRandomQuote() async {
    try {
      final res = await http.get(Uri.parse('https://zenquotes.io/api/random'));
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body) as List<dynamic>;
      if (decoded.isEmpty) return null;
      final m = decoded.first as Map<String, dynamic>;
      return {
        'quote': (m['q'] ?? '').toString(),
        'author': (m['a'] ?? '').toString(),
      };
    } catch (_) {
      return null;
    }
  }
}