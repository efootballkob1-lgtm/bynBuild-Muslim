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
  const _Slide(this.icon, this.title, this.body, [this.rows = const []]);
}

final _slides = <_Slide>[
  const _Slide(Icons.auto_awesome, 'أهلًا بك في «زاد المؤمن»',
      'رفيقك اليومي في العبادات والمستحبات. سنعرّفك بالتطبيق في دقيقة واحدة.'),
  const _Slide(Icons.swipe, 'شريط الأقسام',
      'في أعلى الصفحة الرئيسية شريط مربعات يتحرك من اليمين إلى اليسار. اضغط على أي مربع لتدخل القسم، ولمسه بإصبعك يوقفه لتمرّره بيدك.\n\nسنشرح الأقسام الآن بالترتيب: أوقات الصلاة، أعمال الصلاة، أعمال ما قبل النوم، الأذكار، أعمال يوم الجمعة، المكتبة، السبحة، المفضلة، ثم الأساسيات والدراسة والإعدادات.'),
  const _Slide(Icons.mosque, 'أوقات الصلاة', 'مربع «أوقات الصلاة» في الشريط:', [
    _Row(Icons.my_location, 'موقعك تلقائيًا', 'اضغط «تحديد موقعي» واسمح للتطبيق، أو اختر مدينتك من القائمة'),
    _Row(Icons.tune, 'ضبط الأوقات', 'من أيقونة الإعدادات: طريقة الحساب ومنتصف الليل وتعديل الدقائق لكل صلاة'),
    _Row(Icons.schedule, 'ثمانية أوقات', 'الفجر والشروق والظهر والعصر والغروب والمغرب والعشاء ومنتصف الليل'),
    _Row(Icons.timer, 'العدّ التنازلي', 'يظهر الوقت المتبقي على الصلاة القادمة'),
    _Row(Icons.calendar_month, 'تتغير مع الفصول', 'تُحسب لكل يوم، وتستطيع تصفّح الأيام القادمة'),
  ]),
  const _Slide(Icons.view_carousel, 'أعمال الصلاة', 'مربعان في الشريط:', [
    _Row(Icons.water_drop, 'أعمال ما قبل الصلاة', 'الوضوء والأذان والإقامة'),
    _Row('rug', 'أعمال ما بعد الصلاة', 'التعقيبات وتسبيح الزهراء والسنن'),
  ]),
  const _Slide(Icons.bedtime, 'أعمال ما قبل النوم',
      'مربع «أعمال ما قبل النوم» في الشريط: سور وأذكار تقرؤها قبل أن تنام.'),
  const _Slide(Icons.wb_twilight, 'الأذكار',
      'مربع «أذكار الصباح والمساء» في الشريط: أذكار يومية يسيرة تقرؤها صباحًا ومساءً.'),
  const _Slide(Icons.groups, 'أعمال يوم الجمعة',
      'مربع «أعمال يوم الجمعة» في الشريط: الغسل والصلاة على محمد وآله والزيارة.'),
  const _Slide(Icons.auto_stories, 'المكتبة',
      'مربع «مكتبة الأدعية والأحاديث» في الشريط. داخلها قسمان: الأدعية، والأحاديث، ويظهر في المربع كم أنجزت منها.'),
  const _Slide('beads', 'السبحة',
      'مربع «السبحة» في الشريط: عدّاد تسبيح بصوت هادئ، وفيه تسبيح الزهراء عليها السلام.'),
  const _Slide(Icons.handyman, 'الأدوات', 'في الأقسام أدوات تساعدك:', [
    _Row(Icons.favorite, 'أداة التفضيل', 'اضغط ♡ على الذكر ليُحفظ في قسم «المفضلة» في الشريط'),
    _Row(Icons.sync, 'أداة الإعادة', 'السهمان الدائريان في أعلى القسم يعيدان القسم الذي دخلته إلى الصفر، وتوجد أيضًا في المهام'),
    _Row(Icons.local_fire_department, 'سلسلة الأيام', 'أتمم القسم كل يوم لتشتعل سلسلتك، وتنقطع إذا فاتك يوم. تعمل في أعمال ما قبل الصلاة وبعدها، وقبل النوم، والأذكار، ومهام العبادة، والأدعية'),
  ]),
  const _Slide(Icons.foundation, 'الأساسيات',
      'تحت الشريط قسم «الأساسيات»: حفظ أصول الدين، وفروع الدين، والأئمة الاثني عشر، وكيفية الصلاة. وفي أعلى كل صفحة منها زر «الاختبار» لتختبر نفسك. ابدأ بها ثم تدرّج.'),
  _Slide(Icons.emoji_events, 'مستويات الاختبار',
      'لكل درس 5 مراحل بصعوبة متدرجة. اجتز المرحلة بـ 4 إجابات صحيحة من 5 لتنال المستوى التالي. تبدأ «مبتدئًا».', [
    for (var i = 1; i <= 5; i++)
      _Row(rankIcons[i], '${ranks[i]} — المرحلة $i',
          ['أسئلة سهلة', 'أسئلة متوسطة', 'أسئلة صعبة', 'أسئلة صعبة جدًا', 'أسئلة الخبراء'][i - 1], rankColors[i]),
  ]),
  const _Slide(Icons.checklist, 'مهام العبادة اليومية',
      'قسم مستقل: ادخل مربع «أكاديمية المؤمن» في الشريط، ثم اختر «مهام العبادة اليومية»، وعلّم ما أنجزته اليوم. تُصفَّر تلقائيًا كل يوم.'),
  const _Slide(Icons.school, 'الدراسة والتعلم',
      'تحت «الأساسيات» قسم «الدراسة والتعلم»، وهو يضم قسمين: الرياضيات والمهام اليومية. وستُضاف إليه علوم أخرى في التحديثات القادمة.'),
  const _Slide(Icons.functions, 'الرياضيات', 'في قسم «الدراسة والتعلم»، دروس بسيطة من الأسهل إلى الأصعب:', [
    _Row(Icons.add, 'الجمع والطرح', 'طريقة الحمل في الجمع، وأمثلة بأعداد تكبر في الطرح'),
    _Row(Icons.close, 'الضرب', 'جدول الضرب من 1 إلى 12 وحيل سريعة'),
    _Row(Icons.horizontal_split, 'القسمة', 'طويلة وعشرية وصحيحة بخطوات واضحة'),
    _Row(Icons.edit, 'التدريب', 'بعد كل درس تدريبات بأربعة مستويات مع صوت للصح والخطأ'),
  ]),
  const _Slide(Icons.task_alt, 'المهام اليومية', 'تجدها في قسم «الدراسة والتعلم» لتكتب مهامك أنت:', [
    _Row(Icons.edit_note, 'اكتب مهامك', 'اضغط «مهمة جديدة» واكتب ما تريد، واختر: دراسة أو عمل أو بيت أو أخرى'),
    _Row(Icons.check_circle, 'علّم ما أنجزته', 'تبقى مهامك محفوظة وتُصفَّر العلامات كل يوم'),
    _Row(Icons.notifications_active, 'تذكير في الهاتف', 'إن بقيت مهمة غير مكتملة، أو لم تكتب أي مهمة، يصلك إشعار بعد خروجك من التطبيق'),
  ]),
  const _Slide(Icons.settings, 'الإعدادات',
      'قسم الإعدادات من أيقونة الترس في أعلى الصفحة: تشغيل الأصوات والاهتزاز، وتذكير المهام، ورقم الإصدار، وإعادة هذا الشرح متى شئت.'),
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
                      children: [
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
