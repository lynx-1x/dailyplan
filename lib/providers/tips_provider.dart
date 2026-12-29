import 'package:flutter/foundation.dart';

import '../data/repositories/api_repository.dart';

class TipsProvider extends ChangeNotifier {
  final ApiRepository _repo = ApiRepository();
  final List<Map<String, dynamic>> _items = [];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;

  List<Map<String, dynamic>> get items => _items;
  bool get loading => _loading;
  bool get hasMore => _hasMore;

  Future<void> loadMore() async {
    if (_loading || !_hasMore) return;
    _loading = true;
    notifyListeners();
    final data = await _repo.fetchTips(_page);
    if (data.isEmpty) {
      _hasMore = false;
    } else {
      _items.addAll(data);
      _page++;
    }
    _loading = false;
    notifyListeners();
  }

  void reset() {
    _items.clear();
    _page = 1;
    _hasMore = true;
    notifyListeners();
  }
}
