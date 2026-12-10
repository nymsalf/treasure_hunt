import 'dart:math';

import 'package:flutter/material.dart';

/// Latar gradasi dengan debu emas yang melayang pelan.
/// Dipakai di menu dan layar lain supaya suasananya hidup.
class SparkleBackground extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  final int count;

  const SparkleBackground({
    super.key,
    required this.child,
    this.colors = const [
      Color(0xFF5D3A24),
      Color(0xFF3E2723),
      Color(0xFF1E100B),
    ],
    this.count = 38,
  });

  @override
  State<SparkleBackground> createState() => _SparkleBackgroundState();
}

class _SparkleBackgroundState extends State<SparkleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 24))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.5),
              radius: 1.2,
              colors: widget.colors,
            ),
          ),
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              painter: _DustPainter(t: _c.value, count: widget.count),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _DustPainter extends CustomPainter {
  final double t; // 0..1 berulang
  final int count;
  _DustPainter({required this.t, required this.count});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(9);
    for (var i = 0; i < count; i++) {
      final x0 = rng.nextDouble();
      final speed = 0.4 + rng.nextDouble() * 0.9;
      final phase = rng.nextDouble();
      final r = 1.2 + rng.nextDouble() * 2.6;
      // Naik perlahan dari bawah ke atas, sambil bergoyang.
      final p = (t * speed + phase) % 1.0;
      final y = size.height * (1 - p);
      final x = size.width * x0 + sin((t * 2 * pi * 2) + i) * 14;
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 2 * pi * 6 + i * 1.7));
      final fade = sin(p * pi); // muncul dan hilang halus
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = const Color(0xFFFFD54F)
              .withValues(alpha: (0.55 * twinkle * fade).clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DustPainter old) => old.t != t;
}
