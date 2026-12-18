import 'dart:math' as dm;
import 'package:flutter/material.dart';

/// لون الإتمام: الإطار والحلقة يتحولان إليه تدريجيًا عند الاكتمال
const kDoneGreen = Color(0xFF3DDC84);

/// نقطة متوهجة تتحرك بمسار منحنٍ عشوائي، وخلفها أثر خطي كالشهاب
class FxDot {
  FxDot(this.p0, this.p1, this.p2, this.p3, this.start, this.dur, this.phase);
  final Offset p0, p1, p2, p3;
  final int start, dur;
  final double phase;

  Offset at(double e) {
    final u = 1 - e;
    final b = p0 * (u * u * u) + p1 * (3 * u * u * e) + p2 * (3 * u * e * e) + p3 * (e * e * e);
    final w = 5 * (1 - e);
    return b + Offset(dm.sin(e * 14 + phase), dm.cos(e * 11 + phase)) * w;
  }
}

/// يرسم الشهاب: خط متصل يدقّ ويشفّ نحو الذيل، ورأس متوهج
void drawMeteor(Canvas canvas, FxDot d, int now) {
  final u = ((now - d.start) / d.dur).clamp(0.0, 1.0).toDouble();
  final e = Curves.easeInOutCubic.transform(u);
  final fade = u > 0.92 ? (1 - u) / 0.08 : 1.0;
  const n = 16;
  var prev = d.at((e - n * 0.011).clamp(0.0, 1.0).toDouble());
  for (var i = n - 1; i >= 0; i--) {
    final p = d.at((e - i * 0.011).clamp(0.0, 1.0).toDouble());
    final k = (n - i) / n;
    canvas.drawLine(
        prev,
        p,
        Paint()
          ..strokeWidth = 0.6 + 3.2 * k
          ..strokeCap = StrokeCap.round
          ..color = Color.lerp(const Color(0xFF81D4FA), const Color(0xFFE1F5FE), k)!
              .withOpacity(((0.05 + 0.85 * k * k) * fade).clamp(0.0, 1.0)));
    prev = p;
  }
  final head = d.at(e);
  canvas.drawCircle(
      head,
      9,
      Paint()
        ..color = const Color(0xFF4FC3F7).withOpacity(0.55 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
  canvas.drawCircle(head, 4, Paint()..color = const Color(0xFFE1F5FE).withOpacity(fade));
}

/// حلقة التقدّم حول الذكر في السبحة
class RingPainter extends CustomPainter {
  RingPainter(this.progress, this.dots, this.now, this.flash, [this.green = 0]);
  final double progress;
  final List<FxDot> dots;
  final int now;
  final double flash;
  final double green;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    const r = 132.0;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = Colors.white12);
    if (progress > 0) {
      final sweep = 2 * dm.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
          rect,
          -dm.pi / 2,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9 + 6 * flash
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(const Color(0xFF4FC3F7), kDoneGreen, green)!.withOpacity(0.35 + 0.4 * flash)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawArc(
          rect,
          -dm.pi / 2,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(Color.lerp(const Color(0xFF29B6F6), kDoneGreen, green)!, Colors.white, flash)!);
    }
    for (final d in dots) {
      drawMeteor(canvas, d, now);
    }
  }

  @override
  bool shouldRepaint(RingPainter o) => true;
}

/// مسار الإطار حول بطاقة الذكر، يبدأ من منتصف الأعلى مع عقارب الساعة
Path framePath(Size s) {
  const i = 3.0, r = 10.0;
  final l = i, t = i, rt = s.width - i, b = s.height - i, cx = s.width / 2;
  return Path()
    ..moveTo(cx, t)
    ..lineTo(rt - r, t)
    ..arcToPoint(Offset(rt, t + r), radius: const Radius.circular(r))
    ..lineTo(rt, b - r)
    ..arcToPoint(Offset(rt - r, b), radius: const Radius.circular(r))
    ..lineTo(l + r, b)
    ..arcToPoint(Offset(l, b - r), radius: const Radius.circular(r))
    ..lineTo(l, t + r)
    ..arcToPoint(Offset(l + r, t), radius: const Radius.circular(r))
    ..close();
}

Offset framePoint(Size s, double frac) {
  final ms = framePath(s).computeMetrics().toList();
  if (ms.isEmpty) return Offset(s.width / 2, 3);
  final m = ms.first;
  final t = m.getTangentForOffset(m.length * frac.clamp(0.0, 1.0));
  return t?.position ?? Offset(s.width / 2, 3);
}

/// إطار رفيع حول البطاقة يمتلئ بالتدريج بوصول الشهب
class FramePainter extends CustomPainter {
  FramePainter(this.progress, this.dots, this.now, this.flash, [this.green = 0]);
  final double progress;
  final List<FxDot> dots;
  final int now;
  final double flash;
  final double green;

  @override
  void paint(Canvas canvas, Size size) {
    final path = framePath(size);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white12);
    final ms = path.computeMetrics().toList();
    if (progress > 0 && ms.isNotEmpty) {
      final m = ms.first;
      final sub = m.extractPath(0, m.length * progress.clamp(0.0, 1.0));
      canvas.drawPath(
          sub,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6 + 4 * flash
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(const Color(0xFF4FC3F7), kDoneGreen, green)!.withOpacity(0.28 + 0.4 * flash)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      canvas.drawPath(
          sub,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(Color.lerp(const Color(0xFF29B6F6), kDoneGreen, green)!, Colors.white, flash)!);
    }
    for (final d in dots) {
      drawMeteor(canvas, d, now);
    }
  }

  @override
  bool shouldRepaint(FramePainter o) => true;
}
