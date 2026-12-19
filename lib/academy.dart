import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'streak.dart';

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

// ---------- Awards ----------
const ranks = ['مبتدئ', 'متوسط', 'محترف', 'مبدع', 'متقن', 'أسطوري'];
const rankColors = [
  Color(0xFF9FB2D8),
  Color(0xFF4DA3FF),
  Color(0xFFB57BFF),
  Color(0xFFFF8A4C),
  Color(0xFF2FBF7A),
  Color(0xFFFFD54A),
];
const rankIcons = [
  Icons.flag,
  Icons.star_half,
  Icons.workspace_premium,
  Icons.auto_awesome,
  Icons.verified,
  Icons.emoji_events,
];
const diffNames = ['سهل', 'متوسط', 'صعب', 'صعب جدًا', 'خبير'];
const diffColors = [
  Color(0xFF2FBF7A),
  Color(0xFF4DA3FF),
  Color(0xFFFF9F4A),
  Color(0xFFFF5C5C),
  Color(0xFFB57BFF),
];
const passScore = 4;

int rankOf(String topic) => store.p.getInt('rk|$topic') ?? 0;

bool needsReview(String topic) {
  final t = store.p.getInt('qt|$topic');
  if (t == null) return false;
  return DateTime.now().millisecondsSinceEpoch - t > 3 * 24 * 3600 * 1000;
}

Widget levelChip(String topic) {
  final r = rankOf(topic);
  final c = rankColors[r];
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
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(rankIcons[r], color: c, size: 14),
          const SizedBox(width: 4),
          Text(ranks[r], style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
      ),
      if (needsReview(topic))
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text('حان وقت المراجعة', style: TextStyle(fontSize: 11, color: Color(0xFFFF9F4A))),
        ),
    ],
  );
}

Widget stageDots(int rank) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= rank ? rankColors[i].withOpacity(0.25) : Colors.white10,
              border: Border.all(color: i <= rank ? rankColors[i] : Colors.white24, width: 2),
            ),
            child: i <= rank ? Icon(rankIcons[i], size: 14, color: rankColors[i]) : null,
          ),
      ],
    );

class QuizButton extends StatelessWidget {
  const QuizButton({super.key, required this.topic, required this.title});
  final String topic, title;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final rank = rankOf(topic);
        final stage = rank >= 5 ? 5 : rank + 1;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: green.withOpacity(0.10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: gold, width: 1.5),
          ),
          child: Column(
          children: [
            Text('مستواك: ${ranks[rank]}', style: TextStyle(color: rankColors[rank], fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            stageDots(rank),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: green, foregroundColor: navy, padding: const EdgeInsets.all(14)),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => QuizPage(topic: topic, title: 'اختبار: $title', stage: stage))),
              icon: const Icon(Icons.quiz),
              label: Text(
                  rank >= 5
                      ? 'مراجعة المرحلة الخامسة (${diffNames[4]})'
                      : 'ابدأ اختبار المرحلة $stage — ${diffNames[stage - 1]}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            Text('اجتز المرحلة بـ $passScore إجابات صحيحة من 5 لتنال الجائزة التالية',
                style: const TextStyle(color: Color(0xFF9FB2D8), fontSize: 12)),
          ],
       ));
      },
    );
  }
}

// ---------- Quiz ----------
class Q {
  final String text, explain;
  final List<String> options;
  final int answer;
  int diff = 0;
  Q(this.text, this.options, this.answer, [this.explain = '']);
}

Q _mk(String t, String correct, List<String> pool, {int n = 4, String ex = ''}) {
  final d = pool.where((e) => e != correct).toList()..shuffle(_r);
  final opts = [correct, ...d.take(n - 1)]..shuffle(_r);
  return Q(t, opts, opts.indexOf(correct), ex);
}

List<Q> _take(List<Q> pool, [int n = 5]) {
  final seen = <String>{};
  final u = pool.where((q) => seen.add(q.text)).toList()..shuffle(_r);
  return u.take(n).toList();
}

const ord = [
  'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس',
  'السابع', 'الثامن', 'التاسع', 'العاشر', 'الحادي عشر', 'الثاني عشر',
];

