import 'dart:async';
import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';

/// حماية من الضغط أو التقليب السريع جدًا:
/// تحذير + مهلة (5 ثوانٍ ثم 10)، وعند المخالفة الخامسة يُوقف القسم 5 دقائق.
/// تُصفَّر المخالفات بعد 10 دقائق هادئة، ويبقى الإيقاف بعد إغلاق التطبيق.
class Guard {
  static final Map<String, List<(int, String)>> _taps = {};
  static OverlayEntry? _entry;
  static String? _entryId;

  static int _now() => DateTime.now().millisecondsSinceEpoch;
  static int _limit(String id) => id == 'tasbih' ? 10 : (id == 'names' ? 4 : 8);

  static int remaining(String id) {
    final ms = (store.p.getInt('gd|$id|until') ?? 0) - _now();
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  static int remainingMs(String id) {
    final ms = (store.p.getInt('gd|$id|until') ?? 0) - _now();
    return ms <= 0 ? 0 : ms;
  }

  /// ثلاث نبضات اهتزاز قوية كالإنذار (تلتزم بإعداد الاهتزاز)
  static void _buzz() {
    if (!store.haptic) return;
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 260), HapticFeedback.heavyImpact);
    Future.delayed(const Duration(milliseconds: 520), HapticFeedback.heavyImpact);
  }

  static bool isLock(String id) => store.p.getBool('gd|$id|lk') ?? false;

  /// يُستدعى عند كل ضغطة أو تقليب. يعيد true إذا سُمح به.
  static bool tap(BuildContext context, String id,
      {String item = '', void Function(List<String> items)? onViolation}) {
    final now = _now();
    if (remaining(id) > 0) {
      _show(context, id);
      return false;
    }
    final l = _taps.putIfAbsent(id, () => []);
    l.removeWhere((e) => now - e.$1 > 2000);
    if (l.isNotEmpty && now - l.last.$1 < 40) return false;
    l.add((now, item));
    if (l.length <= _limit(id)) return true;

    // مخالفة: تُلغى ضغطات الاندفاعة التي عُدّت
    final burst = [for (final e in l.sublist(0, l.length - 1)) e.$2];
    l.clear();
    final last = store.p.getInt('gd|$id|last') ?? 0;
    var v = now - last > 600000 ? 0 : (store.p.getInt('gd|$id|v') ?? 0);
    v++;
    int secs;
    var lock = false;
    if (v >= 5) {
      secs = 300;
      lock = true;
      v = 0;
    } else {
      secs = v <= 2 ? 5 : 10;
    }
    store.p.setInt('gd|$id|v', v);
    store.p.setInt('gd|$id|last', now);
    store.p.setInt('gd|$id|until', now + secs * 1000);
    store.p.setBool('gd|$id|lk', lock);
    onViolation?.call(burst);
    Sounds.alarm();
    _buzz();
    _show(context, id);
    return false;
  }

  static void _show(BuildContext context, String id) {
    if (_entry != null && _entryId == id) return;
    _entry?.remove();
    late OverlayEntry e;
    e = OverlayEntry(
      builder: (_) => _GuardBox(id, () {
        if (_entry == e) {
          e.remove();
          _entry = null;
          _entryId = null;
        }
      }),
    );
    _entry = e;
    _entryId = id;
    Overlay.of(context).insert(e);
  }
}

class _GuardBox extends StatefulWidget {
  const _GuardBox(this.id, this.onGone);
  final String id;
  final VoidCallback onGone;
  @override
  State<_GuardBox> createState() => _GuardBoxState();
}

class _GuardBoxState extends State<_GuardBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  final int _born = DateTime.now().millisecondsSinceEpoch;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      if (Guard.remaining(widget.id) <= 0) {
        _t?.cancel();
        widget.onGone();
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFFF6B6B);
    final names = widget.id == 'names';
    final title = names ? 'تمهّل وتأمّل' : 'أنت تلعب!';
    final body = names ? 'هذه أسماء الله الحسنى' : 'هذا لا يصح، الذكر يكون بتمهّل وحضور قلب';
    return IgnorePointer(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final left = Guard.remainingMs(widget.id);
            final s = (left / 1000).ceil();
            final lock = Guard.isLock(widget.id);
            final fadeIn = ((DateTime.now().millisecondsSinceEpoch - _born) / 300).clamp(0.0, 1.0).toDouble();
            final backdrop = fadeIn * (left / 2000).clamp(0.0, 1.0).toDouble();
            final boxOp = fadeIn * (left / 500).clamp(0.0, 1.0).toDouble();
            final pulse = 0.5 + 0.5 * dm.sin(_c.value * 2 * dm.pi);
            final t = lock
                ? 'أُوقف هذا القسم مؤقتًا، يعود بعد ${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}'
                : 'يمكنك المتابعة بعد $s ثوانٍ';
            return SizedBox.expand(
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: Colors.black.withOpacity(0.45 * backdrop))),
                  Center(
                    child: Opacity(
                      opacity: boxOp,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Color.alphaBlend(red.withOpacity(0.22), const Color(0xFF0B1730)),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: red, width: 2),
                              boxShadow: [BoxShadow(color: red.withOpacity(0.25 + 0.35 * pulse), blurRadius: 26)],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Opacity(
                                  opacity: 0.35 + 0.65 * pulse,
                                  child: Container(
                                    width: 84,
                                    height: 84,
                                    decoration: BoxDecoration(
                                      color: red.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: red, width: 2),
                                    ),
                                    child: Transform.scale(
                                      scale: 0.92 + 0.12 * pulse,
                                      child: const Icon(Icons.warning_amber_rounded, color: red, size: 58),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text(body,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 15, height: 1.6)),
                                const SizedBox(height: 8),
                                Text(t, style: const TextStyle(fontSize: 12, color: Color(0xFFFFB3B3))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
