import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';

final _r = dm.Random();
int _n(int a, int b) => a + _r.nextInt(b - a + 1);

String fmt(num x) {
  var s = x.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

double? parseNum(String s) {
  const ar = '٠١٢٣٤٥٦٧٨٩';
  final o = StringBuffer();
  for (final r in s.trim().runes) {
    final c = String.fromCharCode(r);
    final i = ar.indexOf(c);
    if (i >= 0) {
      o.write(i);
    } else if (c == ',' || c == '،' || c == '٫') {
      o.write('.');
    } else {
      o.write(c);
    }
  }
  return double.tryParse(o.toString());
}

class MQ {
  MQ(this.text, this.answer);
  final String text;
  final double answer;
}

MQ genQ(String op, int lv) {
  if (op == 'add') {
    final r = [(1, 9), (10, 99), (100, 999), (1000, 9999)][lv - 1];
    final a = _n(r.$1, r.$2), b = _n(r.$1, r.$2);
    return MQ('$a + $b', (a + b).toDouble());
  }
  if (op == 'sub') {
    final r = [(5, 20), (20, 99), (100, 999), (1000, 9999)][lv - 1];
    final a = _n(r.$1, r.$2), b = _n(1, a - 1);
    return MQ('$a − $b', (a - b).toDouble());
  }
  if (op == 'mul') {
    final r = [(2, 5, 1, 10), (6, 12, 2, 10), (11, 99, 2, 9), (12, 50, 11, 30)][lv - 1];
    final a = _n(r.$1, r.$2), b = _n(r.$3, r.$4);
    return MQ('$a × $b', (a * b).toDouble());
  }
  if (op == 'divInt') {
    final bm = [(2, 5), (2, 9), (3, 12), (6, 15)][lv - 1];
    final qm = [(1, 9), (2, 12), (5, 30), (10, 60)][lv - 1];
    final b = _n(bm.$1, bm.$2), q = _n(qm.$1, qm.$2);
    final a = b * q + _r.nextInt(b);
    return MQ('$a ÷ $b   (الخارج فقط)', q.toDouble());
  }
  if (op == 'divLong') {
    final bm = [(2, 9), (2, 9), (11, 25), (12, 35)][lv - 1];
    final qm = [(10, 30), (20, 99), (12, 60), (50, 300)][lv - 1];
    final b = _n(bm.$1, bm.$2), q = _n(qm.$1, qm.$2);
    return MQ('${b * q} ÷ $b', q.toDouble());
  }
  if (lv <= 2) {
    final bs = lv == 1 ? [2, 4, 5] : [2, 4, 5, 10, 20, 25];
    final b = bs[_r.nextInt(bs.length)];
    var a = _n(1, lv == 1 ? 30 : 99);
    if (a % b == 0) a++;
    return MQ('$a ÷ $b', a / b);
  }
  final bs = lv == 3 ? [0.5, 0.2, 0.1] : [0.25, 0.4, 0.05, 1.5, 0.8, 1.2];
  final b = bs[_r.nextInt(bs.length)];
  final q = _n(2, lv == 3 ? 30 : 40);
  final a = (q * b * 100).round() / 100;
  return MQ('${fmt(a)} ÷ ${fmt(b)}', q.toDouble());
}

// ---------------- القائمة ----------------
class MathPage extends StatelessWidget {
  const MathPage({super.key});

  Widget _card(BuildContext c, String sym, String title, String sub, Widget page) => Card(
        margin: const EdgeInsets.symmetric(vertical: 5),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF1B3566),
            child: Text(sym, style: const TextStyle(color: gold, fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_left),
          onTap: () {
            Sounds.reveal();
            Navigator.of(c).push(MaterialPageRoute(builder: (_) => page));
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرياضيات')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('ابدأ من الجمع ثم تدرّج إلى القسمة، وبعد كل درس تدريبات بأربعة مستويات',
                textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 15, height: 1.7)),
          ),
          _card(context, '+', 'الجمع', 'الحمل: ضع 1 في اليد', const _Lesson(title: 'الجمع', op: 'add', steps: _addSteps, example: _addEx)),
          _card(context, '−', 'الطرح', 'أمثلة بسيطة بأعداد تكبر', const _Lesson(title: 'الطرح', op: 'sub', steps: _subSteps, example: _subEx)),
          _card(context, '×', 'الضرب', 'جدول الضرب', const _TimesPage()),
          _card(context, '÷', 'القسمة', 'طويلة وعشرية وصحيحة', const _DivPage()),
        ],
      ),
    );
  }
}

