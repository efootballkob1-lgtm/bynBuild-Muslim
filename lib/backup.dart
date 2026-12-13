import 'dart:convert';
import 'main.dart';

const _starts = ['st|', 'h|', 'hs|', 'my|', 'pt|', 'np|', 'me|', 'nm|'];
const _exact = ['favs', 'fs', 'sound', 'haptic', 'remind', 'remindHours', 'nick', 'fx'];

bool _ok(String k) => _exact.contains(k) || _starts.any(k.startsWith);

/// رمز نصي يحمل تقدمك وسلاسلك ومفضلتك وإعداداتك، لتحفظه في ملاحظاتك
String exportCode() {
  final m = <String, List<Object>>{};
  for (final k in store.p.getKeys()) {
    if (!_ok(k)) continue;
    final v = store.p.get(k);
    if (v is bool) {
      m[k] = ['b', v];
    } else if (v is int) {
      m[k] = ['i', v];
    } else if (v is double) {
      m[k] = ['d', v];
    } else if (v is String) {
      m[k] = ['s', v];
    } else if (v is List) {
      m[k] = ['l', v.map((e) => e.toString()).toList()];
    }
  }
  return 'ZAD1:${base64Url.encode(utf8.encode(json.encode(m)))}';
}

bool importCode(String code) {
  try {
    final t = code.trim();
    if (!t.startsWith('ZAD1:')) return false;
    final m = json.decode(utf8.decode(base64Url.decode(t.substring(5)))) as Map<String, dynamic>;
    for (final e in m.entries) {
      if (!_ok(e.key)) continue;
      final type = e.value[0] as String;
      final v = e.value[1];
      switch (type) {
        case 'b':
          store.p.setBool(e.key, v as bool);
        case 'i':
          store.p.setInt(e.key, v as int);
        case 'd':
          store.p.setDouble(e.key, (v as num).toDouble());
        case 's':
          store.p.setString(e.key, v as String);
        case 'l':
          store.p.setStringList(e.key, (v as List).map((x) => x.toString()).toList());
      }
    }
    return true;
  } catch (_) {
    return false;
  }
}
