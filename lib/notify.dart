import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'main.dart';
import 'academy.dart';
import 'mytasks.dart';

/// تذكيرات تظهر في إشعارات الهاتف بعد الخروج من التطبيق.
class Notifier {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'tasks',
      'تذكير المهام',
      channelDescription: 'تنبيهات بالمهام غير المكتملة',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<void> init() async {
    try {
      await _p.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      _ready = true;
    } catch (_) {}
  }

  static Future<bool> askPermission() async {
    try {
      final a = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await a?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> clear() async {
    if (!_ready) return;
    try {
      await _p.cancelAll();
    } catch (_) {}
  }

  /// يُستدعى عند الخروج من التطبيق: يجدول حتى ثلاثة تنبيهات في اليوم نفسه
  /// ويتجنب الفترة من العاشرة ليلًا إلى السابعة صباحًا.
  static Future<void> sync() async {
    if (!_ready) return;
    try {
      await _p.cancelAll();
      if (!store.remind) return;
      final now = DateTime.now();
      final visited = store.p.getBool('tv|${todayKey()}') ?? false;
      final mine = MyTasks.all();
      final pending = <String>[
        if (visited)
          for (var i = 0; i < dailyTasks.length; i++)
            if (!(store.p.getBool('tk|${todayKey()}|$i') ?? false)) dailyTasks[i],
        ...MyTasks.pendingTitles(),
      ];
      final step = Duration(hours: store.remindHours);
      for (var k = 1; k <= 3; k++) {
        final t = now.add(step * k);
        if (t.day != now.day || t.hour < 7 || t.hour >= 22) continue;
        String? title, body;
        if (pending.isNotEmpty) {
          title = 'لم تكمل مهمة';
          body = '${pending[(k - 1) % pending.length]}\nالمتبقي اليوم: ${pending.length}';
        } else if (mine.isEmpty && k == 1) {
          title = 'المهام اليومية';
          body = 'لم تكتب أي مهمة في قسم المهام اليومية. أضف مهامك للدراسة أو العمل.';
        }
        if (title == null) continue;
        await _p.zonedSchedule(
          10 + k,
          title,
          body,
          tz.TZDateTime.from(t, tz.UTC),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (_) {}
  }
}