// ---------------- محتوى الدروس ----------------
const _addSteps = <(String, String)>[
  ('اجمع الآحاد', 'ابدأ من اليمين: اجمع رقمي الآحاد.'),
  ('إن زاد الناتج على 9', 'اكتب رقم الآحاد تحت العمود، وضع العشرة «في اليد» أي 1 فوق عمود العشرات.'),
  ('انتقل لليسار', 'اجمع العشرات مع ما في يدك، وكرر الأمر نفسه مع المئات والآلاف.'),
];
const _addEx = '  1\n  47\n+ 38\n----\n  85\n\n 11\n 678\n+475\n----\n1153';

const _subSteps = <(String, String)>[
  ('انظر إلى الأعداد', 'اطرح العدد الأصغر من الأكبر، وابدأ من الآحاد.'),
  ('إن كان الرقم العلوي أصغر', 'استلف 1 من الخانة التي على يساره فيصير الرقم العلوي أكبر بعشرة.'),
];
const _subEx = '9 − 4 = 5\n57 − 23 = 34\n100 − 37 = 63\n845 − 379 = 466\n1204 − 687 = 517';

const _longSteps = <(String, String)>[
  ('اقسم', 'اقسم أول رقم (أو رقمين) من العدد على المقسوم عليه، واكتب الناتج فوق.'),
  ('اضرب', 'اضرب الناتج في المقسوم عليه.'),
  ('اطرح', 'اطرح الناتج من الأرقام التي قسمتها.'),
  ('أنزل رقمًا', 'أنزل الرقم التالي بجانب الباقي، ثم أعد الخطوات من البداية.'),
];
const _longEx = '       13\n  12 ) 156\n      -12\n      ---\n       36\n      -36\n      ---\n        0';
const _longNote =
    'ملاحظة: إذا لم يكن الرقم كافيًا للقسمة فضع 0 في الناتج. وإذا انتهت أرقام العدد وبقي باقٍ، أضف 0 بجانب الباقي وضع نقطة (فاصلة عشرية) في الناتج ثم أكمل.\n\nمثال: 7 ÷ 2 = 3 والباقي 1\nلا رقم لننزله ← أضف 0 فيصير الباقي 10، وضع النقطة بعد 3\n10 ÷ 2 = 5 ← الناتج 3.5';

const _decSteps = <(String, String)>[
  ('عدد عشري ÷ عدد صحيح', 'اقسم كالمعتاد، وضع النقطة في الناتج فوق مكان النقطة في المقسوم.'),
  ('القسمة على عدد عشري', 'حرّك النقطة في المقسوم عليه إلى اليمين حتى يصير صحيحًا.'),
  ('حرّك النقطة في المقسوم', 'حرّكها في المقسوم عدد الخانات نفسه، ثم اقسم.'),
];
const _decEx = '7.5 ÷ 3 = 2.5\n\n6.4 ÷ 0.8\n= 64 ÷ 8\n= 8';

const _intSteps = <(String, String)>[
  ('الخارج', 'عدد المرات التي يتسع فيها المقسوم عليه داخل المقسوم كاملة.'),
  ('الباقي', 'ما يتبقى بعد الضرب والطرح، ويكون أصغر من المقسوم عليه.'),
  ('التحقق', 'المقسوم = المقسوم عليه × الخارج + الباقي.'),
];
const _intEx = '17 ÷ 5 = 3 والباقي 2\n\nلأن 5 × 3 = 15\nو 17 − 15 = 2';

class _Lesson extends StatelessWidget {
  const _Lesson({required this.title, required this.op, required this.steps, required this.example, this.note});
  final String title, op, example;
  final String? note;
  final List<(String, String)> steps;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(title)), body: LessonBody(op: op, steps: steps, example: example, note: note));
}

class LessonBody extends StatelessWidget {
  const LessonBody({super.key, required this.op, required this.steps, required this.example, this.note});
  final String op, example;
  final String? note;
  final List<(String, String)> steps;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (var i = 0; i < steps.length; i++)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: gold, foregroundColor: navy, child: Text('${i + 1}')),
              title: Text(steps[i].$1, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
              subtitle: Text(steps[i].$2, style: const TextStyle(height: 1.5)),
            ),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 6),
          child: Text('مثال', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        _box(example),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(note!, style: const TextStyle(height: 1.7)),
              ),
            ),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, minimumSize: const Size.fromHeight(48)),
          onPressed: () {
            Sounds.reveal();
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => PracticePage(op: op)));
          },
          icon: const Icon(Icons.edit),
          label: const Text('ابدأ التدريب'),
        ),
      ],
    );
  }
}

