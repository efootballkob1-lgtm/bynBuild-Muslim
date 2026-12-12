import 'dart:io';
import 'dart:math' as dm;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'main.dart';
import 'hijri.dart';
import 'streak.dart';

String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// سجل الأيام (آخر 60 يومًا فقط) لصفحة الإحصائيات
class Hist {
  static void add(int n) {
    final k = 'h|${todayKey()}';
    final v = (store.p.getInt(k) ?? 0) + n;
    store.p.setInt(k, v < 0 ? 0 : v);
  }

  static void markDone(String id, bool on) {
    final k = 'hs|${todayKey()}';
    final cur = (store.p.getString(k) ?? '').split(',').where((e) => e.isNotEmpty).toSet();
    if (on) {
      cur.add(id);
    } else {
      cur.remove(id);
    }
    if (cur.isEmpty) {
      store.p.remove(k);
    } else {
      store.p.setString(k, cur.join(','));
    }
  }

  static int taps(DateTime d) => store.p.getInt('h|${_key(d)}') ?? 0;
  static int done(DateTime d) =>
      (store.p.getString('hs|${_key(d)}') ?? '').split(',').where((e) => e.isNotEmpty).length;
  static bool active(DateTime d) => taps(d) > 0 || done(d) > 0;

  static void prune() {
    final now = DateTime.now();
    final ok = <String>{};
    for (var i = 0; i < 60; i++) {
      final k = _key(DateTime(now.year, now.month, now.day - i));
      ok.add('h|$k');
      ok.add('hs|$k');
    }
    for (final k in store.p.getKeys().toList()) {
      if ((k.startsWith('h|') || k.startsWith('hs|')) && !ok.contains(k)) store.p.remove(k);
    }
  }

  static List<DateTime> week() {
    final n = DateTime.now();
    return [for (var i = 6; i >= 0; i--) DateTime(n.year, n.month, n.day - i)];
  }

  static int weekActive() => week().where(active).length;
  static int weekTaps() => week().fold(0, (a, d) => a + taps(d));
  static int totalDoneDays() {
    final n = DateTime.now();
    var c = 0;
    for (var i = 0; i < 60; i++) {
      if (done(DateTime(n.year, n.month, n.day - i)) > 0) c++;
    }
    return c;
  }

  static int bestStreak() => streakIds.map(Streak.value).fold(0, dm.max);

  static int activeDays(int n) {
    final now = DateTime.now();
    var c = 0;
    for (var i = 0; i < n; i++) {
      if (active(DateTime(now.year, now.month, now.day - i))) c++;
    }
    return c;
  }
}

const streakNames = {
  'before': 'أعمال ما قبل الصلاة',
  'after': 'أعمال ما بعد الصلاة',
  'sleep': 'أعمال ما قبل النوم',
  'azkar': 'أذكار الصباح والمساء',
  'duas': 'مكتبة الأدعية',
  'tasks': 'مهام العبادة اليومية',
};

class WeekBars extends StatelessWidget {
  const WeekBars({super.key, this.h = 70});
  final double h;

