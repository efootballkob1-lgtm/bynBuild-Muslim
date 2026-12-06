import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';

final _r = Random();

class Item {
  final String name, meaning;
  const Item(this.name, this.meaning);
}

const usul = [
  Item('التوحيد', 'الإيمان بأن الله سبحانه وتعالى واحد لا شريك له، وهو الخالق والمدبر والرازق، ولا يشبهه شيء.'),
  Item('العدل', 'الإيمان بأن الله تعالى عادل، لا يظلم أحدًا، ولا يفعل القبيح، وكل أفعاله قائمة على الحكمة والعدل.'),
  Item('النبوة', 'الإيمان بأن الله أرسل الأنبياء لهداية البشر، وأن خاتم الأنبياء هو محمد بن عبد الله صلى الله عليه وآله وسلم.'),
  Item('الإمامة', 'الإيمان بأن الله جعل بعد رسول الله صلى الله عليه وآله أئمة هداة من أهل بيته عليهم السلام، وهم اثنا عشر إمامًا.'),
  Item('المعاد', 'الإيمان بأن الله يبعث الناس بعد الموت للحساب والجزاء، فيجازي المحسن بإحسانه ويحاسب الإنسان على أعماله.'),
];

const furu = [
  Item('الصلاة', 'عبادة يؤديها المسلم في أوقات محددة، ويتوجه فيها إلى الله تعالى بالركوع والسجود والذكر.'),
  Item('الصوم', 'الإمساك عن المفطرات من طلوع الفجر إلى غروب الشمس بنية العبادة.'),
  Item('الزكاة', 'حق مالي شرعي يجب في أموال معينة عند تحقق شروطه.'),
  Item('الخمس', 'حق شرعي مالي يجب في موارد محددة، ومن أهمها أرباح المكاسب الفائضة عن مؤونة السنة وفق شروطه.'),
  Item('الحج', 'قصد بيت الله الحرام لأداء مناسك الحج عند تحقق شروط وجوبه.'),
  Item('الجهاد', 'بذل الجهد في سبيل الله والدفاع عن الحق، وله أحكام وشروط شرعية خاصة.'),
  Item('الأمر بالمعروف', 'دعوة الآخرين إلى الخير والطاعة بالأسلوب المناسب ووفق الشروط الشرعية.'),
  Item('النهي عن المنكر', 'السعي إلى منع المعصية والمنكر وفق الضوابط الشرعية وبالحكمة والأسلوب الصحيح.'),
  Item('التولي', 'محبة الله ورسوله وأهل بيته عليهم السلام وموالاة أوليائهم.'),
  Item('التبري', 'البراءة من أعداء الله والحق، وفق المعنى والضوابط الشرعية.'),
];

class Imam {
  final int n;
  final String title, father, laqab;
  const Imam(this.n, this.title, this.father, this.laqab);
}

const imams = [
  Imam(1, 'الإمام علي بن أبي طالب', 'أبو طالب', 'أمير المؤمنين'),
  Imam(2, 'الإمام الحسن المجتبى', 'الإمام علي بن أبي طالب', 'المجتبى'),
  Imam(3, 'الإمام الحسين', 'الإمام علي بن أبي طالب', 'سيد الشهداء'),
  Imam(4, 'الإمام علي بن الحسين زين العابدين', 'الإمام الحسين', 'زين العابدين، السجاد'),
  Imam(5, 'الإمام محمد الباقر', 'الإمام علي بن الحسين زين العابدين', 'الباقر'),
  Imam(6, 'الإمام جعفر الصادق', 'الإمام محمد الباقر', 'الصادق'),
  Imam(7, 'الإمام موسى الكاظم', 'الإمام جعفر الصادق', 'الكاظم'),
  Imam(8, 'الإمام علي الرضا', 'الإمام موسى الكاظم', 'الرضا'),
  Imam(9, 'الإمام محمد الجواد', 'الإمام علي الرضا', 'الجواد'),
  Imam(10, 'الإمام علي الهادي', 'الإمام محمد الجواد', 'الهادي'),
  Imam(11, 'الإمام الحسن العسكري', 'الإمام علي الهادي', 'العسكري'),
  Imam(12, 'الإمام المهدي (الحجة بن الحسن)', 'الإمام الحسن العسكري', 'الحجة القائم'),
];

String _salam(Imam i) => i.n == 12 ? 'عجّل الله تعالى فرجه الشريف' : 'عليه السلام';

