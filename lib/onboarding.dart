import 'package:flutter/material.dart';
import 'main.dart';
import 'academy.dart';

class _Row {
  final Object icon;
  final String title, text;
  final Color color;
  const _Row(this.icon, this.title, this.text, [this.color = gold]);
}

class _Slide {
  final Object icon;
  final String title, body;
  final List<_Row> rows;
  final bool cards;
  const _Slide(this.icon, this.title, this.body, [this.rows = const [], this.cards = false]);
}

final _slides = <_Slide>[
  const _Slide(Icons.auto_awesome, 'أهلًا بك في «زاد المؤمن»',
      'رفيقك اليومي في العبادات والمستحبات. سنعرّفك بالتطبيق في دقيقة واحدة.'),
  const _Slide(Icons.swipe, 'شريط الأقسام',
      'في أعلى الصفحة الرئيسية شريط مربعات يتحرك من اليمين إلى اليسار. اضغط على أي مربع لتدخل القسم، ولمسه بإصبعك يوقفه لتمرّره بيدك.\n\nسنشرح الأقسام الآن، كل صفحة بثلاثة أقسام.\n\nتنبيه: الضغط أو التقليب السريع جدًا يُظهر تحذيرًا ويوقف العدّ لحظات.'),
  const _Slide(Icons.mosque, 'الأقسام (1 من 5)', '', [
    _Row(Icons.mosque, 'أوقات الصلاة', 'ثمانية أوقات بموقعك، مع عدّ تنازلي وضبط بالدقائق.', Color(0xFF4FC3F7)),
    _Row('rug', 'أعمال الصلاة', 'مربعان: أعمال ما قبل الصلاة وأعمال ما بعدها.', Color(0xFF4FC3F7)),
    _Row(Icons.bedtime, 'أعمال ما قبل النوم', 'سور وأذكار تقرؤها قبل أن تنام.', Color(0xFF9575CD)),
  ], true),
  const _Slide(Icons.wb_twilight, 'الأقسام (2 من 5)', '', [
    _Row(Icons.wb_twilight, 'الأذكار', 'أذكار الصباح والمساء اليومية.', Color(0xFF9575CD)),
    _Row(Icons.groups, 'أعمال يوم الجمعة', 'الغسل والصلاة على محمد وآله والزيارة.', Color(0xFF9575CD)),
    _Row(Icons.auto_stories, 'المكتبة', 'الأدعية والأحاديث في قسمين.', Color(0xFFFFD54F)),
  ], true),
  const _Slide(Icons.auto_awesome, 'الأقسام (3 من 5)', '', [
    _Row(Icons.auto_awesome, 'أسماء الله الحسنى', 'تسعة وتسعون اسمًا، اسم في كل بطاقة تقلّبها بالسحب، وفهرس للقفز.', Color(0xFFFFD54F)),
    _Row(Icons.favorite, 'المفضلة', 'تجد فيها كل ما حفظته بأداة ♡.', Color(0xFFFFD54F)),
    _Row('beads', 'السبحة', 'دائرة حول الذكر تمتلئ بشهب زرقاء متوهجة مع كل ضغطة.', Color(0xFF4DD0E1)),
  ], true),
  const _Slide(Icons.foundation, 'الأقسام (4 من 5)', '', [
    _Row(Icons.foundation, 'الأساسيات', 'أصول الدين وفروع الدين والأئمة وكيفية الصلاة، وفي أعلى كل صفحة اختبار.', Color(0xFF81C784)),
    _Row(Icons.emoji_events, 'مستويات الاختبار', 'خمس مراحل، تجتاز المرحلة بـ 4 من 5 لتنال المستوى التالي.', Color(0xFF81C784)),
    _Row(Icons.checklist, 'مهام العبادة اليومية', 'من الأكاديمية: علّم ما أنجزته اليوم، وتُصفَّر كل يوم.', Color(0xFFFFB74D)),
  ], true),
  const _Slide(Icons.task_alt, 'الأقسام (5 من 5)', '', [
    _Row(Icons.task_alt, 'المهام اليومية', 'مربع في الشريط لمهامك: دراسة وعمل وبيت، مع تذكير في الهاتف.', Color(0xFFFFB74D)),
    _Row(Icons.handyman, 'الأدوات', '♡ للتفضيل، والسهمان الدائريان لإعادة القسم، واللهب لسلسلة الأيام، وإطار الشهب حول الأذكار المتكررة يتحول أخضر عند الاكتمال.', Color(0xFFFFB74D)),
    _Row(Icons.settings, 'الإعدادات', 'الأصوات والاهتزاز وحجم الخط وتنبيهات الصلاة وإحصائياتي وبطاقة إنجازاتي والنسخة الاحتياطية، وإعادة هذا الشرح.', Color(0xFFFFB74D)),
  ], true),
];

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, this.replay = false});
  final bool replay;
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int i = 0;

  void _go(int d) {
    Sounds.reveal();
    setState(() => i += d);
  }

  void _finish() {
    store.p.setBool('onboarded', true);
    if (widget.replay) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeGate()));
    }
  }

  Widget _rowW(_Row r) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: r.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: r.color.withOpacity(0.6)),
              ),
              child: Center(child: appIcon(r.icon, r.color, 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: TextStyle(color: r.color, fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(r.text, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFFC9D6F2))),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _cardW(_Row r) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [r.color.withOpacity(0.22), r.color.withOpacity(0.06)]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: r.color.withOpacity(0.75), width: 1.4),
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: r.color.withOpacity(0.2),
                border: Border.all(color: r.color, width: 2),
              ),
              child: Center(child: appIcon(r.icon, r.color, 32)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: TextStyle(color: r.color, fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 3),
                  Text(r.text, style: const TextStyle(fontSize: 13.5, height: 1.55, color: Color(0xFFDCE6FA))),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = _slides[i];
    final last = i == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: _finish, child: const Text('تخطي')),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(anim),
                      child: child,
                    ),
                  ),
                  child: SingleChildScrollView(
                    key: ValueKey(i),
                    child: Column(
                      children: s.cards
                          ? [
                              const SizedBox(height: 8),
                              Text(s.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              for (final r in s.rows) _cardW(r),
                            ]
                          : [
                        const SizedBox(height: 12),
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: gold.withOpacity(0.12),
                            border: Border.all(color: gold, width: 3),
                          ),
                          child: Center(child: appIcon(s.icon, gold, 46)),
                        ),
                        const SizedBox(height: 20),
                        Text(s.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: gold, fontSize: 25, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Text(s.body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.9)),
                        const SizedBox(height: 14),
                        for (final r in s.rows) _rowW(r),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var k = 0; k < _slides.length; k++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: k == i ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: k == i ? gold : Colors.white24,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (i > 0)
                    OutlinedButton(onPressed: () => _go(-1), child: const Text('السابق')),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12)),
                    onPressed: last ? _finish : () => _go(1),
                    child: Text(last ? 'ابدأ الآن' : 'التالي', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
