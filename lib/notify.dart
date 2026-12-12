import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'main.dart';
import 'academy.dart';
import 'mytasks.dart';
import 'prayer.dart';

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
      for (final i in [11, 12, 13]) {
        await _p.cancel(i);
      }
    } catch (_) {}
  }

  static const _pDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'prayer',
      'تنبيهات الصلاة والأذكار',
      channelDescription: 'تنبيه قبل الصلاة وبعدها وأذكار الصباح والمساء',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<AndroidScheduleMode> _mode() async {
    try {
      final a = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (await a?.canScheduleExactNotifications() ?? false) return AndroidScheduleMode.exactAllowWhileIdle;
    } catch (_) {}
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }

  static Future<void> askExact() async {
    try {
      final a = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await a?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  static Future<void> _at(int id, DateTime when, String title, String body, DateTime now, AndroidScheduleMode mode) async {
    if (when.isBefore(now.add(const Duration(minutes: 1)))) return;
    await _p.zonedSchedule(id, title, body, tz.TZDateTime.from(when, tz.UTC), _pDetails, androidScheduleMode: mode);
  }

  /// يجدول تنبيهات سبعة أيام قادمة حسب أوقات الصلاة في موقعك، ويتجدد كلما فتحت التطبيق
  static Future<void> syncPrayer() async {
    if (!_ready) return;
    try {
      for (var d = 0; d < 8; d++) {
        for (final c in [0, 1, 2, 3, 4, 10, 11, 12, 13, 14, 20, 21, 22]) {
          await _p.cancel(1000 + d * 100 + c);
        }
      }
      final la = store.p.getDouble('pt|lat'), lo = store.p.getDouble('pt|lng');
      if (la == null || lo == null) return;
      final before = store.p.getBool('np|before') ?? true;
      final after = store.p.getBool('np|after') ?? false;
      final azkar = store.p.getBool('np|azkar') ?? true;
      final sleep = store.p.getBool('np|sleep') ?? true;
      if (!before && !after && !azkar && !sleep) return;
      final lead = store.p.getInt('np|lead') ?? 15;
      final now = DateTime.now();
      final mode = await _mode();
      const names = {'fajr': 'الفجر', 'dhuhr': 'الظهر', 'asr': 'العصر', 'maghrib': 'المغرب', 'isha': 'العشاء'};
      for (var d = 0; d < 7; d++) {
        final day = DateTime(now.year, now.month, now.day + d);
        final t = PCfg.times(day, la, lo);
        var i = 0;
        for (final k in PCfg.keys) {
          final at = t[k];
          if (at != null) {
            final id = 1000 + d * 100;
            if (before) {
              await _at(id + i, at.subtract(Duration(minutes: lead)), 'اقتربت صلاة ${names[k]}',
                  'جهّز نفسك للوضوء والنية وأعمال ما قبل الصلاة', now, mode);
            }
            if (after) {
              await _at(id + 10 + i, at.add(const Duration(minutes: 20)), 'حان وقت أعمال ما بعد الصلاة',
                  'بعد صلاة ${names[k]}: التعقيبات والأذكار', now, mode);
            }
          }
          i++;
        }
        final id = 1000 + d * 100;
        if (azkar && t['fajr'] != null) {
          await _at(id + 20, t['fajr']!.add(const Duration(minutes: 30)), 'أذكار الصباح', 'حان وقت أذكار الصباح', now, mode);
        }
        if (azkar && t['maghrib'] != null) {
          await _at(id + 21, t['maghrib']!.subtract(const Duration(minutes: 30)), 'أذكار المساء', 'حان وقت أذكار المساء', now, mode);
        }
        if (sleep && t['isha'] != null) {
          await _at(id + 22, t['isha']!.add(const Duration(hours: 1)), 'أعمال ما قبل النوم', 'حان وقت أعمال ما قبل النوم', now, mode);
        }
      }
    } catch (_) {}
  }

  /// يُستدعى عند الخروج من التطبيق: يجدول حتى ثلاثة تنبيهات في اليوم نفسه
  /// ويتجنب الفترة من العاشرة ليلًا إلى السابعة صباحًا.
  static Future<void> sync() async {
    if (!_ready) return;
    try {
      for (final i in [11, 12, 13]) {
        await _p.cancel(i);
      }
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