const dailyTasks = [
  'حفظ ثلاث آيات من القرآن الكريم',
  'مراجعة الآيات المحفوظة سابقًا',
  'حفظ حديث واحد عن أهل البيت عليهم السلام',
  'قراءة شرح الحديث وفهم معناه',
  'حفظ أصل من أصول الدين أو مراجعته',
  'حفظ فرع من فروع الدين أو مراجعته',
  'مراجعة أسماء الأئمة الاثني عشر',
  'تعلّم حكم شرعي جديد',
  'مراجعة آية الكرسي',
  'المحافظة على الصلوات اليومية',
  'قراءة تعقيب واحد بعد الصلاة',
  'تعلّم مسألة من مسائل الوضوء أو الصلاة',
  'تطبيق خلق إسلامي في التعامل مع الآخرين',
];

// ---------- Quiz ----------
class Q {
  final String text, explain;
  final List<String> options;
  final int answer;
  Q(this.text, this.options, this.answer, [this.explain = '']);
}

Q _mk(String t, String correct, List<String> pool, {int n = 4, String ex = ''}) {
  final d = pool.where((e) => e != correct).toList()..shuffle(_r);
  final opts = [correct, ...d.take(n - 1)]..shuffle(_r);
  return Q(t, opts, opts.indexOf(correct), ex);
}

List<Q> _take(List<Q> pool, [int n = 5]) {
  pool.shuffle(_r);
  return pool.take(n).toList();
}

List<Q> usulQuiz() {
  final names = usul.map((e) => e.name).toList();
  return _take([
    for (final u in usul)
      _mk('أي أصل من أصول الدين معناه: «${u.meaning}»', u.name, names, ex: 'الجواب: ${u.name}'),
    _mk('كم عدد أصول الدين؟', '5', ['3', '4', '5', '10']),
    for (final u in usul.take(3)) _mk('«${u.name}» من:', 'أصول الدين', ['أصول الدين', 'فروع الدين'], n: 2),
    for (final f in furu.take(2)) _mk('«${f.name}» من:', 'فروع الدين', ['أصول الدين', 'فروع الدين'], n: 2),
  ]);
}

List<Q> furuQuiz() {
  final names = furu.map((e) => e.name).toList();
  return _take([
    for (final f in furu)
      _mk('أي فرع من فروع الدين معناه: «${f.meaning}»', f.name, names, ex: 'الجواب: ${f.name}'),
    _mk('كم عدد فروع الدين؟', '10', ['5', '8', '10', '12']),
    for (final f in furu.take(3)) _mk('«${f.name}» من:', 'فروع الدين', ['أصول الدين', 'فروع الدين'], n: 2),
    for (final u in usul.take(2)) _mk('«${u.name}» من:', 'أصول الدين', ['أصول الدين', 'فروع الدين'], n: 2),
  ]);
}

List<Q> imamQuiz() {
  final titles = imams.map((e) => e.title).toList();
  final nums = [for (var i = 1; i <= 12; i++) '$i'];
  return _take([
    for (final i in imams) _mk('من هو الإمام رقم ${i.n} من الأئمة الاثني عشر؟', i.title, titles),
    for (final i in imams.skip(1))
      _mk('من والد ${i.title}؟', imams[i.n - 2].title, titles),
    for (final i in imams)
      _mk('ما ترتيب ${i.title} بين الأئمة الاثني عشر؟', '${i.n}', nums),
  ]);
}

// ---------- Progress ----------
String levelOf(String topic) {
  final s = store.p.getInt('qs|$topic');
  if (s == null) return 'مبتدئ';
  if (s >= 5) return 'متقن';
  if (s >= 3) return 'متقدم';
  return 'يحتاج إلى مراجعة';
}

bool needsReview(String topic) {
  final t = store.p.getInt('qt|$topic');
  if (t == null) return false;
  return DateTime.now().millisecondsSinceEpoch - t > 3 * 24 * 3600 * 1000;
}

Color levelColor(String l) {
  switch (l) {
    case 'متقن':
      return green;
    case 'متقدم':
      return gold;
    case 'يحتاج إلى مراجعة':
      return const Color(0xFFFF9F4A);
    default:
      return const Color(0xFF9FB2D8);
  }
}

