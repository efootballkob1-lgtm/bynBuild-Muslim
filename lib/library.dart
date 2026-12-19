import 'package:flutter/material.dart';
import 'main.dart';
import 'data.dart';
import 'streak.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> with SingleTickerProviderStateMixin {
  late final TabController _tc = TabController(length: 2, vsync: this);
  int _last = 0;

  @override
  void initState() {
    super.initState();
    _tc.addListener(() {
      if (_tc.index != _last) {
        _last = _tc.index;
        Sounds.reveal();
      }
    });
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  Widget _list(String id) {
    final s = findSection(id)!;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (id == 'duas') const StreakBadge('duas'),
          for (final d in s.items) DhikrCard(sectionId: s.id, d: d),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('اضغط على الذكر للعدّ • اضغط مطولًا لتصفيره\nالأعمال المذكورة مستحبة وليست واجبة. في المسائل الفقهية يُرجع إلى رسالة المرجع (السيد السيستاني دام ظله).',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.6)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتبة الأدعية والأحاديث'),
        bottom: TabBar(
          controller: _tc,
          indicatorColor: gold,
          labelColor: gold,
          unselectedLabelColor: const Color(0xFF9FB2D8),
          labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          tabs: const [
            Tab(icon: Icon(Icons.auto_stories), text: 'الأدعية'),
            Tab(icon: Icon(Icons.format_quote), text: 'الأحاديث'),
          ],
        ),
      ),
      body: TabBarView(controller: _tc, children: [_list('duas'), _list('hadith')]),
    );
  }
}
