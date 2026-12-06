import 'dart:async';
import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'main.dart';
import 'hijri.dart';
import 'math.dart' show parseNum;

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
  City('دهوك', 36.87, 42.99), City('الكويت', 29.3759, 47.9774), City('المنامة', 26.2285, 50.586),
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
Map<String, DateTime?> prayerTimesFor(DateTime date, double lat, double lng) {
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
      'fajr': byAngle(16, t['fajr']!, true),
      'sunrise': byAngle(0.833, t['sunrise']!, true),
      'dhuhr': _fix(12 - _sun(jd0 + t['dhuhr']! / 24).$2, 24),
      'asr': asr(t['asr']!),
      'sunset': byAngle(0.833, t['sunset']!, false),
      'maghrib': byAngle(4, t['maghrib']!, false),
      'isha': byAngle(14, t['isha']!, false),
    };
    if (pass == 0) {
      r.forEach((k, v) {
        if (v != null) t[k] = v;
      });
    }
  }
  final adj = tz - lng / 15;
  final h = <String, double?>{for (final e in r.entries) e.key: e.value == null ? null : e.value! + adj};
  // منتصف الليل الشرعي: منتصف ما بين الغروب والفجر
  if (h['sunset'] != null && h['fajr'] != null) {
    h['midnight'] = h['sunset']! + _fix(h['fajr']! - h['sunset']!, 24) / 2;
  } else {
    h['midnight'] = null;
  }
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
      if (mounted && lat == null) _pick();
    });
  }

  @override
  void dispose() {
    _tm.cancel();
    super.dispose();
  }

  void _set(String name, double la, double lo) {
    store.p.setString('pt|name', name);
    store.p.setDouble('pt|lat', la);
    store.p.setDouble('pt|lng', lo);
    setState(() {});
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
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy),
          onPressed: _pick,
          child: const Text('اختر مدينتك'),
        ),
      );
    } else {
      final times = prayerTimesFor(day, la, lo);
      String? nextKey;
      Duration? left;
      if (off == 0) {
        for (final l in _labels) {
          final d = times[l.$1];
          if (d != null && d.isAfter(now)) {
            nextKey = l.$1;
            left = d.difference(now);
            break;
          }
        }
        if (nextKey == null) {
          final tm = prayerTimesFor(day.add(const Duration(days: 1)), la, lo)['fajr'];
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
          for (final l in _labels)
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
                'الأوقات حسابية تقريبية وتتغير يوميًا مع الفصول (طريقة الجعفري: الفجر 16° والمغرب 4° والعشاء 14°). منتصف الليل هو منتصف ما بين الغروب والفجر. قد تختلف دقائق عن تقويم بلدك فراجعه للتأكد.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9FB2D8), fontSize: 12, height: 1.7)),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('أوقات الصلاة'),
        actions: [IconButton(tooltip: 'تغيير المدينة', onPressed: _pick, icon: const Icon(Icons.edit_location_alt))],
      ),
      body: body,
    );
  }
}
