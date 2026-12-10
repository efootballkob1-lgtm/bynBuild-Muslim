import 'dart:async';
import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'main.dart';
import 'hijri.dart';

class City {
  const City(this.name, this.lat, this.lng);
  final String name;
  final double lat, lng;
}

const cities = <City>[
  City('بغداد', 33.3152, 44.3661), City('النجف', 32.0, 44.34), City('كربلاء', 32.616, 44.02),
  City('الكاظمية', 33.38, 44.34), City('سامراء', 34.20, 43.87), City('الحلة', 32.4637, 44.4196),
  City('الديوانية', 31.99, 44.92), City('الناصرية', 31.04, 46.26), City('البصرة', 30.5085, 47.7804),
  City('العمارة', 31.84, 47.14), City('الكوت', 32.51, 45.82), City('السماوة', 31.31, 45.28),
  City('بعقوبة', 33.75, 44.62), City('الرمادي', 33.42, 43.30), City('كركوك', 35.4681, 44.3922),
  City('الموصل', 36.34, 43.13), City('أربيل', 36.19, 44.01), City('السليمانية', 35.56, 45.43),
  City('دهوك', 36.87, 42.99), City('سفوان', 30.1167, 47.7167), City('الزبير', 30.3908, 47.7089), City('أم قصر', 30.0333, 47.9333),
  City('الفاو', 29.9833, 48.4667), City('الكويت', 29.3759, 47.9774), City('المنامة', 26.2285, 50.586),
  City('القطيف', 26.5576, 50.0089), City('الأحساء', 25.3647, 49.5877), City('الدوحة', 25.2854, 51.531),
  City('دبي', 25.2048, 55.2708), City('أبوظبي', 24.4539, 54.3773), City('مسقط', 23.588, 58.3829),
  City('الرياض', 24.7136, 46.6753), City('مكة المكرمة', 21.3891, 39.8579), City('المدينة المنورة', 24.5247, 39.5692),
  City('جدة', 21.4858, 39.1925), City('صنعاء', 15.3694, 44.191), City('عمّان', 31.9454, 35.9284),
  City('دمشق', 33.5138, 36.2765), City('بيروت', 33.8938, 35.5018), City('القدس', 31.7683, 35.2137),
  City('القاهرة', 30.0444, 31.2357), City('طهران', 35.6892, 51.389), City('قم', 34.6416, 50.8746),
  City('مشهد', 36.2605, 59.6168), City('أصفهان', 32.6546, 51.668), City('إسطنبول', 41.0082, 28.9784),
  City('لندن', 51.5074, -0.1278),
];

const _labels = <(String, String, IconData)>[
  ('fajr', 'الفجر', Icons.wb_twilight),
  ('sunrise', 'الشروق', Icons.wb_sunny),
  ('dhuhr', 'الظهر', Icons.light_mode),
  ('asr', 'العصر', Icons.wb_cloudy),
  ('sunset', 'الغروب', Icons.wb_twilight),
  ('maghrib', 'المغرب', Icons.nights_stay),
  ('isha', 'العشاء', Icons.bedtime),
  ('midnight', 'منتصف الليل', Icons.dark_mode),
];

// ---------- الحساب الفلكي (طريقة الجعفري: الفجر 16° والمغرب 4° والعشاء 14°) ----------
double _sin(double d) => dm.sin(d * dm.pi / 180);
double _cos(double d) => dm.cos(d * dm.pi / 180);
double _tan(double d) => dm.tan(d * dm.pi / 180);
double _asin(double x) => dm.asin(x) * 180 / dm.pi;
double _acos(double x) => dm.acos(x) * 180 / dm.pi;
double _atan2(double y, double x) => dm.atan2(y, x) * 180 / dm.pi;
double _acot(double x) => dm.atan(1 / x) * 180 / dm.pi;
double _fix(double a, double b) {
  a = a - b * (a / b).floorToDouble();
  return a < 0 ? a + b : a;
}

double _julian(int y, int m, int d) {
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  return (365.25 * (y + 4716)).floorToDouble() + (30.6001 * (m + 1)).floorToDouble() + d + b - 1524.5;
}

/// (ميل الشمس، معادلة الزمن)
(double, double) _sun(double jd) {
  final d = jd - 2451545.0;
  final g = _fix(357.529 + 0.98560028 * d, 360);
  final q = _fix(280.459 + 0.98564736 * d, 360);
  final l = _fix(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g), 360);
  final e = 23.439 - 0.00000036 * d;
  final ra = _fix(_atan2(_cos(e) * _sin(l), _cos(l)) / 15, 24);
  return (_asin(_sin(e) * _sin(l)), q / 15 - ra);
}

