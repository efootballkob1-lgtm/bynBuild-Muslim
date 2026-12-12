import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'main.dart';
import 'data.dart';
import 'academy.dart';
import 'stats.dart';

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
      Hist.markDone(id, true);
    } else if (!done && d == todayKey()) {
      // أُعيد القسم بعد إتمامه: يرجع العدّاد كما كان قبل اليوم
      store.p.setInt('st|$id|n', store.p.getInt('st|$id|pn') ?? 0);
      store.p.setString('st|$id|d', store.p.getString('st|$id|pd') ?? '');
      Hist.markDone(id, false);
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
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  // أول دخول إلى القسم: يُعرض اللهب في أقوى حالاته (أزرق) ليرى المستخدم ما سيصل إليه، ثم يعود للصفر
  late final bool _preview;

  @override
  void initState() {
    super.initState();
    _preview = !(store.p.getBool('st|${widget.id}|seen') ?? false);
    store.p.setBool('st|${widget.id}|seen', true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _spark(int k, int level) {
    final p = (_c.value * 1.3 + k / 5) % 1.0;
    return Positioned(
      bottom: 16 + 38 * p,
      left: 10.0 + k * 9 + 5 * dm.sin(p * 6.28 + k * 2),
      child: Opacity(
        opacity: (1 - p).clamp(0.0, 1.0).toDouble(),
        child: Container(
          width: 3.5,
          height: 3.5,
          decoration: BoxDecoration(
              color: level >= 7 ? const Color(0xFF81D4FA) : const Color(0xFFFFB74D), shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _flame(int level, bool lit, bool alive, bool sparks) {
    return SizedBox(
      width: 56,
      height: 62,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Opacity(
            opacity: lit || !alive ? 1.0 : 0.55,
            child: CustomPaint(size: const Size(56, 62), painter: _FlamePainter(_c.value, level, lit || alive)),
          ),
          if (sparks)
            for (var k = 0; k < (level >= 7 ? 5 : 3); k++) _spark(k, level),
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
        final level = _preview ? 7 : n.clamp(1, 7).toInt();
        final title = _preview
            ? 'هذا ما ستصل إليه!'
            : alive
                ? 'سلسلتك: ${daysText(n)}'
                : 'ابدأ سلسلتك اليوم';
        final sub = _preview
            ? 'بعد 7 أيام متتالية يصير اللهب أزرق ملتهبًا'
            : hot
                ? 'أحسنت، حافظ عليها غدًا'
                : alive
                    ? 'أتمم هذا القسم اليوم لتحافظ عليها'
                    : 'أتمم هذا القسم كل يوم لتشتعل سلسلتك';
        final fire = _preview || hot;
        final blue = level >= 7 && fire;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: blue
                  ? const [Color(0xFF0D2A5C), Color(0xFF1B3566)]
                  : fire
                      ? const [Color(0xFF3A1A0A), Color(0xFF1B3566)]
                      : const [Color(0xFF1B2A44), Color(0xFF1B3566)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: blue ? const Color(0xFF4FC3F7) : fire ? const Color(0xFFFF8A00) : Colors.white24),
          ),
          child: Row(
            children: [
              AnimatedBuilder(
                  animation: _c, builder: (_, __) => _flame(level, fire, alive && !_preview, fire)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: blue ? const Color(0xFF81D4FA) : fire ? const Color(0xFFFFB74D) : null)),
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

const _outer = [
  Color(0xFFE53935),
  Color(0xFFFF6D00),
  Color(0xFFD50000),
  Color(0xFFE64A19),
  Color(0xFFFF5722),
  Color(0xFFFF3D00),
  Color(0xFF1565C0),
];
const _inner = [
  Color(0xFFFF9800),
  Color(0xFFFFC107),
  Color(0xFFFF6D00),
  Color(0xFFFFAB00),
  Color(0xFFFFEB3B),
  Color(0xFFFFF176),
  Color(0xFF4FC3F7),
];
const _tongues = [1, 2, 2, 3, 3, 4, 5];
const _scale = [0.55, 0.65, 0.75, 0.82, 0.9, 0.96, 1.0];

/// لهب مرسوم: ألسنة تتمايل يمينًا ويسارًا ويتغير شكلها مع الزمن
class _FlamePainter extends CustomPainter {
  _FlamePainter(this.t, this.level, this.on);
  final double t;
  final int level;
  final bool on;

  Path _tongue(double cx, double bw, double h, double sway, double bulge, double bottom) {
    final p = Path();
    p.moveTo(cx - bw, bottom);
    p.cubicTo(cx - bw * (1.1 + 0.3 * bulge) + sway * 0.2, bottom - h * 0.45, cx - bw * 0.3 + sway * 0.7,
        bottom - h * 0.75, cx + sway, bottom - h);
    p.cubicTo(cx + bw * 0.3 + sway * 0.7, bottom - h * 0.7, cx + bw * (1.1 - 0.3 * bulge) + sway * 0.2,
        bottom - h * 0.4, cx + bw, bottom);
    p.quadraticBezierTo(cx, bottom + bw * 0.5, cx - bw, bottom);
    p.close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lv = level.clamp(1, 7).toInt() - 1;
    final n = _tongues[lv];
    final sc = _scale[lv];
    final w = size.width;
    final bottom = size.height - 4;
    final tau = 2 * dm.pi;
    final outer = on ? _outer[lv] : const Color(0xFF6B7690);
    final inner = on ? _inner[lv] : const Color(0xFF8E9AB5);
    final spacing = w * 0.16;
    canvas.drawCircle(
      Offset(w / 2, bottom - size.height * 0.3 * sc),
      w * 0.30 * sc + 6,
      Paint()
        ..color = outer.withOpacity(on ? 0.35 : 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    for (var i = 0; i < n; i++) {
      final off = i - (n - 1) / 2;
      final mid = n == 1 ? 0.0 : off.abs() / ((n - 1) / 2);
      final cx = w / 2 + off * spacing + dm.sin(t * tau + i * 1.7) * w * 0.03;
      final h = size.height * 0.88 * sc * (1 - 0.35 * mid) * (1 + 0.09 * dm.sin(t * tau * 2 + i * 2.1));
      final sway = w * 0.13 * dm.sin(t * tau * (1.0 + 0.35 * i) + i * 1.3) * (0.6 + 0.4 * (1 - mid));
      final bulge = dm.sin(t * tau * 2.3 + i);
      final bw = w * 0.15 * sc * (1 - 0.25 * mid) + w * 0.03;
      canvas.drawPath(_tongue(cx, bw, h, sway, bulge, bottom), Paint()..color = outer);
      canvas.drawPath(_tongue(cx, bw * 0.6, h * 0.62, sway * 0.7, bulge, bottom), Paint()..color = inner);
    }
    if (lv == 6 && on) {
      canvas.drawPath(
        _tongue(w / 2, w * 0.07, size.height * 0.34, dm.sin(t * tau * 3) * w * 0.05, 0, bottom),
        Paint()..color = const Color(0xFFE1F5FE),
      );
    }
  }

  @override
  bool shouldRepaint(_FlamePainter o) => o.t != t || o.level != level || o.on != on;
}

/// لهب ثابت للبطاقات (بلا حركة)
class FlameView extends StatelessWidget {
  const FlameView({super.key, required this.level, required this.lit, this.scale = 1});
  final int level;
  final bool lit;
  final double scale;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 56 * scale,
        height: 62 * scale,
        child: CustomPaint(painter: _FlamePainter(0.2, level, lit)),
      );
}

Color flameColor(int n) => n <= 0 ? Colors.white30 : _outer[n.clamp(1, 7).toInt() - 1];
