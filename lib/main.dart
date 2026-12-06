import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'hijri.dart';
import 'academy.dart';

const navy = Color(0xFF0B1730);
const navy2 = Color(0xFF12254A);
const blue = Color(0xFF3B82F6);
const gold = Color(0xFFD4AF37);
const green = Color(0xFF2FBF7A);

late Store store;

class Sounds {
  static final _tick = AudioPlayer();
  static final _done = AudioPlayer();
  static final _sec = AudioPlayer();
  static int _i = 0;

  static Future<void> init() async {
    try {
      await AudioPlayer.global.setAudioContext(
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build());
      await _tick.setPlayerMode(PlayerMode.lowLatency);
    } catch (_) {}
  }

  static Future<void> play(bool strong) async {
    try {
      final p = strong ? _done : _tick;
      await p.stop();
      await p.play(AssetSource(strong ? 'sounds/done.wav' : 'sounds/tap_${_i++ % 3}.wav'));
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  static Future<void> section(String id) async {
    try {
      await _sec.stop();
      await _sec.play(AssetSource('sounds/sec_$id.wav'));
    } catch (_) {}
  }
}

String todayKey() {
  final n = DateTime.now();
  return '${n.year}-${n.month}-${n.day}';
}

class Store extends ChangeNotifier {
  Store(this.p) {
    final keep = 'c|${todayKey()}|';
    final keepT = 'tk|${todayKey()}|';
    for (final k in p.getKeys().toList()) {
      if ((k.startsWith('c|') && !k.startsWith(keep)) || (k.startsWith('tk|') && !k.startsWith(keepT))) {
        p.remove(k);
      }
    }
  }
  final SharedPreferences p;

  void refresh() => notifyListeners();

  bool get sound => p.getBool('sound') ?? true;
  bool get haptic => p.getBool('haptic') ?? true;

  void toggleSound() {
    p.setBool('sound', !sound);
    if (sound) Sounds.play(false);
    notifyListeners();
  }

  void toggleHaptic() {
    p.setBool('haptic', !haptic);
    if (haptic) HapticFeedback.mediumImpact();
    notifyListeners();
  }

  void feedback({bool strong = false}) {
    if (sound) Sounds.play(strong);
    if (haptic) {
      strong ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick();
    }
  }

  String _k(String s, String i) => 'c|${todayKey()}|$s|$i';
  int count(String s, String i) => p.getInt(_k(s, i)) ?? 0;
  int doneCount(Section s) => s.items.where((d) => count(s.id, d.id) >= d.target).length;

  void tap(String s, Dhikr d) {
    final c = count(s, d.id);
    if (c >= d.target) {
      if (haptic) HapticFeedback.lightImpact();
      return;
    }
    p.setInt(_k(s, d.id), c + 1);
    feedback(strong: c + 1 >= d.target);
    notifyListeners();
  }

  void resetItem(String s, String i) {
    p.remove(_k(s, i));
    notifyListeners();
  }

  void resetSection(Section s) {
    for (final d in s.items) {
      p.remove(_k(s.id, d.id));
    }
    notifyListeners();
  }

  List<String> get favs => p.getStringList('favs') ?? [];
  bool isFav(String s, String i) => favs.contains('$s|$i');
  void toggleFav(String s, String i) {
    final l = favs;
    final k = '$s|$i';
    l.contains(k) ? l.remove(k) : l.add(k);
    p.setStringList('favs', l);
    notifyListeners();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Sounds.init();
  store = Store(await SharedPreferences.getInstance());
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.dark(
      primary: gold,
      onPrimary: navy,
      secondary: blue,
      surface: navy,
      onSurface: const Color(0xFFEAF0FF),
      primaryContainer: const Color(0xFF1B3566),
      onPrimaryContainer: const Color(0xFFFFE9A8),
      surfaceContainerHighest: const Color(0xFF243B6B),
      onSurfaceVariant: const Color(0xFF9FB2D8),
    );
    return MaterialApp(
      title: 'زاد المؤمن',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: navy,
        appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: gold, centerTitle: true),
        cardTheme: CardThemeData(
          color: navy2,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: gold.withOpacity(0.18))),
        ),
      ),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomePage(),
    );
  }
}

class StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gold.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 46.0;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        final path = Path();
        for (int i = 0; i < 16; i++) {
          final r = i.isEven ? 16.0 : 8.0;
          final a = math.pi * i / 8;
          final pt = Offset(x + r * math.cos(a), y + r * math.sin(a));
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext c, Widget w, String id) {
    if (store.sound) Sounds.section(id);
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final h = toHijri(now);
    final dayName = weekDays[now.weekday - 1];
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final done = sections.fold<int>(0, (a, s) => a + store.doneCount(s));
        final total = sections.fold<int>(0, (a, s) => a + s.items.length);
        final tiles = <Widget>[
          for (final s in sections)
            _Tile(
              icon: s.icon,
              title: s.title,
              sub: '${store.doneCount(s)}/${s.items.length}',
              onTap: () => _open(context, SectionPage(section: s), s.id),
            ),
          _Tile(icon: Icons.school, color: green, title: 'أكاديمية المؤمن', sub: 'تعلّم واختبر نفسك', onTap: () => _open(context, const AcademyPage(), 'academy')),
          _Tile(icon: Icons.touch_app, title: 'السبحة', sub: 'عدّاد التسبيح', onTap: () => _open(context, const TasbihPage(), 'tasbih')),
          _Tile(icon: Icons.favorite, title: 'المفضلة', sub: '${store.favs.length}', onTap: () => _open(context, const FavsPage(), 'favs')),
        ];
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1B3566), Color(0xFF0E4A3A)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                    ),
                    child: CustomPaint(
                      painter: StarPainter(),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text('زاد المؤمن',
                                      style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.bold)),
                                ),
                                IconButton(
                                  onPressed: store.toggleSound,
                                  icon: Icon(store.sound ? Icons.volume_up : Icons.volume_off, color: gold),
                                ),
                                IconButton(
                                  onPressed: store.toggleHaptic,
                                  icon: Icon(store.haptic ? Icons.vibration : Icons.smartphone, color: gold),
                                ),
                              ],
                            ),
                            Text('العبادات والمستحبات', style: TextStyle(color: cs.onSurfaceVariant)),
                            const SizedBox(height: 14),
                            Text('$dayName ${h.d} ${hijriMonths[h.m - 1]} ${h.y} هـ',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('${now.day}/${now.month}/${now.year} م  •  تقويم حسابي قد يختلف يومًا عن الرؤية',
                                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : done / total,
                                minHeight: 8,
                                backgroundColor: Colors.white12,
                                color: green,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('إنجاز اليوم: $done من $total', style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: tiles,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.sub, required this.onTap, this.color = gold});
  final IconData icon;
  final Color color;
  final String title, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(color: Color(0xFF9FB2D8), fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

const _footer = 'الأعمال المذكورة مستحبة وليست واجبة. في المسائل الفقهية يُرجع إلى رسالة المرجع (السيد السيستاني دام ظله).';

class SectionPage extends StatelessWidget {
  const SectionPage({super.key, required this.section});
  final Section section;

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تصفير العدّ'),
        content: const Text('هل تريد تصفير عدّ هذا القسم لليوم؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('تصفير')),
        ],
      ),
    );
    if (ok == true) store.resetSection(section);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final allDone = store.doneCount(section) == section.items.length;
        return Scaffold(
          appBar: AppBar(
            title: Text(section.title),
            actions: [
              IconButton(onPressed: store.toggleSound, icon: Icon(store.sound ? Icons.volume_up : Icons.volume_off)),
              IconButton(onPressed: () => _confirmReset(context), icon: const Icon(Icons.restart_alt)),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (allDone)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('أتممت هذا القسم، تقبّل الله أعمالكم 🤍',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                ),
              for (final d in section.items) DhikrCard(sectionId: section.id, d: d),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('اضغط على البطاقة للعدّ • اضغط مطولًا لتصفيرها\n$_footer',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.6)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class DhikrCard extends StatelessWidget {
  const DhikrCard({super.key, required this.sectionId, required this.d});
  final String sectionId;
  final Dhikr d;

  Widget _meta(String label, String v) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: '$label: ', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
            TextSpan(text: v),
          ]),
          style: const TextStyle(fontSize: 13, height: 1.6, color: Color(0xFFC9D6F2)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = store.count(sectionId, d.id);
    final done = c >= d.target;
    final single = d.target == 1;
    final fav = store.isFav(sectionId, d.id);
    return Card(
      color: done ? const Color(0xFF123B2E) : null,
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => store.tap(sectionId, d),
        onLongPress: () => store.resetItem(sectionId, d.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => store.toggleFav(sectionId, d.id),
                  icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: gold),
                ),
              ),
              if (d.narrator.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(d.narrator,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                ),
              Text(d.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, height: 2)),
              const SizedBox(height: 8),
              if (d.meaning.isNotEmpty) _meta('المعنى', d.meaning),
              if (d.note.isNotEmpty) _meta('ملاحظة', d.note),
              if (d.source.isNotEmpty) _meta('المصدر', d.source),
              if (d.grade.isNotEmpty) _meta('التوثيق', d.grade),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(done ? Icons.check_circle : Icons.touch_app, color: done ? green : gold, size: 22),
                  const SizedBox(width: 8),
                  Text(single ? (done ? 'تمّ' : 'اضغط عند الإتمام') : '$c / ${d.target}',
                      style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              if (!single) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (c / d.target).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    color: done ? green : gold,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class FavsPage extends StatelessWidget {
  const FavsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final cards = <Widget>[];
        for (final k in store.favs) {
          final parts = k.split('|');
          final s = findSection(parts[0]);
          if (s == null) continue;
          for (final d in s.items) {
            if (d.id == parts[1]) cards.add(DhikrCard(sectionId: s.id, d: d));
          }
        }
        return Scaffold(
          appBar: AppBar(title: const Text('المفضلة')),
          body: cards.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('لم تضف شيئًا بعد. اضغط على ♡ في أي بطاقة لحفظها هنا.',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
                  ),
                )
              : ListView(padding: const EdgeInsets.all(12), children: cards),
        );
      },
    );
  }
}

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});
  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  static const stages = [
    ('اللَّهُ أَكْبَرُ', 34),
    ('الْحَمْدُ لِلَّهِ', 33),
    ('سُبْحَانَ اللَّهِ', 33),
  ];
  bool zahra = true;
  int stage = 0, count = 0, total = 0;

  void _reset() => setState(() {
        stage = 0;
        count = 0;
        total = 0;
      });

  void _tap() {
    setState(() {
      if (zahra) {
        if (stage >= stages.length) return;
        count++;
        final last = count >= stages[stage].$2;
        store.feedback(strong: last);
        if (last) {
          stage++;
          count = 0;
        }
      } else {
        total++;
        store.feedback(strong: total % 33 == 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final finished = zahra && stage >= stages.length;
    final label = zahra ? (finished ? 'تقبّل الله' : stages[stage].$1) : 'عدّاد حر';
    final big = zahra ? (finished ? '✓' : '$count') : '$total';
    final sub = zahra && !finished ? 'من ${stages[stage].$2}' : '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('السبحة'),
        actions: [IconButton(onPressed: _reset, icon: const Icon(Icons.restart_alt))],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('تسبيح الزهراء'),
                selected: zahra,
                onSelected: (_) => setState(() {
                  zahra = true;
                  stage = 0;
                  count = 0;
                }),
              ),
              ChoiceChip(
                label: const Text('عدّاد حر'),
                selected: !zahra,
                onSelected: (_) => setState(() {
                  zahra = false;
                  total = 0;
                }),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(label, style: const TextStyle(fontSize: 30, color: gold, fontWeight: FontWeight.bold)),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _tap,
                child: Container(
                  width: 240,
                  height: 240,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(colors: [Color(0xFF1B3566), navy2]),
                    border: Border.all(color: gold, width: 3),
                    boxShadow: [BoxShadow(color: gold.withOpacity(0.25), blurRadius: 24)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(big, style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold)),
                      if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: Color(0xFF9FB2D8))),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
                zahra
                    ? 'تسبيح الزهراء عليها السلام: الله أكبر ×34، الحمد لله ×33، سبحان الله ×33'
                    : 'اضغط على الدائرة للعدّ',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF9FB2D8))),
          ),
        ],
      ),
    );
  }
}


