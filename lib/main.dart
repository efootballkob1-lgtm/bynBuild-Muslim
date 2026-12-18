import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'hijri.dart';
import 'academy.dart';
import 'settings.dart';
import 'library.dart';
import 'onboarding.dart';
import 'banner.dart';
import 'mytasks.dart';
import 'streak.dart';
import 'tasbih_fx.dart';
import 'stats.dart';
import 'guard.dart';
import 'names.dart';
import 'prayer.dart';
import 'notify.dart';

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
  static final _fx = AudioPlayer();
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
      await p.play(AssetSource(strong ? 'sounds/done.mp3' : 'sounds/tap_${_i++ % 3}.mp3'));
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  static Future<void> reveal() async {
    if (!store.sound) return;
    try {
      await _fx.stop();
      await _fx.play(AssetSource('sounds/reveal.mp3'));
    } catch (_) {}
  }

  static final _ban = AudioPlayer();

  static Future<void> _fxPlay(AudioPlayer p, String f) async {
    if (!store.sound) return;
    try {
      await p.stop();
      await p.play(AssetSource('sounds/$f.mp3'));
    } catch (_) {}
  }

  static Future<void> wrong() => _fxPlay(_fx, 'wrong');
  static Future<void> alarm() => _fxPlay(_fx, 'alarm');
  static Future<void> bannerIn() => _fxPlay(_ban, 'banner_in');
  static Future<void> bannerOut() => _fxPlay(_ban, 'banner_out');

  static Future<void> section(String id) async {
    try {
      await _sec.stop();
      await _sec.play(AssetSource('sounds/sec_$id.mp3'));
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
    final keepM = 'mt|${todayKey()}|';
    final keepV = 'tv|${todayKey()}';
    for (final k in p.getKeys().toList()) {
      if ((k.startsWith('c|') && !k.startsWith(keep)) ||
          (k.startsWith('tk|') && !k.startsWith(keepT)) ||
          (k.startsWith('mt|') && !k.startsWith(keepM)) ||
          (k.startsWith('tv|') && k != keepV)) {
        p.remove(k);
      }
    }
  }
  final SharedPreferences p;

  void refresh() => notifyListeners();

  bool get sound => p.getBool('sound') ?? true;
  bool get haptic => p.getBool('haptic') ?? true;

  bool get remind => p.getBool('remind') ?? true;
  int get remindHours => p.getInt('remindHours') ?? 2;

  double get fontScale => p.getDouble('fs') ?? 1.0;
  void setFontScale(double v) {
    p.setDouble('fs', v);
    notifyListeners();
  }

  void setRemind(bool v) {
    p.setBool('remind', v);
    if (!v) Notifier.clear();
    notifyListeners();
  }

  void setRemindHours(int h) {
    p.setInt('remindHours', h);
    notifyListeners();
  }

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
    Hist.add(1);
    Streak.update(s);
    feedback(strong: c + 1 >= d.target);
    notifyListeners();
  }

  void undoTaps(String s, List<String> ids) {
    for (final id in ids) {
      final c = count(s, id);
      if (c > 1) {
        p.setInt(_k(s, id), c - 1);
      } else {
        p.remove(_k(s, id));
      }
    }
    Hist.add(-ids.length);
    Streak.update(s);
    notifyListeners();
  }

  void resetItem(String s, String i) {
    p.remove(_k(s, i));
    Streak.update(s);
    notifyListeners();
  }

  void resetSection(Section s) {
    for (final d in s.items) {
      p.remove(_k(s.id, d.id));
    }
    Streak.update(s.id);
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
  await Notifier.init();
  migrateNames();
  Hist.prune();
  Notifier.syncPrayer();
  WidgetsBinding.instance.addObserver(_LifeObserver());
  final seen = store.p.getBool('onboarded') ?? false;
  runApp(App(home: seen ? const HomeGate() : const OnboardingPage()));
  if (store.sound) Sounds.section('welcome');
  if (!(store.p.getBool('askedNotif') ?? false)) {
    store.p.setBool('askedNotif', true);
    Notifier.askPermission();
  }
}

class _LifeObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      Notifier.clear();
      Notifier.syncPrayer();
    } else if (s == AppLifecycleState.paused) {
      Notifier.sync();
    }
  }
}

