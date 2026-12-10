import 'dart:math';

import 'package:flutter/material.dart';

import '../models/stage_model.dart';

class ParchmentMapPainter extends CustomPainter {
  final List<StageModel> stages;

  final int world;

  ParchmentMapPainter({required this.stages, this.world = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Dasar kertas perkamen hangat + pinggiran cokelat tua
    final parchmentPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(0.0, -0.1),
        radius: 1.05,
        colors: world == 5
            ? const [Color(0xFFFFE082), Color(0xFFC9923A), Color(0xFF5D3A12)]
            : world == 4
            ? const [Color(0xFF4FC3C9), Color(0xFF1E88A8), Color(0xFF0D3B66)]
            : world == 3
            ? const [Color(0xFFFFFFFF), Color(0xFFCFE8F5), Color(0xFF8DB9D6)]
            : world == 2
            ? const [Color(0xFFFFE9C2), Color(0xFFEFC27A), Color(0xFFD08F45)]
            : const [Color(0xFFFAF0D7), Color(0xFFE7CE9B), Color(0xFFC7A46B)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), parchmentPaint);

    // Garis bingkai ganda ala peta kuno
    final borderPaint = Paint()
      ..color = const Color(0xFF5D4037).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRect(Rect.fromLTWH(8, 8, w - 16, h - 16), borderPaint);

    if (world == 3) {
      _paintIce(canvas, w, h);
    } else if (world == 4) {
      _paintSea(canvas, w, h);
    } else if (world == 5) {
      _paintTemple(canvas, w, h);
    }
    if (world <= 2) {
      // 2. Sungai berkelok & danau
      final riverPaint = Paint()
        ..color = const Color(0xFF6FA39A).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(10, w * 0.032)
        ..strokeCap = StrokeCap.round;

      final riverPath = Path()
        ..moveTo(w * 0.48, h * 0.04)
        ..cubicTo(w * 0.34, h * 0.25, w * 0.62, h * 0.42, w * 0.42, h * 0.65)
        ..cubicTo(w * 0.28, h * 0.80, w * 0.55, h * 0.90, w * 0.50, h * 0.98);
      canvas.drawPath(riverPath, riverPaint);

      final lakePaint = Paint()
        ..color = const Color(0xFF6FA39A).withValues(alpha: 0.50)
        ..style = PaintingStyle.fill;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.76, h * 0.34),
          width: w * 0.16,
          height: h * 0.09,
        ),
        lakePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.22, h * 0.78),
          width: w * 0.18,
          height: h * 0.10,
        ),
        lakePaint,
      );

      // 3. Pohon-pohon kecil khas peta hutan
      final treePaint = Paint()
        ..color = const Color(0xFF2E5A36).withValues(alpha: 0.65)
        ..style = PaintingStyle.fill;
      final treeTrunkPaint = Paint()
        ..color = const Color(0xFF5D4037).withValues(alpha: 0.65)
        ..strokeWidth = 1.5;

      final treeCoords = [
        Offset(w * 0.10, h * 0.24),
        Offset(w * 0.17, h * 0.20),
        Offset(w * 0.36, h * 0.18),
        Offset(w * 0.66, h * 0.16),
        Offset(w * 0.85, h * 0.22),
        Offset(w * 0.15, h * 0.60),
        Offset(w * 0.34, h * 0.62),
        Offset(w * 0.46, h * 0.82),
        Offset(w * 0.70, h * 0.52),
        Offset(w * 0.88, h * 0.55),
      ];

      for (final pos in treeCoords) {
        final tSize = max(10.0, w * 0.032);
        canvas.drawLine(
          Offset(pos.dx, pos.dy + tSize * 0.55),
          Offset(pos.dx, pos.dy + tSize * 0.85),
          treeTrunkPaint,
        );
        final tri = Path()
          ..moveTo(pos.dx, pos.dy - tSize * 0.45)
          ..lineTo(pos.dx - tSize * 0.45, pos.dy + tSize * 0.55)
          ..lineTo(pos.dx + tSize * 0.45, pos.dy + tSize * 0.55)
          ..close();
        canvas.drawPath(tri, treePaint);
      }
    }

    // 4. Jalur merah putus-putus melengkung antar-pos
    if (stages.length >= 2) {
      final pathPaint = Paint()
        ..color = world == 5
            ? const Color(0xFF6A1B9A)
            : world == 4
            ? const Color(0xFFFFD54F)
            : world == 3
            ? const Color(0xFF1565C0)
            : const Color(0xFFC62828)
        ..strokeWidth = 3.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final byId = {for (final st in stages) st.id: st};
      final edges = <List<StageModel>>[];
      for (final st in stages) {
        for (final pid in st.unlockedBy) {
          final pr = byId[pid];
          if (pr != null) edges.add([pr, st]);
        }
      }
      for (final e in edges) {
        final p1 = Offset(e[0].mapX * w, e[0].mapY * h);
        final p2 = Offset(e[1].mapX * w, e[1].mapY * h);
        final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2 - h * 0.03);
        _drawDashedCurve(canvas, p1, mid, p2, pathPaint);
      }
    }

    // 5. Tanda "X" klasik di titik terakhir
    for (final last in stages.where((s) => s.isBoss)) {
      final cx = last.mapX * w;
      final cy = last.mapY * h;
      final xPaint = Paint()
        ..color = const Color(0xFFB71C1C).withValues(alpha: 0.28)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(cx - 22, cy - 22),
        Offset(cx + 22, cy + 22),
        xPaint,
      );
      canvas.drawLine(
        Offset(cx + 22, cy - 22),
        Offset(cx - 22, cy + 22),
        xPaint,
      );
    }
  }

  void _paintIce(Canvas canvas, double w, double h) {
    // Danau beku
    final lake = Paint()
      ..color = const Color(0xFFB3E5FC).withValues(alpha: 0.65);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.34, h * 0.52),
        width: w * 0.22,
        height: h * 0.12,
      ),
      lake,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.70, h * 0.78),
        width: w * 0.20,
        height: h * 0.10,
      ),
      lake,
    );

    // Gunung es di latar
    final peak = Paint()
      ..color = const Color(0xFF90CAF9).withValues(alpha: 0.55);
    final snow = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final peaks = [
      Offset(w * 0.14, h * 0.20),
      Offset(w * 0.46, h * 0.14),
      Offset(w * 0.78, h * 0.22),
      Offset(w * 0.90, h * 0.80),
    ];
    for (final c in peaks) {
      final pw = max(26.0, w * 0.07);
      final ph = pw * 1.3;
      final tri = Path()
        ..moveTo(c.dx, c.dy - ph * 0.5)
        ..lineTo(c.dx - pw, c.dy + ph * 0.5)
        ..lineTo(c.dx + pw, c.dy + ph * 0.5)
        ..close();
      canvas.drawPath(tri, peak);
      final cap = Path()
        ..moveTo(c.dx, c.dy - ph * 0.5)
        ..lineTo(c.dx - pw * 0.38, c.dy - ph * 0.5 + ph * 0.38)
        ..lineTo(c.dx + pw * 0.38, c.dy - ph * 0.5 + ph * 0.38)
        ..close();
      canvas.drawPath(cap, snow);
    }

    // Butiran salju
    final flake = Paint()..color = Colors.white.withValues(alpha: 0.85);
    final rng = Random(7);
    for (var i = 0; i < 38; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * w, rng.nextDouble() * h),
        1.2 + rng.nextDouble() * 2.0,
        flake,
      );
    }
  }

  void _paintTemple(Canvas canvas, double w, double h) {
    // Lantai ubin batu
    final tile = Paint()
      ..color = const Color(0xFF5D3A12).withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const step = 46.0;
    for (double x = 0; x <= w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), tile);
    }
    for (double y = 0; y <= h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), tile);
    }

    // Pilar kuil
    final pillar = Paint()
      ..color = const Color(0xFF8D6E3F).withValues(alpha: 0.45);
    final cap = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.55);
    for (final fx in [0.06, 0.40, 0.66, 0.94]) {
      final x = w * fx;
      final pw = max(10.0, w * 0.026);
      canvas.drawRect(
        Rect.fromLTWH(x - pw / 2, h * 0.08, pw, h * 0.84),
        pillar,
      );
      canvas.drawRect(Rect.fromLTWH(x - pw, h * 0.08, pw * 2, 7), cap);
      canvas.drawRect(Rect.fromLTWH(x - pw, h * 0.92 - 7, pw * 2, 7), cap);
    }

    // Lingkaran rune di lantai
    final rune = Paint()
      ..color = const Color(0xFF6A1B9A).withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final c = Offset(w * 0.5, h * 0.5);
    canvas.drawCircle(c, min(w, h) * 0.22, rune);
    canvas.drawCircle(c, min(w, h) * 0.14, rune);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      canvas.drawLine(
        c + Offset(cos(a), sin(a)) * (min(w, h) * 0.14),
        c + Offset(cos(a), sin(a)) * (min(w, h) * 0.22),
        rune,
      );
    }

    // Kilau emas
    final spark = Paint()
      ..color = const Color(0xFFFFF176).withValues(alpha: 0.8);
    final rng = Random(5);
    for (var i = 0; i < 30; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * w, rng.nextDouble() * h),
        1.0 + rng.nextDouble() * 2.2,
        spark,
      );
    }
  }

  void _paintSea(Canvas canvas, double w, double h) {
    // Garis ombak halus
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var row = 1; row <= 6; row++) {
      final y = h * row / 7;
      final path = Path()..moveTo(0, y);
      for (double x = 0; x <= w; x += 20) {
        path.quadraticBezierTo(x + 10, y - 6, x + 20, y);
      }
      canvas.drawPath(path, wave);
    }

    // Rumput laut
    final weed = Paint()
      ..color = const Color(0xFF2E7D32).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final fx in [0.06, 0.18, 0.44, 0.62, 0.92]) {
      final x = w * fx;
      final base = h - 12;
      final path = Path()
        ..moveTo(x, base)
        ..cubicTo(
          x - 8,
          base - h * 0.06,
          x + 8,
          base - h * 0.10,
          x,
          base - h * 0.15,
        );
      canvas.drawPath(path, weed);
    }

    // Karang
    final coral = Paint()
      ..color = const Color(0xFFFF7043).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final fx in [0.12, 0.50, 0.76]) {
      final x = w * fx;
      final base = h - 12;
      canvas.drawLine(Offset(x, base), Offset(x, base - 22), coral);
      canvas.drawLine(Offset(x, base - 10), Offset(x - 9, base - 20), coral);
      canvas.drawLine(Offset(x, base - 14), Offset(x + 9, base - 24), coral);
    }

    // Gelembung
    final bubble = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rng = Random(11);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * w, rng.nextDouble() * h),
        2 + rng.nextDouble() * 5,
        bubble,
      );
    }
  }

  void _drawDashedCurve(
    Canvas canvas,
    Offset p0,
    Offset p1,
    Offset p2,
    Paint paint,
  ) {
    const int samples = 24;
    const double dashLen = 7.0;
    const double gapLen = 5.0;

    final points = <Offset>[];
    for (int i = 0; i <= samples; i++) {
      final t = i / samples;
      final invT = 1 - t;
      final x = invT * invT * p0.dx + 2 * invT * t * p1.dx + t * t * p2.dx;
      final y = invT * invT * p0.dy + 2 * invT * t * p1.dy + t * t * p2.dy;
      points.add(Offset(x, y));
    }

    double drawAccum = 0;
    bool drawing = true;

    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      double segLen = (b - a).distance;
      double pos = 0;

      while (pos < segLen) {
        final target = drawing ? dashLen : gapLen;
        final remaining = target - drawAccum;
        final step = min(remaining, segLen - pos);

        final startRatio = pos / segLen;
        final endRatio = (pos + step) / segLen;
        final sPt = Offset.lerp(a, b, startRatio)!;
        final ePt = Offset.lerp(a, b, endRatio)!;

        if (drawing) {
          canvas.drawLine(sPt, ePt, paint);
        }

        pos += step;
        drawAccum += step;
        if (drawAccum >= target - 0.001) {
          drawAccum = 0;
          drawing = !drawing;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) =>
      oldDelegate is! ParchmentMapPainter || oldDelegate.world != world;
}
