import 'package:flutter/material.dart';
import 'main.dart';
import 'version.dart';
import 'onboarding.dart';
import 'notify.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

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