/// أوقات يوم معيّن بالتوقيت المحلي للجهاز (تتغير تلقائيًا مع الفصول وتوقيت الصيف).
Map<String, DateTime?> prayerTimesFor(DateTime date, double lat, double lng,
    {double fa = 18, double ma = 4, double ia = 14, bool midSunrise = false, Map<String, int> adj = const {}}) {
  final tz = DateTime(date.year, date.month, date.day, 12).timeZoneOffset.inMinutes / 60.0;
  final jd0 = _julian(date.year, date.month, date.day) - lng / 360;

  double? byAngle(double angle, double t, bool before) {
    final p = _sun(jd0 + t / 24);
    final noon = _fix(12 - p.$2, 24);
    final x = (-_sin(angle) - _sin(p.$1) * _sin(lat)) / (_cos(p.$1) * _cos(lat));
    if (x.isNaN || x < -1 || x > 1) return null;
    final h = _acos(x) / 15;
    return before ? noon - h : noon + h;
  }

  double? asr(double t) {
    final p = _sun(jd0 + t / 24);
    final ang = -_acot(1 + _tan((lat - p.$1).abs()));
    return byAngle(ang, t, false);
  }

  final t = <String, double>{
    'fajr': 5, 'sunrise': 6, 'dhuhr': 12, 'asr': 13, 'sunset': 18, 'maghrib': 18, 'isha': 18,
  };
  var r = <String, double?>{};
  for (var pass = 0; pass < 2; pass++) {
    r = {
      'fajr': byAngle(fa, t['fajr']!, true),
      'sunrise': byAngle(0.833, t['sunrise']!, true),
      'dhuhr': _fix(12 - _sun(jd0 + t['dhuhr']! / 24).$2, 24),
      'asr': asr(t['asr']!),
      'sunset': byAngle(0.833, t['sunset']!, false),
      'maghrib': byAngle(ma, t['maghrib']!, false),
      'isha': byAngle(ia, t['isha']!, false),
    };
    if (pass == 0) {
      r.forEach((k, v) {
        if (v != null) t[k] = v;
      });
    }
  }
  final shift = tz - lng / 15;
  final h = <String, double?>{for (final e in r.entries) e.key: e.value == null ? null : e.value! + shift};
  // خطوط العرض المرتفعة: طريقة الزاوية (جزء من الليل بنسبة الزاوية إلى 60)
  final sr = h['sunrise'], ss = h['sunset'];
  if (sr != null && ss != null) {
    final night = _fix(sr - ss, 24);
    h['fajr'] ??= sr - night * (fa / 60);
    h['maghrib'] ??= ss + night * (ma / 60);
    h['isha'] ??= ss + night * (ia / 60);
  }
  // منتصف الليل: من الغروب إلى الفجر (الافتراضي) أو إلى الشروق
  final end = midSunrise ? h['sunrise'] : h['fajr'];
  if (h['sunset'] != null && end != null) {
    h['midnight'] = h['sunset']! + _fix(end - h['sunset']!, 24) / 2;
  } else {
    h['midnight'] = null;
  }
  adj.forEach((k, m) {
    if (h[k] != null) h[k] = h[k]! + m / 60;
  });
  return {
    for (final e in h.entries)
      e.key: e.value == null || e.value!.isNaN
          ? null
          : DateTime(date.year, date.month, date.day, 0, (e.value! * 60).round()),
  };
}

String _t(DateTime? d) {
  if (d == null) return '—';
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'ص' : 'م'}';
}