List<Q> _listPool(int s, List<Item> items, List<Item> others, String what, String otherWhat, String single) {
  final n = items.length;
  final names = items.map((e) => e.name).toList();
  final meanings = items.map((e) => e.meaning).toList();
  final cls = [what, otherWhat];
  final nums = [for (var i = 1; i <= n; i++) '$i'];
  Q notIn() {
    final pick = (List.of(items)..shuffle(_r)).take(3).map((e) => e.name).toList();
    final odd = others[_r.nextInt(others.length)].name;
    final opts = [...pick, odd]..shuffle(_r);
    return Q('أيّ مما يلي ليس من $what؟', opts, opts.indexOf(odd));
  }

  List<Q> p3() => [
        for (final it in items) _mk('ما معنى «${it.name}»؟', it.meaning, meanings),
        for (var k = 0; k < 3; k++) notIn(),
      ];
  List<Q> p4() => [
        for (var i = 0; i < n - 1; i++)
          _mk('ما الذي يأتي بعد «${names[i]}» في ترتيب $what؟', names[i + 1], names),
        for (var i = 1; i < n; i++)
          _mk('ما الذي يأتي قبل «${names[i]}» في ترتيب $what؟', names[i - 1], names),
        for (var i = 0; i < n; i++) _mk('ما ترتيب «${names[i]}» بين $what؟', '${i + 1}', nums),
      ];
  switch (s) {
    case 1:
      return [
        _mk('كم عدد $what؟', '$n', ['$n', '3', '5', '8', '10', '12']),
        for (final it in items) _mk('«${it.name}» من:', what, cls, n: 2),
        for (final o in others.take(3)) _mk('«${o.name}» من:', otherWhat, cls, n: 2),
        for (final it in items) _mk('أيّ $single معناه: «${it.meaning}»', it.name, names, n: 3),
      ];
    case 2:
      return [
        for (final it in items) _mk('أيّ $single من $what معناه: «${it.meaning}»', it.name, names),
        for (var i = 0; i < n; i++) _mk('ما الـ$single رقم ${i + 1} من $what؟', names[i], names),
      ];
    case 3:
      return p3();
    case 4:
      return p4();
    default:
      return [
        ...p3(),
        ...p4(),
        _mk('ما مجموع عدد أصول الدين وفروعه؟', '15', ['10', '13', '15', '16', '20'], n: 5),
        _mk('بكم يزيد عدد الفروع على عدد الأصول؟', '5', ['3', '4', '5', '6', '10'], n: 5),
      ];
  }
}

List<Q> _imamPool(int s) {
  final titles = imams.map((e) => e.title).toList();
  final laqabs = imams.map((e) => e.laqab).toList();
  final nums = [for (var i = 1; i <= 12; i++) '$i'];
  final counts = [for (var i = 0; i <= 11; i++) '$i'];
  final fathers = [...titles, 'أبو طالب'];
  switch (s) {
    case 1:
      return [
        _mk('كم عدد الأئمة الاثني عشر؟', '12', ['10', '11', '12', '14'], n: 3),
        for (final i in imams) _mk('من هو الإمام رقم ${i.n}؟', i.title, titles, n: 3),
      ];
    case 2:
      return [
        for (final i in imams) _mk('من هو الإمام ${ord[i.n - 1]} من الأئمة؟', i.title, titles),
        for (final i in imams) _mk('ما ترتيب ${i.title} بين الأئمة؟', '${i.n}', nums),
      ];
    case 3:
      return [
        for (final i in imams) _mk('من والد ${i.title}؟', i.father, fathers),
        for (final i in imams) _mk('ما لقب ${i.title}؟', i.laqab, laqabs),
      ];
    case 4:
      return [
        for (var k = 0; k < 11; k++) _mk('من الإمام الذي يأتي بعد ${imams[k].title}؟', imams[k + 1].title, titles),
        for (var k = 1; k < 12; k++) _mk('من الإمام الذي يأتي قبل ${imams[k].title}؟', imams[k - 1].title, titles),
      ];
    default:
      return [
        for (final i in imams) _mk('من الإمام الملقّب بـ«${i.laqab}»؟', i.title, titles, n: 5),
        for (final i in imams) _mk('من والد ${i.title}؟', i.father, fathers, n: 5),
        for (final i in imams)
          _mk('كم عدد الأئمة الذين جاؤوا بعد ${i.title}؟', '${12 - i.n}', counts, n: 5),
      ];
  }
}

