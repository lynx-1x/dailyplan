import 'package:flutter/foundation.dart';

import '../data/models/routine.dart';
import '../data/repositories/routine_repository.dart';

class RoutineProvider extends ChangeNotifier {
  final RoutineRepository _repo = RoutineRepository();
  List<Routine> _items = [];

  List<Routine> get items => _items;

  Future<void> load() async {
    _items = await _repo.getAll();
    notifyListeners();
  }

  Future<void> add(Routine r) async {
    await _repo.create(r);
    await load();
  }

  Future<void> edit(Routine r) async {
    await _repo.update(r);
    await load();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> toggle(String id, bool active) async {
    await _repo.setActive(id, active ? 1 : 0);
    await load();
  }
}