String _dur(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

/// إعدادات الحساب (الافتراضي: الفجر 18° والمغرب 4° والعشاء 14°)
class PCfg {
  static const methods = <(String, double, double, double)>[
    ('الفجر 18° (الأقرب لحقيبة المؤمن)', 18, 4, 14),
    ('قم: الفجر 16° (احتياط)', 16, 4, 14),
    ('طهران: الفجر 17.7° والمغرب 4.5°', 17.7, 4.5, 14),
  ];
  static const keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  static int get m => (store.p.getInt('pt|m') ?? 0).clamp(0, 2).toInt();
  static bool get midSunrise => store.p.getBool('pt|ms') ?? false;
  static bool get showAsrIsha => store.p.getBool('pt|ai') ?? true;
  static int adj(String k) => store.p.getInt('pt|a|$k') ?? 0;

  static Map<String, DateTime?> times(DateTime d, double la, double lo) => prayerTimesFor(d, la, lo,
      fa: methods[m].$2,
      ma: methods[m].$3,
      ia: methods[m].$4,
      midSunrise: midSunrise,
      adj: {for (final k in keys) k: adj(k)});
}

class PrayerSettingsPage extends StatefulWidget {
  const PrayerSettingsPage({super.key});
  @override
  State<PrayerSettingsPage> createState() => _PrayerSettingsPageState();
}

class _PrayerSettingsPageState extends State<PrayerSettingsPage> {
  void _bump(String k, int d) {
    store.p.setInt('pt|a|$k', (PCfg.adj(k) + d).clamp(-30, 30).toInt());
    setState(() {});
  }

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
        child: Text(t, style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
      );

  Widget _opt(String t, bool sel, VoidCallback f) => ListTile(
        leading: Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, color: sel ? gold : null),
        title: Text(t),
        onTap: () {
          f();
          setState(() {});
        },
      );

  @override
  Widget build(BuildContext context) {
    final la = store.p.getDouble('pt|lat'), lo = store.p.getDouble('pt|lng');
    final n = DateTime.now();
    final tm = (la == null || lo == null) ? null : PCfg.times(DateTime(n.year, n.month, n.day), la, lo);
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات الأوقات')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _head('طريقة الحساب'),
          Card(
            child: Column(children: [
              for (var i = 0; i < PCfg.methods.length; i++)
                _opt(PCfg.methods[i].$1, PCfg.m == i, () => store.p.setInt('pt|m', i)),
            ]),
          ),
          _head('حساب منتصف الليل'),
          Card(
            child: Column(children: [
              _opt('من الغروب إلى الفجر', !PCfg.midSunrise, () => store.p.setBool('pt|ms', false)),
              _opt('من الغروب إلى الشروق', PCfg.midSunrise, () => store.p.setBool('pt|ms', true)),
            ]),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(children: [
              SwitchListTile(
                activeColor: gold,
                title: const Text('إظهار صلاتي العصر والعشاء'),
                value: PCfg.showAsrIsha,
                onChanged: (v) {
                  store.p.setBool('pt|ai', v);
                  setState(() {});
                },
              ),
              const ListTile(
                leading: Icon(Icons.wb_sunny, color: gold),
                title: Text('التوقيت الصيفي'),
                subtitle: Text('تلقائي حسب ساعة هاتفك'),
              ),
            ]),
          ),
          _head('تعديل أوقات الأذان بالدقائق'),
          Card(
            child: Column(children: [
              for (final k in PCfg.keys)
                ListTile(
                  leading: Icon(_labels.firstWhere((l) => l.$1 == k).$3, color: gold),
                  title: Text(_labels.firstWhere((l) => l.$1 == k).$2),
                  subtitle: Text(tm == null ? '—' : _t(tm[k]), style: const TextStyle(color: gold)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(onPressed: () => _bump(k, -1), icon: const Icon(Icons.remove_circle_outline)),
                    SizedBox(width: 26, child: Text('${PCfg.adj(k)}', textAlign: TextAlign.center)),
                    IconButton(onPressed: () => _bump(k, 1), icon: const Icon(Icons.add_circle_outline)),
                  ]),
                ),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('المغرب 4° والعشاء 14° (وفي طريقة طهران المغرب 4.5°). استخدم + و− لمطابقة تقويم مرجعك إن اختلف دقيقة.',
                textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.7)),
          ),
        ],
      ),
    );
  }
}

// ---------- الصفحة ----------
class PrayerTimesPage extends StatefulWidget {

  const PrayerTimesPage({super.key});
  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  late final Timer _tm;
  DateTime now = DateTime.now();
  int off = 0;

  String? get city => store.p.getString('pt|name');
  double? get lat => store.p.getDouble('pt|lat');
  double? get lng => store.p.getDouble('pt|lng');