List<Q> _salahPool(int s) {
  final names = prayerSteps.map((e) => e.name).toList();
  final nums = [for (var i = 1; i <= names.length; i++) '$i'];
  final prayers = prayerRakaat.map((e) => e.$1).toList();
  List<Q> rak() => [
        for (final r in prayerRakaat)
          _mk('كم ركعة في صلاة ${r.$1}؟', r.$2, ['2', '3', '4', '5'], ex: 'صلاة ${r.$1}: ${r.$2} ركعات'),
      ];
  List<Q> steps3() => [
        for (final st in prayerSteps) _mk('أيّ خطوة من خطوات الصلاة معناها: «${st.meaning}»', st.name, names),
        _mk('أيّ الصلوات اليومية ثلاث ركعات؟', 'المغرب', prayers),
        _mk('أيّ الصلوات اليومية ركعتان؟', 'الفجر', prayers),
      ];
  List<Q> steps4() => [
        for (var i = 0; i < names.length; i++) _mk('ما رقم خطوة «${names[i]}» في الصلاة؟', '${i + 1}', nums),
        for (var i = 1; i < names.length; i++)
          _mk('ما الخطوة التي تسبق «${names[i]}» في الصلاة؟', names[i - 1], names),
      ];
  switch (s) {
    case 1:
      return [
        ...rak(),
        _mk('كم عدد الصلوات اليومية الواجبة؟', '5', ['3', '4', '5', '6'], n: 3),
        _mk('بماذا تُختم الصلاة؟', 'التسليم', names, n: 3),
        _mk('ما الذي يلي النية مباشرة؟', 'تكبيرة الإحرام', names, n: 3),
      ];
    case 2:
      return [
        for (var i = 0; i < names.length - 1; i++)
          _mk('في ترتيب خطوات الصلاة، ما الذي يأتي مباشرة بعد «${names[i]}»؟', names[i + 1], names),
      ];
    case 3:
      return steps3();
    case 4:
      return steps4();
    default:
      return [
        ...steps3(),
        ...steps4(),
        _mk('ما مجموع ركعات الصلوات الخمس اليومية؟', '17', ['15', '16', '17', '18', '19'], n: 5),
        _mk('كم مجموع ركعات صلاتي الظهر والعصر؟', '8', ['6', '7', '8', '9', '10'], n: 5),
        _mk('بكم ركعة تزيد صلاة العشاء على صلاة المغرب؟', '1', ['0', '1', '2', '3', '4'], n: 5),
      ];
  }
}

List<Q> buildQuiz(String topic, int stage) {
  List<Q> pool;
  switch (topic) {
    case 'usul':
      pool = _listPool(stage, usul, furu, 'أصول الدين', 'فروع الدين', 'أصل');
      break;
    case 'furu':
      pool = _listPool(stage, furu, usul, 'فروع الدين', 'أصول الدين', 'فرع');
      break;
    case 'imams':
      pool = _imamPool(stage);
      break;
    default:
      pool = _salahPool(stage);
  }
  final qs = _take(pool);
  for (final q in qs) {
    q.diff = stage - 1;
  }
  return qs;
}

const _note =
    'المحتوى تعليمي مبسّط. للتفاصيل الفقهية والشرعية راجع رسالة المرجع (السيد السيستاني دام ظله).';

// ---------- Pages ----------
class AcademyPage extends StatelessWidget {
  const AcademyPage({super.key});

