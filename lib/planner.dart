import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'agenda.dart';
import 'store.dart';
import 'reminders.dart';

class Planner extends ChangeNotifier {
  final Store db;
  final Reminders alarms;
  final String name;
  Planner(this.db, this.name, this.alarms);
  DateTime day = shift(DateTime.now(), 0);
  DateTime get monday => shift(day, 1 - day.weekday);
  List<Agenda> week = [];
  List<Agenda> on(DateTime d) =>
      week.where((t) => keyOf(t.date) == keyOf(d)).toList();
  List<Agenda> get today => on(day);
  Map<int, Map<String, String>> holidays = {};
  List<String> answers = ['', '', ''];
  bool enabled = false, alive = true;
  Timer? pulse;
  int generation = 0;
  DateTime? target;
  int left = 1500;
  int get seconds => target == null
      ? left
      : ((target!.difference(DateTime.now()).inMilliseconds / 1000).ceil())
            .clamp(0, 1500);
  void toggle() {
    if (target != null) {
      left = seconds;
      target = null;
    } else {
      if (left == 0) left = 1500;
      target = DateTime.now().add(Duration(seconds: left));
    }
    notifyListeners();
  }

  void reset() {
    left = 1500;
    target = null;
    notifyListeners();
  }

  void tick() {
    if (seconds == 0 && target != null) {
      left = 0;
      target = null;
    }
    if (alive) notifyListeners();
  }

  Future<void> start() async {
    await reload(day);
    pulse = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    unawaited(schedule());
  }

  Future<void> reload(DateTime d) async {
    final rev = ++generation;
    final first = shift(d, 1 - d.weekday);
    final rows = await db.between(first, shift(first, 6));
    final journal = await db.readJournal(d);
    if (rev != generation || !alive) return;
    day = d;
    week = rows;
    answers = journal;
    notifyListeners();
    for (final y in {first.year, shift(first, 6).year}) {
      if (!holidays.containsKey(y)) {
        holidays[y] = {};
        unawaited(loadHolidays(y));
      }
    }
  }

  Future<void> loadHolidays(int year) async {
    holidays[year] = await db.holidays(year);
    if (alive) notifyListeners();
  }

  Future<void> _queue = Future.value();
  Future<void> schedule({bool ask = false}) => _queue = _queue
      .then((_) async {
        final now = DateTime.now();
        enabled = await alarms.sync(
          await db.between(now, shift(now, 730)),
          ask: ask,
        );
        if (alive) notifyListeners();
      })
      .catchError((Object _) {
        enabled = false;
      });
  Future<void> save(
    Agenda a, {
    Set<int> days = const {},
    DateTime? until,
    bool ask = false,
  }) async {
    final rows = a.repeat(days, until ?? a.date);
    await db.save(rows);
    await reload(rows.first.date);
    await schedule(ask: ask && a.reminder >= 0);
  }

  Future<void> remove(Agenda a, bool future) async {
    await db.remove(a, future);
    await reload(day);
    await schedule();
  }

  Future<void> mark(Agenda a, StateOfTask status, [String reason = '']) =>
      save(a.change({'status': status.index, 'reason': reason.trim()}));
  Future<void> pack(Agenda a, String k, bool yes) => save(
    a.change({
      'items': jsonEncode({...a.items, k: yes}),
    }),
  );
  Future<void> reflect(List<String> values) async {
    await db.journal(day, values);
    await reload(day);
  }

  @override
  void dispose() {
    alive = false;
    pulse?.cancel();
    super.dispose();
  }
}
