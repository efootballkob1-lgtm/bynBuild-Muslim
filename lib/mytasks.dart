import 'package:flutter/material.dart';
import 'main.dart';
import 'streak.dart';

const _sep = '\u0001';
const taskCats = <(String, IconData)>[
  ('دراسة', Icons.school),
  ('عمل', Icons.work),
  ('بيت', Icons.home),
  ('أخرى', Icons.more_horiz),
];

class MyTask {
  MyTask(this.id, this.cat, this.title);
  final String id, title;
  final int cat;
  bool get done => store.p.getBool('mt|${todayKey()}|$id') ?? false;
}

class MyTasks {
  static List<MyTask> all() {
    final out = <MyTask>[];
    for (final s in store.p.getStringList('my|list') ?? <String>[]) {
      final x = s.split(_sep);
      if (x.length >= 3) out.add(MyTask(x[0], int.tryParse(x[1]) ?? 3, x.sublist(2).join(_sep)));
    }
    return out;
  }

  static void _save(List<MyTask> l) {
    store.p.setStringList('my|list', [for (final t in l) '${t.id}$_sep${t.cat}$_sep${t.title}']);
    store.refresh();
  }

  static void add(String title, int cat) {
    final l = all()..add(MyTask(DateTime.now().microsecondsSinceEpoch.toString(), cat, title));
    _save(l);
  }

  static void remove(String id) {
    final l = all()..removeWhere((t) => t.id == id);
    store.p.remove('mt|${todayKey()}|$id');
    _save(l);
  }

  static void toggle(MyTask t, bool v) {
    store.p.setBool('mt|${todayKey()}|${t.id}', v);
    if (v) store.feedback(strong: true);
    store.refresh();
  }

  static List<String> pendingTitles() => [for (final t in all()) if (!t.done) t.title];
}

class MyTasksPage extends StatelessWidget {
  const MyTasksPage({super.key});

  void _add(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: navy2,
      builder: (_) => const _AddSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = MyTasks.all();
        final done = l.where((t) => t.done).length;
        return Scaffold(
          appBar: AppBar(
            title: const Text('المهام اليومية'),
            actions: [
              IconButton(
                tooltip: 'إعادة القسم',
                icon: const Icon(Icons.sync),
                onPressed: () async {
                  if (await confirmReset(context, 'هل تريد إعادة علامات الإنجاز لهذا اليوم إلى الصفر؟ لن تُحذف مهامك.')) {
                    for (final t in MyTasks.all()) {
                      store.p.remove('mt|${todayKey()}|${t.id}');
                    }
                    store.refresh();
                  }
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: gold,
            foregroundColor: navy,
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
            label: const Text('مهمة جديدة'),
          ),
          body: l.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('لم تكتب أي مهمة بعد.\nاضغط «مهمة جديدة» وأضف مهامك للدراسة أو العمل أو البيت.',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.8)),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                          value: done / l.length, minHeight: 10, backgroundColor: Colors.white12, color: green),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text('أنجزت $done من ${l.length}', textAlign: TextAlign.center),
                    ),
                    for (final t in l)
                      Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: CheckboxListTile(
                          activeColor: green,
                          checkColor: navy,
                          value: t.done,
                          onChanged: (v) => MyTasks.toggle(t, v ?? false),
                          title: Text(t.title,
                              style: TextStyle(
                                  fontSize: 16, decoration: t.done ? TextDecoration.lineThrough : null)),
                          subtitle: Row(children: [
                            Icon(taskCats[t.cat.clamp(0, 3).toInt()].$2, size: 14, color: gold),
                            const SizedBox(width: 4),
                            Text(taskCats[t.cat.clamp(0, 3).toInt()].$1, style: const TextStyle(color: gold, fontSize: 12)),
                          ]),
                          secondary: IconButton(
                            tooltip: 'حذف',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => MyTasks.remove(t.id),
                          ),
                        ),
                      ),
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('تبقى المهام محفوظة وتُصفَّر علامات الإنجاز تلقائيًا كل يوم',
                          textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12)),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _AddSheet extends StatefulWidget {
  const _AddSheet();
  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  final _c = TextEditingController();
  int _cat = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    MyTasks.add(t, _cat);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مهمة جديدة', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _c,
            autofocus: true,
            maxLength: 300,
            minLines: 1,
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(hintText: 'اكتب المهمة', border: OutlineInputBorder()),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < taskCats.length; i++)
                ChoiceChip(
                  avatar: Icon(taskCats[i].$2, size: 16),
                  label: Text(taskCats[i].$1),
                  selected: _cat == i,
                  onSelected: (_) => setState(() => _cat = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy),
              onPressed: _submit,
              child: const Text('إضافة'),
            ),
          ),
        ],
      ),
    );
  }
}
