import 'dart:async';
import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'main.dart';
import 'guard.dart';

/// أسماء الله الحسنى على الرواية الواردة في باب عدد أسماء الله، بتشكيل كامل ومعانٍ مختصرة (تُراجع قبل الاعتماد)
const nameList = <(String, String)>[
  ('اللَّهُ', 'الاسم الجامع لصفات الكمال، المستحق للعبادة وحده.'),
  ('الرَّحْمَنُ', 'واسع الرحمة بجميع خلقه.'),
  ('الرَّحِيمُ', 'كثير الرحمة بعباده المؤمنين.'),
  ('الوَاحِدُ', 'الذي لا شريك له ولا نظير.'),
  ('الأَحَدُ', 'المنفرد بالوحدانية الذي لا يتجزأ.'),
  ('الصَّمَدُ', 'الذي تُقصد إليه الحوائج وهو غني عن خلقه.'),
  ('الأَوَّلُ', 'الذي ليس قبله شيء.'),
  ('الآخِرُ', 'الباقي بعد فناء كل شيء.'),
  ('السَّمِيعُ', 'الذي يسمع كل صوت.'),
  ('البَصِيرُ', 'الذي يرى كل شيء.'),
  ('القَدِيرُ', 'كامل القدرة على كل شيء.'),
  ('القَاهِرُ', 'الغالب الذي يخضع له كل شيء.'),
  ('العَلِيُّ', 'المرتفع شأنه فوق كل شيء.'),
  ('الأَعْلَى', 'الذي لا أعلى منه شأنًا.'),
  ('البَاقِي', 'الدائم الذي لا يفنى.'),
  ('البَدِيعُ', 'الذي أبدع الخلق على غير مثال.'),
  ('البَارِئُ', 'الذي برأ الخلق وأوجده.'),
  ('المُصَوِّرُ', 'الذي صوّر الخلق على هيئات مختلفة.'),
  ('الأَكْرَمُ', 'الأكثر كرمًا وعطاءً.'),
  ('الظَّاهِرُ', 'الظاهر بآياته وقدرته.'),
  ('البَاطِنُ', 'العالم بالخفايا، المحتجب عن الأبصار.'),
  ('الحَيُّ', 'ذو الحياة الكاملة الدائمة.'),
  ('الحَكِيمُ', 'الذي يضع الأمور في مواضعها.'),
  ('العَلِيمُ', 'الذي أحاط علمه بكل شيء.'),
  ('الحَلِيمُ', 'الذي لا يعاجل بالعقوبة.'),
  ('الحَفِيظُ', 'الذي يحفظ خلقه وأعمالهم.'),
  ('الحَقُّ', 'الثابت الذي لا شك في وجوده.'),
  ('الحَسِيبُ', 'الكافي الذي يحاسب عباده.'),
  ('الحَمِيدُ', 'المستحق للحمد في كل حال.'),
  ('الحَفِيُّ', 'البَرّ اللطيف بعباده.'),
  ('الرَّبُّ', 'المالك المدبّر المربّي لخلقه.'),
  ('الذَّارِئُ', 'الذي خلق الخلق ونشرهم في الأرض.'),
  ('الرَّازِقُ', 'الذي يعطي الأرزاق لجميع الخلق.'),
  ('الرَّقِيبُ', 'الحافظ المطّلع الذي لا يغيب عنه شيء.'),
  ('الرَّؤُوفُ', 'شديد الرحمة والرفق.'),
  ('الدَّانِي', 'القريب من خلقه.'),
  ('السَّلَامُ', 'السالم من كل عيب، ومصدر السلامة لخلقه.'),
  ('المُؤْمِنُ', 'الذي يؤمّن عباده من الخوف والظلم.'),
  ('المُهَيْمِنُ', 'الرقيب الحافظ لكل شيء.'),
  ('العَزِيزُ', 'الغالب الذي لا يُغلب.'),
  ('الجَبَّارُ', 'القاهر الذي يجبر الكسر ويصلح الأحوال.'),
  ('المُتَكَبِّرُ', 'المتعالي عن صفات الخلق.'),
  ('السَّيِّدُ', 'المالك لكل شيء، والمرجع في كل أمر.'),
  ('السُّبُّوحُ', 'المنزّه عن كل نقص.'),
  ('الشَّهِيدُ', 'المطّلع على كل شيء.'),
  ('الصَّادِقُ', 'الصادق في وعده وقوله.'),
  ('الصَّانِعُ', 'الذي أتقن صنع كل شيء.'),
  ('الطَّاهِرُ', 'المنزّه عن كل نقص ودنس.'),
  ('العَدْلُ', 'الذي لا يظلم أحدًا.'),
  ('العَفُوُّ', 'الذي يمحو الذنوب ويتجاوز عنها.'),
  ('الغَفُورُ', 'الكثير الستر والمغفرة.'),
  ('الغَنِيُّ', 'الذي لا يحتاج إلى أحد.'),
  ('الغِيَاثُ', 'الذي يغيث المستغيثين ويكشف كربهم.'),
  ('الفَاطِرُ', 'الذي خلق الخلق وأبدعه ابتداءً.'),
  ('الفَرْدُ', 'المنفرد الذي لا نظير له.'),
  ('الفَتَّاحُ', 'الذي يفتح أبواب الرحمة والرزق.'),
  ('الفَالِقُ', 'الذي يشق الحب والنوى ويخرج منهما الحياة.'),
  ('المَلِكُ', 'المالك لكل شيء، المتصرف فيه.'),
  ('القَدِيمُ', 'الذي لا أول لوجوده.'),
  ('القَوِيُّ', 'كامل القدرة.'),
  ('القَرِيبُ', 'القريب من عباده بعلمه وإجابته.'),
  ('القَيُّومُ', 'القائم بنفسه والمقيم لغيره.'),
  ('القَابِضُ', 'الذي يقبض الأرزاق والأرواح بحكمته.'),
  ('البَاسِطُ', 'الذي يبسط الرزق ويوسّعه.'),
  ('قَاضِي الحَاجَاتِ', 'الذي يقضي حوائج عباده.'),
  ('المَجِيدُ', 'الواسع الكرم، العظيم الشرف.'),
  ('المَوْلَى', 'الناصر والمتولي لأمور عباده.'),
  ('المَنَّانُ', 'كثير المنّ والعطاء على عباده.'),
  ('الحَنَّانُ', 'الرحيم الشفيق بعباده.'),
  ('المُحِيطُ', 'الذي أحاط علمه وقدرته بكل شيء.'),
  ('المُبِينُ', 'الظاهر الذي أبان الحق لعباده.'),
  ('المُقِيتُ', 'الذي يعطي كل مخلوق قوته.'),
  ('الكَرِيمُ', 'كثير الخير والعطاء.'),
  ('الكَبِيرُ', 'عظيم الشأن في ذاته وصفاته.'),
  ('الكَافِي', 'الذي يكفي عباده حاجاتهم.'),
  ('كَاشِفُ الضُّرِّ', 'الذي يزيل الضر والكرب عن عباده.'),
  ('مُجِيبُ المُضْطَرِّ', 'الذي يجيب دعاء المضطر إذا دعاه.'),
  ('الوِتْرُ', 'الفرد الذي لا شريك له.'),
  ('النُّورُ', 'منوّر السماوات والأرض، وهادي الخلق.'),
  ('الوَهَّابُ', 'كثير العطاء بلا مقابل.'),
  ('النَّاصِرُ', 'الذي ينصر أولياءه ويعينهم.'),
  ('الوَاسِعُ', 'الذي وسع علمه ورحمته كل شيء.'),
  ('الوَدُودُ', 'المحب لعباده الصالحين.'),
  ('الهَادِي', 'الذي يهدي عباده إلى الحق.'),
  ('الوَفِيُّ', 'الذي يفي بوعده ولا يخلفه.'),
  ('الوَكِيلُ', 'الذي يتولى أمور عباده ويكفيهم.'),
  ('الوَارِثُ', 'الباقي بعد فناء الخلق.'),
  ('البَرُّ', 'كثير الإحسان إلى خلقه.'),
  ('البَاعِثُ', 'الذي يبعث الخلق يوم القيامة.'),
  ('التَّوَّابُ', 'الذي يقبل توبة عباده.'),
  ('الجَلِيلُ', 'ذو الجلال والعظمة.'),
  ('الجَوَادُ', 'كثير العطاء، واسع الجود.'),
  ('الخَبِيرُ', 'العالم ببواطن الأمور.'),
  ('الخَالِقُ', 'الذي أوجد الخلق من العدم.'),
  ('خَيْرُ النَّاصِرِينَ', 'أفضل من ينصر ويعين.'),
  ('الدَّيَّانُ', 'الذي يحاسب الخلق ويجازيهم.'),
  ('الشَّكُورُ', 'الذي يثيب على القليل بالكثير.'),
  ('العَظِيمُ', 'ذو العظمة والجلال في كل شيء.'),
  ('الشَّافِي', 'الذي يشفي القلوب والأبدان.'),
];


