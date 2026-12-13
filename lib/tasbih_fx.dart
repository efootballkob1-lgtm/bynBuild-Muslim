import 'dart:math' as dm;
import 'package:flutter/material.dart';

/// نقطة متوهجة تتحرك بمسار منحنٍ عشوائي نحو الدائرة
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

/// حلقة التقدّم حول الذكر مع النقاط وأثرها القصير
class RingPainter extends CustomPainter {
  RingPainter(this.progress, this.dots, this.now, this.flash);
  final double progress;
  final List<FxDot> dots;
  final int now;
  final double flash;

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
            ..color = const Color(0xFF4FC3F7).withOpacity(0.35 + 0.4 * flash)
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
            ..color = Color.lerp(const Color(0xFF29B6F6), Colors.white, flash)!);
    }
    for (final d in dots) {
      final u = ((now - d.start) / d.dur).clamp(0.0, 1.0).toDouble();
      final e = Curves.easeInOutCubic.transform(u);
      final fade = u > 0.92 ? (1 - u) / 0.08 : 1.0;
      for (var i = 7; i >= 1; i--) {
        final te = (e - i * 0.022).clamp(0.0, 1.0).toDouble();
        if (te <= 0) continue;
        canvas.drawCircle(d.at(te), 3.2 - i * 0.25,
            Paint()..color = const Color(0xFF81D4FA).withOpacity(((8 - i) / 8 * 0.45 * fade).clamp(0.0, 1.0)));
      }
      final p = d.at(e);
      canvas.drawCircle(
          p,
          9,
          Paint()
            ..color = const Color(0xFF4FC3F7).withOpacity(0.55 * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawCircle(p, 4, Paint()..color = const Color(0xFFE1F5FE).withOpacity(fade));
    }
  }

  @override
  bool shouldRepaint(RingPainter o) => true;
}
