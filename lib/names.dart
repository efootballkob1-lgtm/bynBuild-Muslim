import 'dart:async';
import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'main.dart';
import 'guard.dart';

/// الأسماء الحسنى على الرواية المشهورة، ومعانٍ مختصرة (تُراجع قبل الاعتماد)
const nameList = <(String, String)>[
  ('الله', 'الاسم الجامع لكل صفات الكمال، المستحق للعبادة وحده.'),
  ('الرحمن', 'الواسع الرحمة بجميع خلقه.'),
  ('الرحيم', 'الذي يخص المؤمنين برحمته ويرحمهم.'),
  ('الملك', 'المالك لكل شيء، المتصرف في ملكه.'),
  ('القدوس', 'المنزّه عن كل نقص وعيب.'),
  ('السلام', 'السالم من كل عيب، ومصدر السلامة لخلقه.'),
  ('المؤمن', 'الذي يؤمّن عباده من الظلم والخوف.'),
  ('المهيمن', 'الرقيب الحافظ لكل شيء.'),
  ('العزيز', 'الغالب الذي لا يُغلب.'),
  ('الجبار', 'القاهر الذي يجبر الكسر ويصلح الأحوال.'),
  ('المتكبر', 'المتعالي عن صفات الخلق.'),
  ('الخالق', 'الذي أوجد الخلق من العدم بتقدير.'),
  ('البارئ', 'الذي برأ الخلق وميّز بعضهم عن بعض.'),
  ('المصوّر', 'الذي صوّر المخلوقات على هيئات مختلفة.'),
  ('الغفار', 'كثير المغفرة للذنوب.'),
  ('القهار', 'الغالب لكل شيء بقدرته.'),
  ('الوهاب', 'كثير العطاء بلا مقابل.'),
  ('الرزاق', 'الذي يعطي الأرزاق لجميع الخلق.'),
  ('الفتاح', 'الذي يفتح أبواب الرحمة والرزق والحق.'),
  ('العليم', 'الذي يحيط علمه بكل شيء.'),
  ('القابض', 'الذي يقبض الأرزاق والأرواح بحكمته.'),
  ('الباسط', 'الذي يبسط الرزق ويوسّعه.'),
  ('الخافض', 'الذي يخفض من يشاء بعدله.'),
  ('الرافع', 'الذي يرفع من يشاء بفضله.'),
  ('المعز', 'الذي يهب العزة لمن يشاء.'),
  ('المذل', 'الذي يُذلّ من يشاء بعدله.'),
  ('السميع', 'الذي يسمع كل صوت.'),
  ('البصير', 'الذي يرى كل شيء.'),
  ('الحكم', 'الفاصل بين خلقه بالحق.'),
  ('العدل', 'المنزّه عن الظلم في أحكامه.'),
  ('اللطيف', 'الرفيق بعباده العالم بدقائق الأمور.'),
  ('الخبير', 'العالم ببواطن الأمور.'),
  ('الحليم', 'الذي لا يعاجل بالعقوبة.'),
  ('العظيم', 'ذو العظمة والجلال في كل شيء.'),
  ('الغفور', 'الكثير الستر والمغفرة.'),
  ('الشكور', 'الذي يثيب على القليل بالكثير.'),
  ('العلي', 'المرتفع شأنه فوق كل شيء.'),
  ('الكبير', 'عظيم الشأن في ذاته وصفاته.'),
  ('الحفيظ', 'الذي يحفظ خلقه وأعمالهم.'),
  ('المقيت', 'الذي يعطي كل مخلوق قوته.'),
  ('الحسيب', 'الكافي الذي يحاسب عباده.'),
  ('الجليل', 'ذو الجلال والعظمة.'),
  ('الكريم', 'كثير الخير والعطاء.'),
  ('الرقيب', 'المطّلع الذي لا يغيب عنه شيء.'),
  ('المجيب', 'الذي يجيب دعاء من دعاه.'),
  ('الواسع', 'الذي وسع علمه ورحمته كل شيء.'),
  ('الحكيم', 'الذي يضع الأمور في مواضعها.'),
  ('الودود', 'المحب لعباده الصالحين.'),
  ('المجيد', 'الواسع الكرم، العظيم الشرف.'),
  ('الباعث', 'الذي يبعث الخلق يوم القيامة.'),
  ('الشهيد', 'المطّلع على كل شيء.'),
  ('الحق', 'الثابت الذي لا شك في وجوده.'),
  ('الوكيل', 'الذي يتولى أمور عباده ويكفيهم.'),
  ('القوي', 'كامل القدرة.'),
  ('المتين', 'الشديد القوة الذي لا يضعف.'),
  ('الولي', 'الناصر لعباده المؤمنين.'),
  ('الحميد', 'المستحق للحمد في كل حال.'),
  ('المحصي', 'الذي أحصى كل شيء عددًا.'),
  ('المبدئ', 'الذي بدأ الخلق.'),
  ('المعيد', 'الذي يعيد الخلق بعد فنائهم.'),
  ('المحيي', 'الذي يهب الحياة.'),
  ('المميت', 'الذي يقدّر الموت على الخلق.'),
  ('الحي', 'ذو الحياة الكاملة الدائمة.'),
  ('القيوم', 'القائم بنفسه والمقيم لغيره.'),
  ('الواجد', 'الذي لا يعجزه شيء ولا يفقده.'),
  ('الماجد', 'ذو المجد والكرم الواسع.'),
  ('الواحد', 'الذي لا شريك له.'),
  ('الصمد', 'الذي يُقصد في الحوائج وهو غني عن خلقه.'),
  ('القادر', 'الذي له القدرة على كل شيء.'),
  ('المقتدر', 'التام القدرة.'),
  ('المقدّم', 'الذي يقدّم من يشاء بحكمته.'),
  ('المؤخّر', 'الذي يؤخّر من يشاء بحكمته.'),
  ('الأول', 'الذي ليس قبله شيء.'),
  ('الآخر', 'الباقي بعد فناء كل شيء.'),
  ('الظاهر', 'الظاهر بآياته وقدرته.'),
  ('الباطن', 'المحتجب عن الأبصار، العالم بالخفايا.'),
  ('الوالي', 'المتصرف في شؤون الخلق.'),
  ('المتعالي', 'المنزّه عن صفات النقص.'),
  ('البر', 'كثير الإحسان إلى خلقه.'),
  ('التواب', 'الذي يقبل توبة عباده.'),
  ('المنتقم', 'الذي يعاقب الظالمين بعدله.'),
  ('العفو', 'الذي يمحو الذنوب ويتجاوز عنها.'),
  ('الرؤوف', 'شديد الرحمة والرفق.'),
  ('مالك الملك', 'المتصرف في المُلك كله.'),
  ('ذو الجلال والإكرام', 'صاحب العظمة والفضل.'),
  ('المقسط', 'العادل في حكمه.'),
  ('الجامع', 'الذي يجمع الخلق ليوم الحساب.'),
  ('الغني', 'الذي لا يحتاج إلى أحد.'),
  ('المغني', 'الذي يغني من يشاء من عباده.'),
  ('المانع', 'الذي يمنع ما يشاء بحكمته.'),
  ('الضار', 'الذي يقدّر ما يضرّ بحكمته.'),
  ('النافع', 'الذي يقدّر النفع لمن يشاء.'),
  ('النور', 'منوّر السماوات والأرض وهادي الخلق.'),
  ('الهادي', 'الذي يهدي عباده إلى الحق.'),
  ('البديع', 'الذي أبدع الخلق على غير مثال.'),
  ('الباقي', 'الدائم الذي لا يفنى.'),
  ('الوارث', 'الباقي بعد فناء الخلق.'),
  ('الرشيد', 'الذي يرشد الخلق إلى ما ينفعهم.'),
  ('الصبور', 'الذي لا يعاجل العصاة بالعقوبة.'),
];

