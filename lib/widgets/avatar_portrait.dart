import 'package:flutter/material.dart';
import '../models/avatar_model.dart';

class AvatarPortrait extends StatelessWidget {
  final AvatarVisualType type;
  final Color primaryColor;
  final Color accentColor;
  final double size;

  const AvatarPortrait({
    super.key,
    required this.type,
    required this.primaryColor,
    required this.accentColor,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor.withValues(alpha: 0.95), primaryColor.withValues(alpha: 0.65)],
        ),
        border: Border.all(color: accentColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: CustomPaint(
          size: Size(size, size),
          painter: _ExplorerCharacterPainter(type: type, accentColor: accentColor),
        ),
      ),
    );
  }
}

class _ExplorerCharacterPainter extends CustomPainter {
  final AvatarVisualType type;
  final Color accentColor;

  _ExplorerCharacterPainter({required this.type, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Latar belakang nuansa hutan/senja
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.12),
          Colors.black.withValues(alpha: 0.35),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Bahu / baju penjelajah
    final shirtPaint = Paint()..color = const Color(0xFF4E342E);
    final shoulderRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.92),
      width: w * 0.78,
      height: h * 0.44,
    );
    canvas.drawOval(shoulderRect, shirtPaint);

    // Syal / aksen dada
    final scarfPaint = Paint()..color = accentColor;
    final scarfPath = Path()
      ..moveTo(w * 0.34, h * 0.72)
      ..lineTo(w * 0.66, h * 0.72)
      ..lineTo(w * 0.50, h * 0.88)
      ..close();
    canvas.drawPath(scarfPath, scarfPaint);

    // Wajah
    final skinPaint = Paint()..color = const Color(0xFFE8B896);
    canvas.drawCircle(Offset(w * 0.5, h * 0.52), w * 0.21, skinPaint);

    // Mata & ekspresi tegas
    final eyePaint = Paint()..color = const Color(0xFF212121);
    canvas.drawCircle(Offset(w * 0.43, h * 0.51), w * 0.028, eyePaint);
    canvas.drawCircle(Offset(w * 0.57, h * 0.51), w * 0.028, eyePaint);

    // Senyum tipis percaya diri
    final smilePaint = Paint()
      ..color = const Color(0xFF4E342E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.55), width: w * 0.16, height: w * 0.10),
      0.15,
      2.8,
      false,
      smilePaint,
    );

    // Atribut khas tiap karakter
    switch (type) {
      case AvatarVisualType.bravestone:
        // Topi petualang coklat + lencana kompas
        final hatPaint = Paint()..color = const Color(0xFF5D4037);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.35), width: w * 0.66, height: w * 0.16),
          hatPaint,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.34), width: w * 0.38, height: w * 0.30),
          3.14,
          3.14,
          true,
          hatPaint,
        );
        break;

      case AvatarVisualType.ruby:
        // Rambut merah/coklat kemerahan tergerai + ikat/aksen merah
        final hairPaint = Paint()..color = const Color(0xFF8E24AA);
        canvas.drawCircle(Offset(w * 0.5, h * 0.38), w * 0.23, hairPaint);
        canvas.drawCircle(Offset(w * 0.31, h * 0.52), w * 0.10, hairPaint);
        canvas.drawCircle(Offset(w * 0.69, h * 0.52), w * 0.10, hairPaint);
        canvas.drawCircle(Offset(w * 0.5, h * 0.52), w * 0.20, skinPaint);
        canvas.drawCircle(Offset(w * 0.43, h * 0.51), w * 0.028, eyePaint);
        canvas.drawCircle(Offset(w * 0.57, h * 0.51), w * 0.028, eyePaint);
        break;

      case AvatarVisualType.shelly:
        // Topi safari krem + kacamata bulat ilmuwan
        final pithPaint = Paint()..color = const Color(0xFFD7CCC8);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.34), width: w * 0.62, height: w * 0.15),
          pithPaint,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.33), width: w * 0.34, height: w * 0.26),
          3.14,
          3.14,
          true,
          pithPaint,
        );
        final glassPaint = Paint()
          ..color = const Color(0xFF263238)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.022;
        canvas.drawCircle(Offset(w * 0.43, h * 0.51), w * 0.055, glassPaint);
        canvas.drawCircle(Offset(w * 0.57, h * 0.51), w * 0.055, glassPaint);
        break;

      case AvatarVisualType.finbar:
        // Topi rimba hijau zaitun + tas ransel logistik di belakang
        final packPaint = Paint()..color = const Color(0xFF6D4C41);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(w * 0.24, h * 0.78), width: w * 0.22, height: h * 0.24),
            Radius.circular(w * 0.05),
          ),
          packPaint,
        );
        final jungleHat = Paint()..color = const Color(0xFF33691E);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.35), width: w * 0.64, height: w * 0.15),
          jungleHat,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.34), width: w * 0.36, height: w * 0.28),
          3.14,
          3.14,
          true,
          jungleHat,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}