Widget levelChip(String topic, {bool plain = false}) {
  final l = levelOf(topic);
  final c = (plain && l == 'متقن') ? gold : levelColor(l);
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: c.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c),
        ),
        child: Text(l, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
      if (needsReview(topic))
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text('حان وقت المراجعة', style: TextStyle(fontSize: 11, color: Color(0xFFFF9F4A))),
        ),
    ],
  );
}

const _note =
    'المحتوى تعليمي مبسّط. للتفاصيل الفقهية والشرعية راجع رسالة المرجع (السيد السيستاني دام ظله).';

// ---------- Pages ----------
class AcademyPage extends StatelessWidget {
  const AcademyPage({super.key});

  void _go(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

  Widget _card(BuildContext c, IconData icon, String title, String sub, String? topic, Widget page) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: green.withOpacity(0.18),
          child: Icon(icon, color: green),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        subtitle: Text(sub),
        trailing: topic == null ? const Icon(Icons.chevron_left) : levelChip(topic),
        onTap: () {
          if (store.sound) Sounds.section('academy');
          _go(c, page);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('أكاديمية المؤمن')),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('تعلّم دينك، افهم عقيدتك، واعرف سيرة أهل بيت نبيك عليهم أفضل الصلاة والسلام',
                  textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 15, height: 1.7)),
            ),
            _card(context, Icons.looks_one, 'أصول الدين الخمسة', 'تعلّم ثم اختبر نفسك', 'usul',
                const LearnPage(topic: 'usul', title: 'أصول الدين الخمسة')),
            _card(context, Icons.looks_two, 'فروع الدين العشرة', 'تعلّم ثم اختبر نفسك', 'furu',
                const LearnPage(topic: 'furu', title: 'فروع الدين العشرة')),
            _card(context, Icons.groups, 'الأئمة الاثني عشر', 'الأسماء والترتيب والآباء', 'imams',
                const ImamsPage()),
            _card(context, Icons.mosque, 'كيفية الصلاة', 'الخطوات وعدد الركعات', 'salah', const PrayerPage()),
            _card(context, Icons.checklist, 'المهام اليومية', 'قائمة تنجزها كل يوم', null, const TasksPage()),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('المراحل القادمة تُضاف تدريجيًا: القرآن وآية الكرسي وتفاصيل الصلاة والأحكام والأخلاق.\n$_note',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.6)),
            ),
          ],
        ),
      ),
    );
  }
}

class LearnPage extends StatelessWidget {
  const LearnPage({super.key, required this.topic, required this.title});
  final String topic, title;

