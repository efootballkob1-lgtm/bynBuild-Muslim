import 'dart:async';
import 'package:flutter/material.dart';
import 'main.dart';
import 'academy.dart';
import 'streak.dart';

bool _bannerShown = false;

/// إشعار علوي بمهام اليوم: ينزل بحركة مع صوت، يبقى 5 ثوانٍ،
/// ويختفي فورًا عند سحبه للأعلى.
void showTaskBanner(BuildContext context) {
  if (_bannerShown) return;
  _bannerShown = true;
  final overlay = Overlay.of(context);
  final nav = Navigator.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _TaskBanner(
      onOpen: () => nav.push(MaterialPageRoute(builder: (_) => const TasksPage())),
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _TaskBanner extends StatefulWidget {
  const _TaskBanner({required this.onOpen, required this.onDone});
  final VoidCallback onOpen, onDone;
  @override
  State<_TaskBanner> createState() => _TaskBannerState();
}

class _TaskBannerState extends State<_TaskBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final Animation<Offset> _slide =
      Tween(begin: const Offset(0, -1.4), end: Offset.zero).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic));
  Timer? _t;
  bool _closing = false;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    Sounds.bannerIn();
    _c.forward();
    _t = Timer(const Duration(seconds: 5), () => _close(false));
  }

  Future<void> _close(bool fast) async {
    if (_closing) return;
    _closing = true;
    _t?.cancel();
    Sounds.bannerOut();
    if (mounted) {
      if (fast) _c.duration = const Duration(milliseconds: 120);
      await _c.reverse();
    }
    widget.onDone();
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = [for (var i = 0; i < dailyTasks.length; i++) if (store.p.getBool('tk|${todayKey()}|$i') ?? false) i].length;
    final total = dailyTasks.length;
    final all = done >= total;
    final next = all ? null : dailyTasks[[for (var i = 0; i < total; i++) i].firstWhere((i) => !(store.p.getBool('tk|${todayKey()}|$i') ?? false))];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Align(
        alignment: Alignment.topCenter,
        child: SafeArea(
          child: SlideTransition(
            position: _slide,
            child: Transform.translate(
              offset: Offset(0, _drag),
              child: GestureDetector(
                onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(-60.0, 12.0).toDouble()),
                onVerticalDragEnd: (d) {
                  if (_drag < -12 || (d.primaryVelocity ?? 0) < -150) {
                    _close(true);
                  } else {
                    setState(() => _drag = 0);
                  }
                },
                onTap: () {
                  _close(true);
                  widget.onOpen();
                },
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B3566),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: gold.withOpacity(0.5)),
                      boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 14, offset: Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: navy,
                          child: Icon(all ? Icons.check_circle : Icons.checklist, color: all ? green : gold),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(all ? 'أتممت مهام اليوم، تقبّل الله' : 'مهام العبادة اليوم: $done من $total',
                                  style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 15)),
                              const SizedBox(height: 2),
                              Text((all ? 'اضغط لعرض المهام' : 'التالي: $next') + (Streak.value('tasks') > 0 ? '  •  سلسلة ${daysText(Streak.value('tasks'))}' : ''),
                                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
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
      ),
    );
  }
}