Widget _box(String t) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: navy2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(t, style: const TextStyle(fontFamily: 'monospace', fontSize: 17, height: 1.4)),
      ),
    );

// ---------------- القسمة ----------------
class _DivPage extends StatelessWidget {
  const _DivPage();
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('القسمة'),
          bottom: const TabBar(
            indicatorColor: gold,
            labelColor: gold,
            unselectedLabelColor: Color(0xFF9FB2D8),
            tabs: [Tab(text: 'القسمة الطويلة'), Tab(text: 'العدد العشري'), Tab(text: 'العدد الصحيح')],
          ),
        ),
        body: const TabBarView(children: [
          LessonBody(op: 'divLong', steps: _longSteps, example: _longEx, note: _longNote),
          LessonBody(op: 'divDec', steps: _decSteps, example: _decEx),
          LessonBody(op: 'divInt', steps: _intSteps, example: _intEx),
        ]),
      ),
    );
  }
}

// ---------------- الضرب ----------------
class _TimesPage extends StatefulWidget {
  const _TimesPage();
  @override
  State<_TimesPage> createState() => _TimesPageState();
}

class _TimesPageState extends State<_TimesPage> {
  int n = 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الضرب')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text('اختر الجدول:', style: TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 1; i <= 12; i++)
                ChoiceChip(
                  label: Text('$i'),
                  selected: n == i,
                  onSelected: (_) {
                    Sounds.reveal();
                    setState(() => n = i);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    for (var k = 1; k <= 12; k++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text('$n × $k = ${n * k}',
                            style: const TextStyle(fontSize: 20, fontFamily: 'monospace')),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                  'حيل سريعة:\n• ×10: أضف صفرًا (7 × 10 = 70)\n• ×5: نصف ناتج ×10 (5 × 6 = نصف 60 = 30)\n• ×2: ضعف العدد، و×4: ضعف الضعف\n• ×9: مجموع رقمي الناتج 9 (9 × 4 = 36، 3 + 6 = 9)',
                  style: TextStyle(height: 1.8)),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, minimumSize: const Size.fromHeight(48)),
            onPressed: () {
              Sounds.reveal();
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PracticePage(op: 'mul')));
            },
            icon: const Icon(Icons.edit),
            label: const Text('ابدأ التدريب'),
          ),
        ],
      ),
    );
  }
}

// ---------------- التدريب ----------------
class PracticePage extends StatefulWidget {
  const PracticePage({super.key, required this.op});
  final String op;
  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  int level = 1, right = 0, total = 0;
  late MQ q = genQ(widget.op, level);
  final _c = TextEditingController();
  bool? ok;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _check() {
    if (ok != null) return;
    final v = parseNum(_c.text);
    if (v == null) return;
    final good = (v - q.answer).abs() < 1e-6;
    setState(() {
      ok = good;
      total++;
      if (good) right++;
    });
    if (good) {
      store.feedback(strong: true);
    } else {
      Sounds.wrong();
      if (store.haptic) HapticFeedback.vibrate();
    }
  }

  void _next() {
    Sounds.reveal();
    setState(() {
      q = genQ(widget.op, level);
      ok = null;
      _c.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const names = ['سهل', 'متوسط', 'صعب', 'أصعب'];
    return Scaffold(
      appBar: AppBar(title: const Text('تدريب')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 1; i <= 4; i++)
                ChoiceChip(
                  label: Text(names[i - 1]),
                  selected: level == i,
                  onSelected: (_) => setState(() {
                    level = i;
                    q = genQ(widget.op, level);
                    ok = null;
                    _c.clear();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('الصحيحة: $right من $total', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF9FB2D8))),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text('${q.text} = ؟',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: gold)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _c,
            readOnly: ok != null,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onSubmitted: (_) => _check(),
            decoration: const InputDecoration(hintText: 'اكتب الجواب', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          if (ok == null)
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, minimumSize: const Size.fromHeight(48)),
              onPressed: _check,
              child: const Text('تحقق'),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (ok! ? green : const Color(0xFFFF6B6B)).withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ok! ? green : const Color(0xFFFF6B6B)),
              ),
              child: Text(ok! ? 'أحسنت، إجابة صحيحة' : 'الجواب الصحيح: ${fmt(q.answer)}',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, minimumSize: const Size.fromHeight(48)),
              onPressed: _next,
              child: const Text('السؤال التالي'),
            ),
          ],
        ],
      ),
    );
  }
}
