import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'main.dart';
import 'data.dart';
import 'academy.dart';

/// الأقسام التي لها سلسلة أيام (أعمال الجمعة والأحاديث بلا سلسلة)
const streakIds = ['before', 'after', 'sleep', 'azkar', 'duas', 'tasks'];

String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

String daysText(int n) {
  if (n == 1) return 'يوم واحد';
  if (n == 2) return 'يومان';
  if (n <= 10) return '$n أيام';
  return '$n يومًا';
}

Future<bool> confirmReset(BuildContext context, String text) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('إعادة القسم'),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('إعادة')),
      ],
    ),
  );
  return ok == true;
}

class Streak {
  static String get _yest => _day(DateTime.now().subtract(const Duration(days: 1)));

  static bool completedToday(String id) {
    if (id == 'tasks') {
      for (var i = 0; i < dailyTasks.length; i++) {
        if (!(store.p.getBool('tk|${todayKey()}|$i') ?? false)) return false;
      }
      return true;
    }
    final s = findSection(id);
    if (s == null) return false;
    final n = store.doneCount(s);
    return id == 'duas' ? n >= 1 : n == s.items.length;
  }

  static bool doneToday(String id) => store.p.getString('st|$id|d') == todayKey();

  /// عدد الأيام المتتالية الحالية (تنقطع إذا فاتك يوم)
  static int value(String id) {
    final d = store.p.getString('st|$id|d');
    if (d == todayKey() || d == _yest) return store.p.getInt('st|$id|n') ?? 0;
    return 0;
  }

  /// يُستدعى بعد كل تغيير في تقدّم القسم
  static void update(String id) {
    if (!streakIds.contains(id)) return;
    final d = store.p.getString('st|$id|d');
    final done = completedToday(id);
    final n = store.p.getInt('st|$id|n') ?? 0;
    if (done && d != todayKey()) {
      store.p.setInt('st|$id|pn', n);
      store.p.setString('st|$id|pd', d ?? '');
      store.p.setInt('st|$id|n', d == _yest ? n + 1 : 1);
      store.p.setString('st|$id|d', todayKey());
    } else if (!done && d == todayKey()) {
      // أُعيد القسم بعد إتمامه: يرجع العدّاد كما كان قبل اليوم
      store.p.setInt('st|$id|n', store.p.getInt('st|$id|pn') ?? 0);
      store.p.setString('st|$id|d', store.p.getString('st|$id|pd') ?? '');
    }
  }
}

class StreakBadge extends StatefulWidget {
  const StreakBadge(this.id, {super.key});
  final String id;
  @override
  State<StreakBadge> createState() => _StreakBadgeState();
}

class _StreakBadgeState extends State<StreakBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _spark(int k) {
    final p = (_c.value + k / 3) % 1.0;
    return Positioned(
      bottom: 14 + 30 * p,
      left: 12.0 + k * 11 + 4 * dm.sin(p * 6.28 + k),
      child: Opacity(
        opacity: (1 - p).clamp(0.0, 1.0).toDouble(),
        child: Container(
          width: 4,
          height: 4,
          decoration: const BoxDecoration(color: Color(0xFFFFB74D), shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _flame(bool hot, bool alive) {
    final t = _c.value;
    final flick = 1 + (hot ? 0.10 * dm.sin(t * 2 * dm.pi * 2) : 0.0);
    final color = hot
        ? Color.lerp(const Color(0xFFFF5A00), const Color(0xFFFFC107), (dm.sin(t * 2 * dm.pi * 3) + 1) / 2)!
        : alive
            ? const Color(0xFFB07A3A)
            : Colors.white30;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (hot)
            for (var k = 0; k < 3; k++) _spark(k),
          Transform.scale(scale: flick, child: Icon(Icons.local_fire_department, size: 40, color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final n = Streak.value(widget.id);
        final done = Streak.doneToday(widget.id);
        final alive = n > 0;
        final hot = done && alive;
        final title = alive ? 'سلسلتك: ${daysText(n)}' : 'ابدأ سلسلتك اليوم';
        final sub = hot
            ? 'أحسنت، حافظ عليها غدًا'
            : alive
                ? 'أتمم هذا القسم اليوم لتحافظ عليها'
                : 'أتمم هذا القسم كل يوم لتشتعل سلسلتك';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: hot
                  ? const [Color(0xFF3A1A0A), Color(0xFF1B3566)]
                  : const [Color(0xFF1B2A44), Color(0xFF1B3566)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: hot ? const Color(0xFFFF8A00) : Colors.white24),
          ),
          child: Row(
            children: [
              AnimatedBuilder(animation: _c, builder: (_, __) => _flame(hot, alive)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: hot ? const Color(0xFFFFB74D) : null)),
                    Text(sub, style: const TextStyle(fontSize: 12, color: Color(0xFF9FB2D8))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