Widget _divider() => Row(
      children: [
        Expanded(child: Divider(color: gold.withOpacity(0.5))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: dm.pi / 4,
            child: Container(width: 9, height: 9, color: gold),
          ),
        ),
        Expanded(child: Divider(color: gold.withOpacity(0.5))),
      ],
    );

Widget _corner(double angle) => Transform.rotate(
      angle: angle,
      child: Icon(Icons.filter_vintage, color: gold.withOpacity(0.7), size: 22),
    );

/// بطاقة اسم داخل إطار مزخرف
Widget nameFrame(int i) {
  final n = nameList[i];
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1B3566), Color(0xFF0F1F3F)],
      ),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: gold, width: 3),
      boxShadow: [BoxShadow(color: gold.withOpacity(0.25), blurRadius: 18)],
    ),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withOpacity(0.55), width: 1.2),
        ),
        child: Stack(
          children: [
            Positioned(top: 8, right: 8, child: _corner(0)),
            Positioned(top: 8, left: 8, child: _corner(dm.pi / 2)),
            Positioned(bottom: 8, right: 8, child: _corner(-dm.pi / 2)),
            Positioned(bottom: 8, left: 8, child: _corner(dm.pi)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 1.5),
                      color: gold.withOpacity(0.12),
                    ),
                    child: Text('${i + 1}',
                        style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 18),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      n.$1,
                      style: TextStyle(
                        color: gold,
                        fontSize: 54,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: gold.withOpacity(0.5), blurRadius: 12)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _divider(),
                  const SizedBox(height: 16),
                  Text(n.$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17, height: 1.8, color: Color(0xFFC9D6F2))),
                  const SizedBox(height: 10),
                  ListenableBuilder(
                    listenable: store,
                    builder: (context, _) {
                      final f = store.isFav('names', 'n$i');
                      return IconButton(
                        tooltip: 'تفضيل',
                        onPressed: () => store.toggleFav('names', 'n$i'),
                        icon: Icon(f ? Icons.favorite : Icons.favorite_border, color: gold, size: 28),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// بطاقة اسم داخل المفضلة
class NameFavCard extends StatelessWidget {
  const NameFavCard(this.i, {super.key});
  final int i;
  @override
  Widget build(BuildContext context) => SizedBox(height: 420, child: nameFrame(i));
}

class NamesPage extends StatefulWidget {
  const NamesPage({super.key});
  @override
  State<NamesPage> createState() => _NamesPageState();
}

class _NamesPageState extends State<NamesPage> {
  late final PageController _pc;
  late int _page;
  bool _jumping = false;
  bool _lock = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _page = (store.p.getInt('nm|last') ?? 0).clamp(0, nameList.length - 1).toInt();
    _pc = PageController(viewportFraction: 0.88, initialPage: _page);
    _lock = Guard.remaining('names') > 0;
    _t = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final l = Guard.remaining('names') > 0;
      if (mounted && l != _lock) setState(() => _lock = l);
    });
    if (_lock) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Guard.tap(context, 'names');
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _changed(int i) {
    if (_jumping) return;
    _page = i;
    store.p.setInt('nm|last', i);
    if (!Guard.tap(context, 'names')) setState(() => _lock = true);
  }

  void _index() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: navy2,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text('فهرس الأسماء', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, childAspectRatio: 2.3, mainAxisSpacing: 8, crossAxisSpacing: 8),
                itemCount: nameList.length,
                itemBuilder: (c, i) {
                  final cur = i == _page;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.pop(c);
                      _jumping = true;
                      _page = i;
                      store.p.setInt('nm|last', i);
                      _pc.jumpToPage(i);
                      Future.delayed(const Duration(milliseconds: 500), () => _jumping = false);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: cur ? gold.withOpacity(0.2) : const Color(0xFF1B3566),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cur ? gold : Colors.white12),
                      ),
                      child: Text('${i + 1}  ${nameList[i].$1}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: cur ? gold : null)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('أسماء الله الحسنى'),
        actions: [IconButton(tooltip: 'الفهرس', onPressed: _index, icon: const Icon(Icons.grid_view))],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pc,
              physics: _lock ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
              itemCount: nameList.length,
              onPageChanged: _changed,
              itemBuilder: (context, i) => AnimatedBuilder(
                animation: _pc,
                child: nameFrame(i),
                builder: (context, child) {
                  final cur = (_pc.hasClients && _pc.position.haveDimensions)
                      ? (_pc.page ?? _page.toDouble())
                      : _page.toDouble();
                  final v = cur - i;
                  final a = v.abs().clamp(0.0, 1.0).toDouble();
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(v * 0.6)
                      ..scale(1 - a * 0.1),
                    child: Opacity(opacity: 1 - a * 0.5, child: child),
                  );
                },
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Text('اسحب للتنقل بين الأسماء • الفهرس في الأعلى',
                style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