class App extends StatelessWidget {
  const App({super.key, required this.home});
  final Widget home;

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
      home: home,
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

class _TileData {
  final Object icon;
  final String title, sub;
  final VoidCallback onTap;
  const _TileData(this.icon, this.title, this.sub, this.onTap);
}

/// يعرض إشعار المهام مرة واحدة عند دخول التطبيق.
class HomeGate extends StatefulWidget {
  const HomeGate({super.key});
  @override
  State<HomeGate> createState() => _HomeGateState();
}

class _HomeGateState extends State<HomeGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showTaskBanner(context);
    });
  }

  @override
  Widget build(BuildContext context) => const HomePage();
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext c, Widget w, String id) {
    if (store.sound) Sounds.section(id);
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));
  }

  Widget _basic(BuildContext c, Object icon, String title, String sub, String topic, Widget page) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(backgroundColor: const Color(0xFF1B3566), child: appIcon(icon, gold, 24)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(sub),
        trailing: levelChip(topic),
        onTap: () => _open(c, page, 'academy'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final done = sections.fold<int>(0, (a, s) => a + store.doneCount(s));
        final total = sections.fold<int>(0, (a, s) => a + s.items.length);
        final lib1 = findSection('duas')!, lib2 = findSection('hadith')!;
        final tiles = <_TileData>[
          for (final s in sections)
            if (s.id != 'duas' && s.id != 'hadith')
              _TileData(s.icon, s.title, '${store.doneCount(s)}/${s.items.length}',
                  () => _open(context, SectionPage(section: s), s.id)),
          _TileData(Icons.auto_stories, 'مكتبة الأدعية والأحاديث',
              '${store.doneCount(lib1) + store.doneCount(lib2)}/${lib1.items.length + lib2.items.length}',
              () => _open(context, const LibraryPage(), 'library')),
          _TileData(Icons.auto_awesome, 'أسماء الله الحسنى', '99 اسمًا',
              () => _open(context, const NamesPage(), 'names')),
          _TileData(Icons.mosque, 'أوقات الصلاة', 'الفجر والغروب ومنتصف الليل',
              () => _open(context, const PrayerTimesPage(), 'prayer')),
          _TileData(Icons.task_alt, 'المهام اليومية', 'دراسة وعمل وبيت',
              () => _open(context, const MyTasksPage(), 'mytasks')),
          _TileData(Icons.school, 'أكاديمية المؤمن', 'تعلّم واختبر',
              () => _open(context, const AcademyPage(), 'academy')),
          _TileData('beads', 'السبحة', 'عدّاد التسبيح',
              () => _open(context, const TasbihPage(), 'tasbih')),
          _TileData(Icons.favorite, 'المفضلة', '${store.favs.length}',
              () => _open(context, const FavsPage(), 'favs')),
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
                        colors: [Color(0xFF1B3566), navy2],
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
                                  tooltip: 'الإعدادات',
                                  onPressed: () => _open(context, const SettingsPage(), 'settings'),
                                  icon: const Icon(Icons.settings, color: gold),
                                ),
                              ],
                            ),
                            Text('العبادات والمستحبات', style: TextStyle(color: cs.onSurfaceVariant)),
                            const SizedBox(height: 10),
                            const _HeaderClock(),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : done / total,
                                minHeight: 8,
                                backgroundColor: Colors.white12,
                                color: gold,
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
                const SizedBox(height: 16),
                _Strip(tiles: tiles),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text('الأساسيات', style: TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 2, 4, 6),
                  child: Text('ابدأ بهذه الأسس ثم تدرّج', style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 13)),
                ),
                _basic(context, Icons.foundation, 'حفظ أصول الدين', 'الأصول الخمسة', 'usul',
                    const LearnPage(topic: 'usul', title: 'أصول الدين الخمسة')),
                _basic(context, Icons.account_tree, 'حفظ فروع الدين', 'الفروع العشرة', 'furu',
                    const LearnPage(topic: 'furu', title: 'فروع الدين العشرة')),
                _basic(context, Icons.groups, 'الأئمة الاثنا عشر', 'الأسماء والترتيب', 'imams', const ImamsPage()),
                _basic(context, Icons.self_improvement, 'كيفية الصلاة', 'الخطوات وعدد الركعات', 'salah', const PrayerPage()),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Strip extends StatefulWidget {
  const _Strip({required this.tiles});
  final List<_TileData> tiles;
  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> with SingleTickerProviderStateMixin {
  final ScrollController _sc = ScrollController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _hold = false;
  Timer? _resume;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((e) {
      final dt = (e - _last).inMicroseconds / 1e6;
      _last = e;
      if (_hold || !_sc.hasClients) return;
      _sc.jumpTo(_sc.offset + 36 * dt);
    })..start();
  }

  @override
  void dispose() {
    _resume?.cancel();
    _ticker.dispose();
    _sc.dispose();
    super.dispose();
  }

  void _down() {
    _resume?.cancel();
    _hold = true;
  }

  void _up() {
    _resume?.cancel();
    _resume = Timer(const Duration(milliseconds: 1500), () => _hold = false);
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.tiles.length;
    return Container(
      height: 176,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: gold.withOpacity(0.2)),
      ),
      // اتجاه LTR هنا حتى تتحرك المربعات من اليمين إلى اليسار وتظهر من اليمين دائمًا
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Listener(
          onPointerDown: (_) => _down(),
          onPointerUp: (_) => _up(),
          onPointerCancel: (_) => _up(),
          child: ListView.builder(
            controller: _sc,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 27),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _SquareTile(data: widget.tiles[i % n]),
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareTile extends StatelessWidget {
  const _SquareTile({required this.data});
  final _TileData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 122,
      height: 122,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [Color(0xFF1B3566), navy2],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            border: Border.all(color: gold.withOpacity(0.35)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: data.onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  appIcon(data.icon, gold, 30),
                  const SizedBox(height: 6),
                  Text(data.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, height: 1.3)),
                  const SizedBox(height: 2),
                  Text(data.sub, style: const TextStyle(color: Color(0xFF9FB2D8), fontSize: 11)),
                ],
              ),
              ),
            ),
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
        title: const Text('إعادة القسم'),
        content: const Text('هل تريد إعادة هذا القسم إلى الصفر لهذا اليوم؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('إعادة')),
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
              IconButton(tooltip: 'إعادة القسم', onPressed: () => _confirmReset(context), icon: const Icon(Icons.sync)),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (streakIds.contains(section.id)) StreakBadge(section.id),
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
                child: Text('اضغط على الذكر للعدّ • اضغط مطولًا لتصفيره\n$_footer',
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

class DhikrCard extends StatefulWidget {
  const DhikrCard({super.key, required this.sectionId, required this.d});
  final String sectionId;
  final Dhikr d;

  @override
  State<DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<DhikrCard> with SingleTickerProviderStateMixin {
  final List<FxDot> _dots = [];
  int _vFilled = -1, _lastCount = 0, _flashUntil = 0, _doneAt = 0;
  Offset? _tapPos;
  Size _size = Size.zero;
  AnimationController? _ctl;

  int _now() => DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    if (widget.d.target > 1) {
      _ctl = AnimationController(vsync: this, duration: const Duration(seconds: 1))..addListener(_onFrame);
    }
  }

  @override
  void dispose() {
    _ctl?.dispose();
    super.dispose();
  }

  void _arrive() {
    if (_vFilled >= widget.d.target) return;
    _vFilled++;
    if (_vFilled >= widget.d.target) {
      _doneAt = _now();
      _flashUntil = _doneAt + 1000;
      if (_ctl != null && !_ctl!.isAnimating) _ctl!.repeat();
    }
  }

  void _onFrame() {
    final now = _now();
    final n = _dots.where((x) => now - x.start >= x.dur).length;
    if (n > 0) {
      _dots.removeWhere((x) => now - x.start >= x.dur);
      for (var i = 0; i < n; i++) {
        _arrive();
      }
    }
    if (_dots.isEmpty && now >= _flashUntil && _ctl!.isAnimating) _ctl!.stop();
  }

  void _spawn() {
    if (_ctl == null || _size.isEmpty || _dots.length >= 12) {
      _arrive();
      return;
    }
    final rnd = math.Random();
    final frac = ((_vFilled + _dots.length + 1) / widget.d.target).clamp(0.0, 1.0).toDouble();
    final p3 = framePoint(_size, frac);
    final p0 = _tapPos ?? Offset(_size.width / 2, _size.height / 2);
    final v = p3 - p0;
    final perp = Offset(-v.dy, v.dx) / (v.distance + 0.001);
    final p1 = p0 + v * 0.33 + perp * (rnd.nextDouble() * 90 - 45);
    final p2 = p0 + v * 0.66 + perp * (rnd.nextDouble() * 90 - 45);
    _dots.add(FxDot(p0, p1, p2, p3, _now(), 1000 + rnd.nextInt(500), rnd.nextDouble() * 6.28));
    if (!_ctl!.isAnimating) _ctl!.repeat();
  }

  void _onTap() {
    final sid = widget.sectionId, d = widget.d;
    if (Guard.tap(context, sid, item: d.id, onViolation: (ids) => store.undoTaps(sid, ids))) {
      final before = store.count(sid, d.id);
      store.tap(sid, d);
      if (d.target > 1 && before < d.target && store.count(sid, d.id) > before) _spawn();
    }
  }

  Widget _meta(String label, String v) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: '$label: ', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
            TextSpan(text: v),
          ]),
          style: TextStyle(fontSize: 13 * store.fontScale, height: 1.6, color: const Color(0xFFC9D6F2)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final sectionId = widget.sectionId, d = widget.d;
    final c = store.count(sectionId, d.id);
    final done = c >= d.target;
    final single = d.target == 1;
    final fav = store.isFav(sectionId, d.id);
    if (!single) {
      if (_vFilled < 0 || c < _lastCount) {
        _dots.clear();
        _vFilled = c.clamp(0, d.target).toInt();
        _doneAt = 0;
      }
      _lastCount = c;
    }
    return Card(
      color: done ? const Color(0xFF123B2E) : null,
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTapDown: (t) => _tapPos = t.localPosition,
        onTap: _onTap,
        onLongPress: () => store.resetItem(sectionId, d.id),
        child: Stack(
          children: [
            Padding(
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
                  Text(d.text, textAlign: TextAlign.center, style: TextStyle(fontSize: 21 * store.fontScale, height: 2)),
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
            if (!single && _ctl != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: LayoutBuilder(
                    builder: (context, cons) {
                      _size = cons.biggest;
                      return AnimatedBuilder(
                        animation: _ctl!,
                        builder: (context, _) {
                          final t = _now();
                          final fl = _doneAt == 0 ? 0.0 : ((_doneAt + 600 - t) / 600).clamp(0.0, 1.0).toDouble();
                          final full = _vFilled >= d.target;
                          final pr = full ? 1.0 : (_vFilled / d.target).clamp(0.0, 1.0).toDouble();
                          final g = !full ? 0.0 : (_doneAt == 0 ? 1.0 : ((t - _doneAt) / 1000).clamp(0.0, 1.0).toDouble());
                          return CustomPaint(size: cons.biggest, painter: FramePainter(pr, List.of(_dots), t, fl, g));
                        },
                      );
                    },
                  ),
                ),
              ),
          ],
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
          if (parts[0] == 'names') {
            final ni = int.tryParse(parts[1].substring(1));
            if (ni != null && ni >= 0 && ni < nameList.length) cards.add(NameFavCard(ni));
            continue;
          }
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
                    child: Text('لم تضف شيئًا بعد. اضغط على ♡ في أي ذكر لحفظه هنا.',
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

class _TasbihPageState extends State<TasbihPage> with SingleTickerProviderStateMixin {
  static const stages = [
    ('اللَّهُ أَكْبَرُ', 34),
    ('الْحَمْدُ لِلَّهِ', 33),
    ('سُبْحَانَ اللَّهِ', 33),
  ];
  bool zahra = true;
  int stage = 0, count = 0, total = 0;

  // حالة الدائرة المرئية: تتأخر ثانية عن العدّ لأنها تمتلئ عند وصول النقاط
  int vStage = 0, vFilled = 0, _flashUntil = 0;
  final List<FxDot> _dots = [];
  Offset? _lastTap;
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 1))
    ..addListener(_onFrame);

  int _now() => DateTime.now().millisecondsSinceEpoch;
  int get _limit => zahra ? (vStage < stages.length ? stages[vStage].$2 : 1) : 1000;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _syncRing() {
    _dots.clear();
    vStage = zahra ? stage : 0;
    vFilled = zahra ? count : total % 1000;
  }

  void _arrive() {
    if (zahra && vStage >= stages.length) return;
    vFilled++;
    if (vFilled >= _limit) {
      _flashUntil = _now() + 600;
      if (zahra) vStage++;
      vFilled = 0;
      if (!_c.isAnimating) _c.repeat();
    }
  }

  void _onFrame() {
    final now = _now();
    final done = _dots.where((d) => now - d.start >= d.dur).toList();
    if (done.isNotEmpty) {
      _dots.removeWhere((d) => now - d.start >= d.dur);
      for (var i = 0; i < done.length; i++) {
        _arrive();
      }
    }
    if (_dots.isEmpty && now >= _flashUntil && _c.isAnimating) _c.stop();
  }

  void _spawn() {
    if (_dots.length >= 12) {
      _arrive();
      return;
    }
    final rnd = math.Random();
    final lim = _limit;
    final frac = ((vFilled + _dots.length + 1) / lim).clamp(0.0, 1.0).toDouble();
    final ang = -math.pi / 2 + 2 * math.pi * frac;
    const c = Offset(140, 140);
    final p3 = c + Offset(math.cos(ang), math.sin(ang)) * 132;
    final p0 = _lastTap ?? c;
    final d = p3 - p0;
    final perp = Offset(-d.dy, d.dx) / (d.distance + 0.001);
    final p1 = p0 + d * 0.33 + perp * (rnd.nextDouble() * 120 - 60);
    final p2 = p0 + d * 0.66 + perp * (rnd.nextDouble() * 120 - 60);
    _dots.add(FxDot(p0, p1, p2, p3, _now(), 1000 + rnd.nextInt(500), rnd.nextDouble() * 6.28));
    if (!_c.isAnimating) _c.repeat();
  }

  void _reset() => setState(() {
        stage = 0;
        count = 0;
        total = 0;
        _syncRing();
      });

  void _undo(int k) {
    setState(() {
      if (zahra) {
        var c = count - k;
        while (c < 0 && stage > 0) {
          stage--;
          c += stages[stage].$2;
        }
        count = c < 0 ? 0 : c;
      } else {
        total = total - k < 0 ? 0 : total - k;
      }
      _syncRing();
    });
  }

  void _tap() {
    if (!Guard.tap(context, 'tasbih', onViolation: (items) {
      _undo(items.length);
      Hist.add(-items.length);
    })) return;
    Hist.add(1);
    var counted = true;
    setState(() {
      if (zahra) {
        if (stage >= stages.length) {
          counted = false;
          return;
        }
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
    if (counted) _spawn();
  }

  @override
  Widget build(BuildContext context) {
    final finished = zahra && stage >= stages.length;
    final now = _now();
    final flash = ((_flashUntil - now) / 600).clamp(0.0, 1.0).toDouble();
    final vDone = zahra && vStage >= stages.length;
    final progress = (flash > 0 || vDone) ? 1.0 : vFilled / _limit;
    final big = zahra ? (finished ? '✓' : '$count') : '$total';
    return Scaffold(
      appBar: AppBar(
        title: const Text('السبحة'),
        actions: [IconButton(tooltip: 'إعادة', onPressed: _reset, icon: const Icon(Icons.sync))],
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
                  _syncRing();
                }),
              ),
              ChoiceChip(
                label: const Text('عدّاد حر'),
                selected: !zahra,
                onSelected: (_) => setState(() {
                  zahra = false;
                  total = 0;
                  _syncRing();
                }),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 280,
                height: 280,
                child: Stack(
                  children: [
                    Center(
                      child: GestureDetector(
                        onTapDown: (d) => _lastTap = d.localPosition + const Offset(20, 20),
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
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (zahra && !finished)
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(stages[stage].$1,
                                        style: const TextStyle(fontSize: 26, color: gold, fontWeight: FontWeight.bold)),
                                  ),
                                if (finished)
                                  const Text('تقبّل الله',
                                      style: TextStyle(fontSize: 24, color: gold, fontWeight: FontWeight.bold)),
                                Text(big, style: TextStyle(fontSize: zahra ? 64 : 72, fontWeight: FontWeight.bold)),
                                if (!finished)
                                  Text('من ${zahra ? stages[stage].$2 : 1000}',
                                      style: const TextStyle(color: Color(0xFF9FB2D8))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _c,
                          builder: (context, _) {
                            final t = _now();
                            final fl = ((_flashUntil - t) / 600).clamp(0.0, 1.0).toDouble();
                            final pr = (fl > 0 || vDone) ? 1.0 : vFilled / _limit;
                            final g = vDone ? 1.0 : (fl > 0 ? 1 - fl : 0.0);
                            return CustomPaint(painter: RingPainter(pr, List.of(_dots), t, fl, g));
                          },
                        ),
                      ),
                    ),
                  ],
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




// ---------- Custom icons ----------
Widget appIcon(Object icon, Color color, double size) {
  if (icon is IconData) return Icon(icon, color: color, size: size);
  return SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _CustomIconPainter(icon as String, color)),
  );
}

class _CustomIconPainter extends CustomPainter {
  _CustomIconPainter(this.kind, this.color);
  final String kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size sz) {
    final w = sz.width, h = sz.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    if (kind == 'beads') {
      final c = Offset(w / 2, h * 0.38);
      final r = w * 0.32;
      for (var i = 0; i < 12; i++) {
        final a = 2 * math.pi * i / 12;
        canvas.drawCircle(Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a)), w * 0.065, fill);
      }
      canvas.drawLine(Offset(w / 2, c.dy + r), Offset(w / 2, h * 0.76), stroke..strokeWidth = w * 0.04);
      canvas.drawCircle(Offset(w / 2, h * 0.7), w * 0.055, fill);
      for (final dx in [-0.06, 0.0, 0.06]) {
        canvas.drawLine(Offset(w * (0.5 + dx), h * 0.78), Offset(w * (0.5 + dx * 1.4), h * 0.96), stroke..strokeWidth = w * 0.035);
      }
    } else {
      // prayer rug with mihrab arch
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.17, h * 0.12, w * 0.66, h * 0.76), Radius.circular(w * 0.06));
      canvas.drawRRect(rect, stroke);
      final arch = Path()
        ..moveTo(w * 0.32, h * 0.6)
        ..lineTo(w * 0.32, h * 0.4)
        ..quadraticBezierTo(w * 0.32, h * 0.26, w * 0.5, h * 0.2)
        ..quadraticBezierTo(w * 0.68, h * 0.26, w * 0.68, h * 0.4)
        ..lineTo(w * 0.68, h * 0.6);
      canvas.drawPath(arch, stroke..strokeWidth = w * 0.06);
      for (final dx in [0.3, 0.4, 0.5, 0.6, 0.7]) {
        canvas.drawLine(Offset(w * dx, h * 0.88), Offset(w * dx, h * 0.96), stroke..strokeWidth = w * 0.04);
        canvas.drawLine(Offset(w * dx, h * 0.04), Offset(w * dx, h * 0.12), stroke..strokeWidth = w * 0.04);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CustomIconPainter old) => old.kind != kind || old.color != color;
}

class _HeaderClock extends StatefulWidget {
  const _HeaderClock();
  @override
  State<_HeaderClock> createState() => _HeaderClockState();
}

class _HeaderClockState extends State<_HeaderClock> {
  late final Timer _t;
  DateTime now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  void _months() {
    final cur = toHijri(now).m - 1;
    showModalBottomSheet(
      context: context,
      backgroundColor: navy2,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(12),
          children: [
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('الأشهر الهجرية', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            for (var i = 0; i < 12; i++)
              ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: i == cur ? gold : const Color(0xFF1B3566),
                  foregroundColor: i == cur ? navy : null,
                  child: Text('${i + 1}', style: const TextStyle(fontSize: 12)),
                ),
                title: Text(hijriMonths[i],
                    style: TextStyle(
                        fontWeight: i == cur ? FontWeight.bold : FontWeight.normal, color: i == cur ? gold : null)),
                trailing: i == cur ? const Text('الحالي', style: TextStyle(color: gold, fontSize: 12)) : null,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = toHijri(now);
    final hr = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final time = '$hr:${_two(now.minute)}:${_two(now.second)}';
    final ampm = now.hour < 12 ? 'ص' : 'م';
    final dim = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(time, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: gold)),
            const SizedBox(width: 6),
            Text(ampm, style: const TextStyle(fontSize: 18, color: gold)),
          ],
        ),
        InkWell(
          onTap: _months,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${weekDays[now.weekday - 1]} ${h.d} ',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: gold.withOpacity(0.6)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(hijriMonths[h.m - 1],
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: gold)),
                    const Icon(Icons.expand_more, color: gold, size: 18),
                  ]),
                ),
                Text(' ${h.y} هـ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        Text('${now.day}/${now.month}/${now.year} م  •  تقويم حسابي قد يختلف يومًا عن الرؤية',
            style: TextStyle(color: dim, fontSize: 12)),
      ],
    );
  }
}