  @override
  Widget build(BuildContext context) {
    final days = Hist.week();
    final mx = days.map(Hist.taps).fold(1, dm.max);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final d in days)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 5 + (h - 5) * Hist.taps(d) / mx,
                decoration: BoxDecoration(
                  color: Hist.active(d) ? gold : Colors.white24,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 4),
              Text(weekDays[d.weekday - 1].replaceFirst('ال', ''), style: const TextStyle(fontSize: 10)),
            ],
          ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Column(children: [
              Text(value, style: const TextStyle(color: gold, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, height: 1.4)),
            ]),
          ),
        ),
      );
}

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  @override
  void initState() {
    super.initState();
    Sounds.section('stats');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إحصائياتي')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(children: [
              _StatBox('أيام النشاط هذا الأسبوع', '${Hist.weekActive()} / 7'),
              _StatBox('ضغطات الأسبوع', '${Hist.weekTaps()}'),
              _StatBox('أيام الإنجاز', '${Hist.totalDoneDays()}'),
            ]),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('نشاط آخر 7 أيام',
                        style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    const WeekBars(),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('سلاسل الأقسام',
                        style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
                    for (final id in streakIds)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(children: [
                          Icon(Icons.local_fire_department, color: flameColor(Streak.value(id))),
                          const SizedBox(width: 8),
                          Expanded(child: Text(streakNames[id] ?? id)),
                          Text(Streak.value(id) > 0 ? daysText(Streak.value(id)) : '—',
                              style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: gold, foregroundColor: navy, minimumSize: const Size.fromHeight(50)),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AchievementPage())),
              icon: const Icon(Icons.emoji_events),
              label: const Text('بطاقة إنجازاتي'),
            ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة الإنجاز: صورة تُرسم على الهاتف وتُشارَك مع الأصدقاء
class AchievementCard extends StatelessWidget {
  const AchievementCard(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context) {
    final best = Hist.bestStreak();
    final level = best.clamp(1, 7).toInt();
    final h = toHijri(DateTime.now());
    final top = [...streakIds]..sort((a, b) => Streak.value(b).compareTo(Streak.value(a)));
    final tops = top.where((id) => Streak.value(id) > 0).take(3).toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: 360,
        height: 450,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B1730), Color(0xFF1B3566)]),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: gold, width: 3),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: gold.withOpacity(0.35)),
          ),
          child: DefaultTextStyle(
            style: const TextStyle(color: Colors.white, fontSize: 14),
            child: Column(
              children: [
                Row(children: [
                  const Text('زاد المؤمن', style: TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('${h.d} ${hijriMonths[h.m - 1]} ${h.y} هـ',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF9FB2D8))),
                ]),
                const SizedBox(height: 6),
                Text(name.isEmpty ? 'إنجازاتي' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                FlameView(level: level, lit: best > 0, scale: 1.7),
                Text(best > 0 ? daysText(best) : 'ابدأ سلسلتي',
                    style: TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold, color: best >= 7 ? const Color(0xFF81D4FA) : gold)),
                Text(best > 0 ? 'أيام متتالية من الإنجاز' : 'أتمم قسمًا كل يوم',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9FB2D8))),
                const SizedBox(height: 10),
                const SizedBox(height: 70, child: WeekBars(h: 56)),
                const SizedBox(height: 8),
                Text('نشاط الأسبوع: ${Hist.weekActive()} من 7 أيام  •  أيام الإنجاز: ${Hist.totalDoneDays()}',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                const Spacer(),
                if (tops.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final id in tops)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: gold.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: gold.withOpacity(0.5)),
                          ),
                          child: Text('${streakNames[id]}: ${Streak.value(id)}', style: const TextStyle(fontSize: 10)),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AchievementPage extends StatefulWidget {
  const AchievementPage({super.key});
  @override
  State<AchievementPage> createState() => _AchievementPageState();
}

class _AchievementPageState extends State<AchievementPage> {
  final _key = GlobalKey();
  late final TextEditingController _name = TextEditingController(text: store.p.getString('me|name') ?? '');
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Sounds.section('card');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final b = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 3);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      final f = File('${Directory.systemTemp.path}/zad_card.png');
      await f.writeAsBytes(bd!.buffer.asUint8List());
      await Share.shareXFiles([XFile(f.path)], text: 'إنجازاتي في تطبيق زاد المؤمن');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّرت المشاركة، حاول مرة أخرى')));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بطاقة إنجازاتي')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          TextField(
            controller: _name,
            maxLength: 24,
            decoration: const InputDecoration(
                labelText: 'اسمك المستعار (اختياري)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
            onChanged: (v) {
              store.p.setString('me|name', v.trim());
              setState(() {});
            },
          ),
          const SizedBox(height: 8),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: RepaintBoundary(key: _key, child: AchievementCard(_name.text.trim())),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: gold, foregroundColor: navy, minimumSize: const Size.fromHeight(50)),
            onPressed: _busy ? null : _share,
            icon: const Icon(Icons.share),
            label: Text(_busy ? 'جارٍ التجهيز…' : 'مشاركة البطاقة'),
          ),
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text('تُرسم البطاقة على هاتفك فقط، ولا يخرج منها شيء إلا ما تشاركه أنت. ويمكنك من قائمة المشاركة اختيار «حفظ».',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, height: 1.6, color: Color(0xFF9FB2D8))),
          ),
        ],
      ),
    );
  }
}
