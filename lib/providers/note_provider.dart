import 'package:flutter/foundation.dart';

import '../data/models/daily_note.dart';
import '../data/repositories/note_repository.dart';
import '../data/repositories/activity_repository.dart';

class NoteProvider extends ChangeNotifier {
  final NoteRepository _repo = NoteRepository();
  final ActivityRepository _activityRepo = ActivityRepository();
  DailyNote? _note;
  int _done = 0;
  int _total = 0;

  DailyNote? get note => _note;
  int get done => _done;
  int get total => _total;

  Future<void> load(String date) async {
    _note = await _repo.getByDate(date);
    _done = await _activityRepo.countDoneByDate(date);
    _total = await _activityRepo.countByDate(date);
    notifyListeners();
  }

  Future<void> save(String date, String good, String improve, String tomorrow) async {
    final n = DailyNote(
      id: date,
      date: date,
      good: good,
      improve: improve,
      tomorrow: tomorrow,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _repo.save(n);
    _note = n;
    notifyListeners();
  }
}
