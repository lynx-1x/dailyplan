import 'package:flutter/foundation.dart';

import '../data/repositories/quote_repository.dart';

class QuoteProvider extends ChangeNotifier {
  final QuoteRepository _repo = QuoteRepository();

  String? _quote;
  String? _author;
  bool _loading = false;
  bool _loaded = false;

  String? get quote => _quote;
  String? get author => _author;
  bool get loading => _loading;
  bool get loaded => _loaded;

  Future<void> load() async {
    if (_loading || _loaded) return;
    _loading = true;
    notifyListeners();
    final data = await _repo.fetchRandomQuote();
    if (data != null) {
      _quote = data['quote'];
      _author = data['author'];
    }
    _loaded = true;
    _loading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    _loaded = false;
    _quote = null;
    _author = null;
    await load();
  }
}