  @override
  Widget build(BuildContext context) {
    final list = topic == 'usul' ? usul : furu;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (var i = 0; i < list.length; i++)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      CircleAvatar(
                          radius: 14,
                          backgroundColor: green,
                          child: Text('${i + 1}', style: const TextStyle(color: navy, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 10),
                      Text(list[i].name, style: const TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 10),
                    Text(list[i].meaning, style: const TextStyle(fontSize: 17, height: 1.9)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: navy, padding: const EdgeInsets.all(14)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => QuizPage(
                    topic: topic, title: 'اختبار: $title', build: topic == 'usul' ? usulQuiz : furuQuiz))),
            icon: const Icon(Icons.quiz),
            label: const Text('ابدأ الاختبار', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(_note,
                textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class ImamsPage extends StatefulWidget {
  const ImamsPage({super.key});
  @override
  State<ImamsPage> createState() => _ImamsPageState();
}

class _ImamsPageState extends State<ImamsPage> {
  bool hide = false;
  final Set<int> shown = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأئمة الاثنا عشر')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SwitchListTile(
            value: hide,
            activeColor: green,
            title: const Text('وضع التسميع'),
            subtitle: const Text('أخفِ الأسماء واضغط على البطاقة لتكشف الجواب'),
            onChanged: (v) => setState(() {
              hide = v;
              shown.clear();
            }),
          ),
          for (final i in imams)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => setState(() => shown.contains(i.n) ? shown.remove(i.n) : shown.add(i.n)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                          backgroundColor: green,
                          child: Text('${i.n}', style: const TextStyle(color: navy, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 14),
                      Expanded(
                        child: hide && !shown.contains(i.n)
                            ? Text('الإمام رقم ${i.n}  •  اضغط للكشف',
                                style: const TextStyle(color: Color(0xFF9FB2D8), fontSize: 16))
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${i.title} ${_salam(i)}',
                                      style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold, height: 1.6)),
                                  Text('الوالد: ${i.father}', style: const TextStyle(fontSize: 14, height: 1.6)),
                                  Text('اللقب: ${i.laqab}', style: const TextStyle(fontSize: 14, height: 1.6)),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: navy, padding: const EdgeInsets.all(14)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => QuizPage(topic: 'imams', title: 'اختبار: الأئمة الاثني عشر', build: imamQuiz))),
            icon: const Icon(Icons.quiz),
            label: const Text('ابدأ الاختبار', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
                'تواريخ الولادة والشهادة غير مضمَّنة في هذا الإصدار لاختلاف الروايات فيها؛ تُضاف بعد توثيقها من المصادر المعتمدة.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.6)),
          ),
        ],
      ),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key, required this.topic, required this.title, required this.build});
  final String topic, title;
  final List<Q> Function() build;
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late List<Q> qs = widget.build();
  int i = 0, score = 0;
  int? picked;
  bool finished = false;

  void _pick(int k) {
    if (picked != null) return;
    setState(() {
      picked = k;
      if (k == qs[i].answer) {
        score++;
        store.feedback(strong: true);
      } else if (store.haptic) {
        HapticFeedback.vibrate();
      }
    });
  }

  void _next() {
    if (i + 1 >= qs.length) {
      store.p.setInt('qs|${widget.topic}', score);
      store.p.setInt('qt|${widget.topic}', DateTime.now().millisecondsSinceEpoch);
      store.refresh();
      setState(() => finished = true);
    } else {
      setState(() {
        i++;
        picked = null;
      });
    }
  }

  void _again() => setState(() {
        qs = widget.build();
        i = 0;
        score = 0;
        picked = null;
        finished = false;
      });

  @override
  Widget build(BuildContext context) {
    if (finished) {
      final l = levelOf(widget.topic);
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(score >= 3 ? Icons.emoji_events : Icons.menu_book, size: 72, color: levelColor(l)),
                const SizedBox(height: 12),
                Text('نتيجتك: $score من ${qs.length}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('مستواك: $l', style: TextStyle(fontSize: 20, color: levelColor(l), fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(score >= 5 ? 'ما شاء الله، أتقنت هذا الدرس' : 'راجع الدرس ثم أعد الاختبار حتى تتقنه',
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: navy),
                    onPressed: _again,
                    child: const Text('إعادة الاختبار')),
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('رجوع إلى الدرس')),
              ],
            ),
          ),
        ),
      );
    }
    final q = qs[i];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
                value: (i + 1) / qs.length, minHeight: 8, backgroundColor: Colors.white12, color: green),
          ),
          const SizedBox(height: 8),
          Text('السؤال ${i + 1} من ${qs.length}', style: const TextStyle(color: Color(0xFF9FB2D8))),
          const SizedBox(height: 16),
          Text(q.text, style: const TextStyle(fontSize: 20, height: 1.8, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          for (var k = 0; k < q.options.length; k++) _option(q, k),
          if (picked != null) ...[
            const SizedBox(height: 12),
            if (q.explain.isNotEmpty && picked != q.answer)
              Text(q.explain, style: const TextStyle(color: gold, fontSize: 15)),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.all(14)),
              onPressed: _next,
              child: Text(i + 1 >= qs.length ? 'إنهاء' : 'التالي', style: const TextStyle(fontSize: 17)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _option(Q q, int k) {
    Color? bg;
    Color border = gold.withOpacity(0.25);
    if (picked != null) {
      if (k == q.answer) {
        bg = green.withOpacity(0.25);
        border = green;
      } else if (k == picked) {
        bg = Colors.red.withOpacity(0.2);
        border = Colors.redAccent;
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: bg ?? navy2,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _pick(k),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Text(q.options[k], style: const TextStyle(fontSize: 17, height: 1.6)),
          ),
        ),
      ),
    );
  }
}

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  String _k(int i) => 'tk|${todayKey()}|$i';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final done = [for (var i = 0; i < dailyTasks.length; i++) if (store.p.getBool(_k(i)) ?? false) i].length;
        return Scaffold(
          appBar: AppBar(title: const Text('المهام اليومية')),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: done / dailyTasks.length, minHeight: 10, backgroundColor: Colors.white12, color: green),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('أنجزت $done من ${dailyTasks.length}', textAlign: TextAlign.center),
              ),
              for (var i = 0; i < dailyTasks.length; i++)
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: CheckboxListTile(
                    activeColor: green,
                    checkColor: navy,
                    value: store.p.getBool(_k(i)) ?? false,
                    title: Text(dailyTasks[i], style: const TextStyle(fontSize: 16)),
                    onChanged: (v) {
                      store.p.setBool(_k(i), v ?? false);
                      if (v == true) store.feedback(strong: true);
                      store.refresh();
                    },
                  ),
                ),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('تُصفَّر المهام تلقائيًا كل يوم',
                    textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12)),
              ),
            ],
          ),
        );
      },
    );
  }
}


