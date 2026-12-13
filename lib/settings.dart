import 'package:flutter/material.dart';
import 'main.dart';
import 'version.dart';
import 'onboarding.dart';
import 'notify.dart';
import 'stats.dart';
import 'backup.dart';
import 'package:flutter/services.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget _npSwitch(String key, bool def, IconData icon, String title, String sub) => SwitchListTile(
        activeColor: gold,
        secondary: Icon(icon, color: gold),
        title: Text(title),
        subtitle: Text(sub),
        value: store.p.getBool(key) ?? def,
        onChanged: (v) {
          store.p.setBool(key, v);
          store.refresh();
          if (v) Notifier.askPermission();
          Notifier.syncPrayer();
        },
      );

  Future<void> _restore(BuildContext context) async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('استعادة نسختي'),
        content: TextField(
          controller: c,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'ألصق الرمز هنا', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('استعادة')),
        ],
      ),
    );
    final text = c.text;
    c.dispose();
    if (ok != true) return;
    final done = importCode(text);
    if (done) {
      store.refresh();
      Notifier.syncPrayer();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(done ? 'تمت الاستعادة بنجاح' : 'الرمز غير صحيح')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('الإعدادات')),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: gold,
                    secondary: Icon(store.sound ? Icons.volume_up : Icons.volume_off, color: gold),
                    title: const Text('الأصوات'),
                    subtitle: const Text('صوت العدّ والإتمام وأصوات الأقسام'),
                    value: store.sound,
                    onChanged: (_) => store.toggleSound(),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    activeColor: gold,
                    secondary: const Icon(Icons.vibration, color: gold),
                    title: const Text('الاهتزاز'),
                    value: store.haptic,
                    onChanged: (_) => store.toggleHaptic(),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    activeColor: gold,
                    secondary: const Icon(Icons.blur_on, color: gold),
                    title: const Text('تأثيرات السبحة'),
                    subtitle: const Text('نقاط متوهجة تملأ الدائرة مع كل ضغطة'),
                    value: store.p.getBool('fx') ?? true,
                    onChanged: (v) {
                      store.p.setBool('fx', v);
                      store.refresh();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.text_fields, color: gold),
                      const SizedBox(width: 10),
                      Text('حجم الخط: ${(store.fontScale * 100).round()}%',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
                    Slider(
                      activeColor: gold,
                      min: 0.8,
                      max: 1.4,
                      divisions: 6,
                      value: store.fontScale.clamp(0.8, 1.4).toDouble(),
                      onChanged: store.setFontScale,
                    ),
                    Center(
                      child: Text('سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ',
                          style: TextStyle(fontSize: 21 * store.fontScale, height: 2)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  _npSwitch('np|before', true, Icons.mosque, 'تنبيه قبل الصلاة', 'جهّز نفسك للوضوء والنية وأعمال ما قبل الصلاة'),
                  if (store.p.getBool('np|before') ?? true)
                    ListTile(
                      leading: const Icon(Icons.timer_outlined, color: gold),
                      title: const Text('قبل الصلاة بـ'),
                      trailing: DropdownButton<int>(
                        value: store.p.getInt('np|lead') ?? 15,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: 5, child: Text('5 دقائق')),
                          DropdownMenuItem(value: 10, child: Text('10 دقائق')),
                          DropdownMenuItem(value: 15, child: Text('15 دقيقة')),
                          DropdownMenuItem(value: 20, child: Text('20 دقيقة')),
                          DropdownMenuItem(value: 30, child: Text('30 دقيقة')),
                        ],
                        onChanged: (v) {
                          store.p.setInt('np|lead', v ?? 15);
                          store.refresh();
                          Notifier.syncPrayer();
                        },
                      ),
                    ),
                  _npSwitch('np|after', false, Icons.check_circle_outline, 'تنبيه بعد الصلاة', 'أعمال ما بعد الصلاة بعد 20 دقيقة'),
                  _npSwitch('np|azkar', true, Icons.wb_twilight, 'أذكار الصباح والمساء', 'بعد الفجر بنصف ساعة، وقبل المغرب بنصف ساعة'),
                  _npSwitch('np|sleep', true, Icons.bedtime, 'أعمال ما قبل النوم', 'بعد العشاء بساعة'),
                  ListTile(
                    leading: const Icon(Icons.alarm_on, color: gold),
                    title: const Text('المنبهات الدقيقة'),
                    subtitle: const Text('اسمح بها لتصل التنبيهات في وقتها بالضبط'),
                    onTap: Notifier.askExact,
                  ),
                  if (store.p.getDouble('pt|lat') == null)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text('اختر موقعك من قسم «أوقات الصلاة» أولًا لتعمل هذه التنبيهات.',
                          style: TextStyle(color: Color(0xFFFFB74D), fontSize: 12, height: 1.6)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: gold,
                    secondary: const Icon(Icons.notifications_active, color: gold),
                    title: const Text('تذكير المهام'),
                    subtitle: const Text('إشعار في الهاتف بالمهام غير المكتملة بعد خروجك من التطبيق'),
                    value: store.remind,
                    onChanged: (v) {
                      store.setRemind(v);
                      if (v) Notifier.askPermission();
                    },
                  ),
                  if (store.remind)
                    ListTile(
                      leading: const Icon(Icons.timer, color: gold),
                      title: const Text('التذكير كل'),
                      trailing: DropdownButton<int>(
                        value: store.remindHours,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('ساعة')),
                          DropdownMenuItem(value: 2, child: Text('ساعتين')),
                          DropdownMenuItem(value: 4, child: Text('4 ساعات')),
                        ],
                        onChanged: (v) => store.setRemindHours(v ?? 2),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.bar_chart, color: gold),
                    title: const Text('إحصائياتي'),
                    subtitle: const Text('نشاطك وسلاسلك هذا الأسبوع'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StatsPage())),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.emoji_events, color: gold),
                    title: const Text('بطاقات إنجازاتي'),
                    subtitle: const Text('صورة جميلة بسلسلتك لتشاركها مع أصدقائك'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AchievementPage())),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.copy, color: gold),
                    title: const Text('نسخ نسختي الاحتياطية'),
                    subtitle: const Text('يُنسخ رمز نصي تحفظه في ملاحظاتك'),
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: exportCode()));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(content: Text('تم نسخ الرمز، احفظه في ملاحظاتك')));
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.restore, color: gold),
                    title: const Text('استعادة من رمز'),
                    subtitle: const Text('ألصق رمزك لاسترجاع تقدمك وسلاسلك'),
                    onTap: () => _restore(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.help_outline, color: gold),
                title: const Text('شرح التطبيق'),
                subtitle: const Text('أعد عرض الشرح المختصر للأقسام والمستويات'),
                onTap: () {
                  Sounds.reveal();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OnboardingPage(replay: true)));
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ExpansionTile(
                leading: const Icon(Icons.info_outline, color: gold),
                title: const Text('الإصدار'),
                subtitle: Text('$appVersion  (بناء $appBuild)'),
                children: [
                  for (final c in changelog)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الإصدار ${c.$1}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                          for (final line in c.$2)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('• $line', style: const TextStyle(height: 1.6)),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('زاد المؤمن — العبادات والمستحبات\nالأعمال المذكورة مستحبة وليست واجبة، وفي المسائل الفقهية يُرجع إلى رسالة المرجع.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.7)),
            ),
          ],
        ),
      ),
    );
  }
}
