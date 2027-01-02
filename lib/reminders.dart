import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'agenda.dart';

class Reminders {
  final plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  Future<bool> sync(List<Agenda> tasks, {bool ask = false}) async {
    try {
      if (!ready) {
        await plugin.initialize(
          const InitializationSettings(
            android: AndroidInitializationSettings('ic_alarm'),
          ),
        );
        ready = true;
      }
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()!;
      if (ask) await android.requestNotificationsPermission();
      final enabled = await android.areNotificationsEnabled() ?? false;
      final precise = await android.canScheduleExactNotifications() ?? false;
      final pending = await plugin.pendingNotificationRequests();
      final byId = {for (final p in pending) p.id: p.payload};
      final upcoming = tasks
          .where(
            (t) =>
                t.state == StateOfTask.pending &&
                t.reminder >= 0 &&
                t.begin
                    .subtract(Duration(minutes: t.reminder))
                    .isAfter(DateTime.now()),
          )
          .take(64);
      final ids = upcoming.map((a) => a.id!).toSet();
      for (final p in pending) {
        if (!ids.contains(p.id)) await plugin.cancel(p.id);
      }
      if (!enabled) return false;
      for (final a in upcoming) {
        final at = a.begin.subtract(Duration(minutes: a.reminder));
        final tag =
            '${at.millisecondsSinceEpoch}:${a.title}:${a.place}:$precise:${a.start}';
        if (byId[a.id] == tag || !at.isAfter(DateTime.now())) continue;
        await plugin.zonedSchedule(
          a.id!,
          a.title,
          '${clock(a.start)} • ${a.place.isEmpty ? a.category : a.place}',
          tz.TZDateTime.from(at, tz.UTC),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'agenda_v2',
              'Pengingat agenda',
              importance: Importance.high,
              priority: Priority.high,
              visibility: NotificationVisibility.private,
            ),
          ),
          androidScheduleMode: precise
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          payload: tag,
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> exact() async {
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestExactAlarmsPermission();
  }
}