  void _go(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

  Widget _card(BuildContext c, Object icon, String title, String sub, String? topic, Widget page) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: green.withOpacity(0.18),
          child: appIcon(icon, green, 24),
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
            _card(context, Icons.foundation, 'أصول الدين الخمسة', 'تعلّم ثم اختبر نفسك', 'usul',
                const LearnPage(topic: 'usul', title: 'أصول الدين الخمسة')),
            _card(context, Icons.account_tree, 'فروع الدين العشرة', 'تعلّم ثم اختبر نفسك', 'furu',
                const LearnPage(topic: 'furu', title: 'فروع الدين العشرة')),
            _card(context, Icons.groups, 'الأئمة الاثني عشر', 'الأسماء والترتيب والآباء', 'imams',
                const ImamsPage()),
            _card(context, Icons.self_improvement, 'كيفية الصلاة', 'الخطوات وعدد الركعات', 'salah', const PrayerPage()),
            _card(context, Icons.checklist, 'مهام العبادة اليومية', 'قائمة تنجزها كل يوم', null, const TasksPage()),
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
          QuizButton(topic: topic, title: title),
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
          QuizButton(topic: 'imams', title: 'الأئمة الاثني عشر'),
          SwitchListTile(
            value: hide,
            activeColor: green,
            title: const Text('وضع التسميع'),
            subtitle: const Text('أخفِ الأسماء واضغط على الاسم لتكشف الجواب'),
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
  const QuizPage({super.key, required this.topic, required this.title, required this.stage});
  final String topic, title;
  final int stage;
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late int stage = widget.stage;
  late List<Q> qs = buildQuiz(widget.topic, stage);
  int i = 0, score = 0;
  int? picked;
  bool finished = false, newAward = false;

  bool get passed => score >= passScore;

  @override
  void initState() {
    super.initState();
    Sounds.reveal();
  }

  void _pick(int k) {
    if (picked != null) return;
    setState(() {
      picked = k;
      if (k == qs[i].answer) {
        score++;
        store.feedback(strong: true);
      } else {
        Sounds.wrong();
        if (store.haptic) HapticFeedback.vibrate();
      }
    });
  }

  void _next() {
    if (i + 1 >= qs.length) {
      newAward = passed && stage > rankOf(widget.topic);
      if (newAward) store.p.setInt('rk|${widget.topic}', stage);
      store.p.setInt('qt|${widget.topic}', DateTime.now().millisecondsSinceEpoch);
      store.refresh();
      setState(() => finished = true);
    } else {
      setState(() {
        i++;
        picked = null;
      });
      Sounds.reveal();
    }
  }

  void _reset() => setState(() {
        qs = buildQuiz(widget.topic, stage);
        i = 0;
        score = 0;
        picked = null;
        finished = false;
        newAward = false;
      });

  Widget _result() {
    final r = rankOf(widget.topic);
    final c = passed ? rankColors[stage] : const Color(0xFFFF9F4A);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.withOpacity(0.18),
                  border: Border.all(color: c, width: 4),
                  boxShadow: [BoxShadow(color: c.withOpacity(0.35), blurRadius: 24)],
                ),
                child: Icon(passed ? rankIcons[stage] : Icons.menu_book, size: 56, color: c),
              ),
              const SizedBox(height: 16),
              Text('نتيجتك: $score من ${qs.length}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (passed)
                Text(newAward ? 'مبارك! نلت جائزة «${ranks[stage]}»' : 'أحسنت! اجتزت المرحلة $stage',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: c, fontWeight: FontWeight.bold))
              else
                const Text('لم تجتز المرحلة بعد، راجع الدرس وأعد المحاولة',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
              const SizedBox(height: 12),
              stageDots(r),
              const SizedBox(height: 24),
              if (passed && stage < 5)
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: navy),
                  onPressed: () {
                    stage++;
                    _reset();
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: Text('المرحلة ${stage + 1} — ${diffNames[stage]}'),
                ),
              TextButton(onPressed: _reset, child: const Text('إعادة هذه المرحلة')),
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('رجوع إلى الدرس')),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (finished) return _result();
    final q = qs[i];
    final dc = diffColors[q.diff];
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
          const SizedBox(height: 10),
          Row(
            children: [
              Text('السؤال ${i + 1} من ${qs.length}', style: const TextStyle(color: Color(0xFF9FB2D8))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: dc.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: dc),
                ),
                child: Text('الصعوبة: ${diffNames[q.diff]}',
                    style: TextStyle(color: dc, fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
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
    Widget? mark;
    if (picked != null) {
      if (k == q.answer) {
        bg = green.withOpacity(0.25);
        border = green;
        mark = const Icon(Icons.check_circle, color: green, size: 26);
      } else if (k == picked) {
        bg = Colors.red.withOpacity(0.2);
        border = Colors.redAccent;
        mark = const Icon(Icons.cancel, color: Colors.redAccent, size: 26);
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
            child: Row(
              children: [
                if (mark != null) ...[mark, const SizedBox(width: 10)],
                Expanded(child: Text(q.options[k], style: const TextStyle(fontSize: 17, height: 1.6))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  @override
  void initState() {
    super.initState();
    store.p.setBool('tv|${todayKey()}', true);
  }

  String _k(int i) => 'tk|${todayKey()}|$i';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final done = [for (var i = 0; i < dailyTasks.length; i++) if (store.p.getBool(_k(i)) ?? false) i].length;
        return Scaffold(
          appBar: AppBar(
            title: const Text('مهام العبادة اليومية'),
            actions: [
              IconButton(
                tooltip: 'إعادة القسم',
                icon: const Icon(Icons.sync),
                onPressed: () async {
                  if (await confirmReset(context, 'هل تريد إعادة مهام العبادة لهذا اليوم إلى الصفر؟')) {
                    for (var i = 0; i < dailyTasks.length; i++) {
                      store.p.remove(_k(i));
                    }
                    Streak.update('tasks');
                    store.refresh();
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              const StreakBadge('tasks'),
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
                      Streak.update('tasks');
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

class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('كيفية الصلاة')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          QuizButton(topic: 'salah', title: 'كيفية الصلاة'),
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
