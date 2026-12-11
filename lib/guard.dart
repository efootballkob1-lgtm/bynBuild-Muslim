import 'dart:async';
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
    Sounds.wrong();
    if (store.haptic) HapticFeedback.vibrate();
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

class _GuardBoxState extends State<_GuardBox> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      if (Guard.remaining(widget.id) <= 0) {
        _t?.cancel();
        widget.onGone();
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Guard.remaining(widget.id);
    final lock = Guard.isLock(widget.id);
    final msg = widget.id == 'names' ? 'هذه أسماء الله الحسنى، تمهّل وتأمّل' : 'أنت تلعب، وهذا لا يصح هكذا';
    final t = lock
        ? 'أُوقف هذا القسم مؤقتًا، يعود بعد ${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}'
        : 'يمكنك المتابعة بعد $s ثوانٍ';
    const red = Color(0xFFFF6B6B);
    return IgnorePointer(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 64, 14, 0),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(red.withOpacity(0.22), const Color(0xFF0B1730)),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: red, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: red),
                        ),
                        child: const Icon(Icons.warning_amber_rounded, color: red, size: 32),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(msg, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(t, style: const TextStyle(fontSize: 12, color: Color(0xFFFFB3B3))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
