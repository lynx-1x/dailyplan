import 'package:flutter/foundation.dart';

import '../data/models/activity.dart';
import '../data/models/routine.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/routine_repository.dart';
import '../services/notification_service.dart';

class AgendaProvider extends ChangeNotifier {
  final ActivityRepository _activityRepo = ActivityRepository();
  final RoutineRepository _routineRepo = RoutineRepository();
  final NotificationService _notif = NotificationService.instance;

  String _date = _today();
  List<Activity> _items = [];
  bool _loading = false;

  String get date => _date;
  List<Activity> get items => _items;
  bool get loading => _loading;

  static String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void setDate(String d) {
    _date = d;
    load();
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    await _ensureRoutines(_date);
    _items = await _activityRepo.getByDate(_date);
    _loading = false;
    notifyListeners();
  }

  Future<void> _ensureRoutines(String date) async {
    final routines = await _routineRepo.getAll();
    final dt = DateTime.parse(date);
    for (final r in routines) {
      if (r.active != 1) continue;
      if (!_shouldRun(r, dt)) continue;
      final existing = await _activityRepo.getByDate(date);
      final already = existing.any((a) => a.title == r.title && a.start == r.start);
      if (already) continue;
      final now = DateTime.now().toIso8601String();
      final act = Activity(
        id: '',
        title: r.title,
        date: date,
        start: r.start,
        end: r.end,
        category: r.category,
        location: r.location,
        reminder: r.reminder,
        createdAt: now,
      );
      await _activityRepo.create(act);
    }
  }

  bool _shouldRun(Routine r, DateTime dt) {
    if (r.repeatType == 'daily') return true;
    if (r.repeatType == 'weekday') {
      return dt.weekday >= 1 && dt.weekday <= 5;
    }
    if (r.repeatType == 'weekly') {
      final days = r.days.split(',').map((e) => e.trim()).toList();
      final names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final name = names[dt.weekday - 1];
      return days.contains(name) || days.contains(dt.weekday.toString());
    }
    return false;
  }

  Future<String?> add(Activity a, {bool checkConflict = true}) async {
    if (a.title.trim().isEmpty) return 'Nama kegiatan wajib diisi';
    if (a.start.compareTo(a.end) >= 0) return 'Jam selesai harus setelah jam mulai';
    if (checkConflict) {
      final conflict = await _activityRepo.hasConflict(a.date, a.start, a.end);
      if (conflict) return 'Bentrok dengan kegiatan lain';
    }
    final id = await _activityRepo.create(a);
    if (a.reminder > 0) {
      final dt = DateTime.parse('${a.date} ${a.start}:00');
      final when = dt.subtract(Duration(minutes: a.reminder));
      if (when.isAfter(DateTime.now())) {
        await _notif.schedule(id.hashCode, a.title, 'Kegiatan segera dimulai', when);
      }
    }
    await load();
    return null;
  }

  Future<String?> update(Activity a) async {
    if (a.title.trim().isEmpty) return 'Nama kegiatan wajib diisi';
    if (a.start.compareTo(a.end) >= 0) return 'Jam selesai harus setelah jam mulai';
    final conflict = await _activityRepo.hasConflict(a.date, a.start, a.end, excludeId: a.id);
    if (conflict) return 'Bentrok dengan kegiatan lain';
    await _activityRepo.update(a);
    await _notif.cancel(a.id.hashCode);
    if (a.reminder > 0) {
      final dt = DateTime.parse('${a.date} ${a.start}:00');
      final when = dt.subtract(Duration(minutes: a.reminder));
      if (when.isAfter(DateTime.now())) {
        await _notif.schedule(a.id.hashCode, a.title, 'Kegiatan segera dimulai', when);
      }
    }
    await load();
    return null;
  }

  Future<void> remove(String id) async {
    await _activityRepo.delete(id);
    await _notif.cancel(id.hashCode);
    await load();
  }

  Future<void> markDone(String id) async {
    await _activityRepo.setStatus(id, 'done');
    await load();
  }

  Future<void> skip(String id, String reason) async {
    await _activityRepo.setStatus(id, 'skipped', reason: reason);
    await load();
  }

  Future<int> doneCount(String date) => _activityRepo.countDoneByDate(date);
  Future<int> totalCount(String date) => _activityRepo.countByDate(date);
}