  @override
  void initState() {
    super.initState();
    _tm = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => now = DateTime.now());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && lat != null && (store.p.getBool('pt|gps') ?? false)) _gps(silent: true);
    });
  }

  @override
  void dispose() {
    _tm.cancel();
    super.dispose();
  }

  void _set(String name, double la, double lo, {bool gps = false}) {
    store.p.setString('pt|name', name);
    store.p.setDouble('pt|lat', la);
    store.p.setDouble('pt|lng', lo);
    store.p.setBool('pt|gps', gps);
    if (mounted) setState(() {});
  }

  void _msg(String t, {bool openSettings = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(t),
      action: openSettings
          ? SnackBarAction(
              label: 'الإعدادات',
              onPressed: () {
                Geolocator.openAppSettings();
              })
          : null,
    ));
  }

  Future<void> _gps({bool silent = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (!silent) _msg('فعّل خدمة الموقع (GPS) في هاتفك ثم أعد المحاولة');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied && !silent) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (!silent) {
          _msg('لم يُسمح للتطبيق بالوصول إلى موقعك، ويمكنك اختيار مدينتك بدلًا من ذلك',
              openSettings: perm == LocationPermission.deniedForever);
        }
        return;
      }
      if (!silent) _msg('جارٍ تحديد موقعك…');
      final pos = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 25));
      _set('موقعي (GPS)', pos.latitude, pos.longitude, gps: true);
      if (!silent && mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    } catch (_) {
      if (!silent) _msg('تعذّر تحديد موقعك، جرّب في مكان مفتوح أو اختر مدينتك');
    }
  }


  void _pick() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: navy2,
      builder: (c) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text('اختر مدينتك', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final ct in cities)
                    ListTile(
                      leading: const Icon(Icons.location_city, color: gold),
                      title: Text(ct.name),
                      selected: ct.name == city,
                      onTap: () {
                        _set(ct.name, ct.lat, ct.lng);
                        Navigator.of(c).pop();
                      },
                    ),
                  ListTile(
                    leading: const Icon(Icons.edit_location_alt, color: gold),
                    title: const Text('إدخال إحداثيات يدويًا'),
                    onTap: () {
                      Navigator.of(c).pop();
                      _manual();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _manual() {
    final la = TextEditingController(), lo = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('إحداثيات موقعك'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: la,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'خط العرض (مثل 32.0)'),
            ),
            TextField(
              controller: lo,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'خط الطول (مثل 44.3)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              final a = parseNum(la.text), b = parseNum(lo.text);
              if (a == null || b == null || a.abs() > 66 || b.abs() > 180) return;
              _set('موقع مخصص', a, b);
              Navigator.of(c).pop();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    ).then((_) {
      la.dispose();
      lo.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final la = lat, lo = lng;
    final day = DateTime(now.year, now.month, now.day + off);
    final hj = toHijri(day);
    Widget body;
    if (la == null || lo == null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.my_location, color: gold, size: 56),
              const SizedBox(height: 12),
              const Text('تُحسب الأوقات بدقة حسب موقعك، فاسمح للتطبيق بمعرفة موقعك',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.7)),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: gold, foregroundColor: navy, minimumSize: const Size.fromHeight(48)),
                onPressed: _gps,
                icon: const Icon(Icons.my_location),
                label: const Text('تحديد موقعي تلقائيًا'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: _pick,
                icon: const Icon(Icons.location_city),
                label: const Text('اختيار مدينة'),
              ),
            ],
          ),
        ),
      );

    } else {
      final times = PCfg.times(day, la, lo);
      final labels = PCfg.showAsrIsha ? _labels : _labels.where((l) => l.$1 != 'asr' && l.$1 != 'isha').toList();
      String? nextKey;
      Duration? left;
      if (off == 0) {
        for (final l in labels) {
          final d = times[l.$1];
          if (d != null && d.isAfter(now)) {
            nextKey = l.$1;
            left = d.difference(now);
            break;
          }
        }
        if (nextKey == null) {
          final tm = PCfg.times(day.add(const Duration(days: 1)), la, lo)['fajr'];
          if (tm != null) {
            nextKey = 'fajr';
            left = tm.difference(now);
          }
        }
      }
      body = ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  InkWell(
                    onTap: _pick,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_on, color: gold, size: 20),
                        const SizedBox(width: 4),
                        Text(city ?? '', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(onPressed: () => setState(() => off--), icon: const Icon(Icons.chevron_right)),
                      InkWell(
                        onTap: () => setState(() => off = 0),
                        child: Column(
                          children: [
                            Text('${weekDays[day.weekday - 1]} ${day.day}/${day.month}/${day.year}',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text('${hj.d} ${hijriMonths[hj.m - 1]} ${hj.y} هـ',
                                style: const TextStyle(color: Color(0xFF9FB2D8), fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(onPressed: () => setState(() => off++), icon: const Icon(Icons.chevron_left)),
                    ],
                  ),
                  if (left != null) ...[
                    const Divider(),
                    Text('المتبقي على ${_labels.firstWhere((l) => l.$1 == nextKey).$2}',
                        style: const TextStyle(color: Color(0xFF9FB2D8))),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(_dur(left),
                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: gold)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          for (final l in labels)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: l.$1 == nextKey ? gold : gold.withOpacity(0.18), width: l.$1 == nextKey ? 2 : 1),
              ),
              child: ListTile(
                leading: Icon(l.$3, color: gold),
                title: Text(l.$2, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                trailing: Text(_t(times[l.$1]), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
                'الأوقات حسابية، وتتغير يوميًا مع الفصول والتوقيت الصيفي حسب ساعة هاتفك. غيّر طريقة الحساب أو عدّل الدقائق من أيقونة الإعدادات في الأعلى. قد تختلف دقيقة عن تقويمك فراجعه للتأكد.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.7)),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('أوقات الصلاة'),
        actions: [
          IconButton(tooltip: 'تحديد موقعي', onPressed: _gps, icon: const Icon(Icons.my_location)),
          IconButton(tooltip: 'اختيار مدينة', onPressed: _pick, icon: const Icon(Icons.edit_location_alt)),
          IconButton(
              tooltip: 'إعدادات الأوقات',
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const PrayerSettingsPage()))
                  .then((_) => setState(() {})),
              icon: const Icon(Icons.tune)),
        ],
      ),
      body: body,
    );
  }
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