/// توصيل الحروف بخط (تطويل) بدل الفراغ، فيظهر تشكيل كل حرف بوضوح
String kashida(String s) {
  const nonJoin = 'ادذرزوأإآؤةء';
  bool letter(int c) => c >= 0x0621 && c <= 0x064A;
  bool mark(int c) => (c >= 0x064B && c <= 0x065F) || c == 0x0670;
  final bases = <int>[];
  final marks = <String>[];
  for (final r in s.runes) {
    if (mark(r) && bases.isNotEmpty) {
      marks[marks.length - 1] += String.fromCharCode(r);
    } else {
      bases.add(r);
      marks.add('');
    }
  }
  final b = StringBuffer();
  for (var i = 0; i < bases.length; i++) {
    final c = String.fromCharCode(bases[i]);
    b.write(c);
    b.write(marks[i]);
    if (i + 1 >= bases.length || !letter(bases[i]) || !letter(bases[i + 1])) continue;
    if (nonJoin.contains(c)) continue;
    if (c == 'ل' && 'اأإآ'.contains(String.fromCharCode(bases[i + 1]))) continue;
    b.write('\u0640');
  }
  return b.toString();
}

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
                      kashida(n.$1),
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

/// تهيئة مرة واحدة: القائمة تغيّرت فتُحذف المفضلة القديمة للأسماء وآخر اسم
void migrateNames() {
  if (store.p.getBool('nm|v2') ?? false) return;
  store.p.setStringList('favs', store.favs.where((k) => !k.startsWith('names|')).toList());
  store.p.remove('nm|last');
  store.p.setBool('nm|v2', true);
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