// ---------- Prayer basics ----------
const prayerSteps = [
  Item('الاستعداد', 'الوضوء أو الغسل أو التيمم عند الحاجة، ودخول وقت الصلاة، واستقبال القبلة، وطهارة البدن واللباس ومكان الصلاة.'),
  Item('النية', 'القصد إلى أداء الصلاة امتثالًا لأمر الله تعالى وقربةً إليه.'),
  Item('تكبيرة الإحرام', 'قول «الله أكبر» عند الدخول في الصلاة.'),
  Item('القراءة', 'قراءة سورة الحمد ثم سورة بعدها في الركعتين الأوليين.'),
  Item('الركوع', 'الانحناء مع ذكر الركوع، ثم رفع الرأس والانتصاب قائمًا.'),
  Item('السجدتان', 'السجود على ما يصح السجود عليه مع ذكر السجود، ثم الجلوس بين السجدتين والسجدة الثانية.'),
  Item('التشهد', 'يُقرأ بعد الركعة الثانية، وفي الركعة الأخيرة من الصلاة.'),
  Item('التسليم', 'يُختم به الصلاة.'),
];

const prayerRakaat = [
  ('الفجر', '2'),
  ('الظهر', '4'),
  ('العصر', '4'),
  ('المغرب', '3'),
  ('العشاء', '4'),
];

List<Q> prayerQuiz() {
  const order = ['النية', 'تكبيرة الإحرام', 'القراءة', 'الركوع', 'الانتصاب بعد الركوع', 'السجدتان'];
  final all = ['النية', 'تكبيرة الإحرام', 'القراءة', 'الركوع', 'الانتصاب بعد الركوع', 'السجدتان', 'التشهد', 'التسليم'];
  return _take([
    for (var i = 0; i < order.length - 1; i++)
      _mk('في ترتيب أفعال الصلاة، ما الذي يأتي مباشرة بعد «${order[i]}»؟', order[i + 1], all),
    _mk('ما الذي يأتي مباشرة بعد التشهد الأخير؟', 'التسليم', all),
    for (final r in prayerRakaat)
      _mk('كم ركعة في صلاة ${r.$1}؟', r.$2, ['2', '3', '4', '5'], ex: 'صلاة ${r.$1}: ${r.$2} ركعات'),
    _mk('كم عدد الصلوات اليومية الواجبة؟', '5', ['3', '4', '5', '6']),
  ]);
}

class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('كيفية الصلاة')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (var i = 0; i < prayerSteps.length; i++)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      CircleAvatar(
                          radius: 14,
                          backgroundColor: green,
                          child: Text('${i + 1}', style: const TextStyle(color: navy, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 10),
                      Text(prayerSteps[i].name,
                          style: const TextStyle(color: gold, fontSize: 21, fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 10),
                    Text(prayerSteps[i].meaning, style: const TextStyle(fontSize: 17, height: 1.9)),
                  ],
                ),
              ),
            ),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('عدد ركعات الصلوات اليومية',
                      style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  for (final r in prayerRakaat)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text('صلاة ${r.$1}: ${r.$2} ركعات', style: const TextStyle(fontSize: 17)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: navy, padding: const EdgeInsets.all(14)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => QuizPage(topic: 'salah', title: 'اختبار: كيفية الصلاة', build: prayerQuiz))),
            icon: const Icon(Icons.quiz),
            label: const Text('ابدأ الاختبار', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
                'هذه خطوط عامة مبسّطة. أذكار الركوع والسجود والتشهد والتسليم ومبطلات الصلاة وأحكام الشك والسفر والقضاء تُضاف في مرحلة لاحقة بعد توثيقها من رسالة المرجع (السيد السيستاني دام ظله).',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.6)),
          ),
        ],
      ),
    );
  }
}
