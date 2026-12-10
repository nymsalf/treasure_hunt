import 'dart:math';

import 'package:flutter/material.dart';

import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Layar ending: cerita penutup, peti harta karun terbuka, hujan koin,
/// lalu ringkasan petualangan dan gelar akhir.
class EndingScreen extends StatefulWidget {
  const EndingScreen({super.key});

  @override
  State<EndingScreen> createState() => _EndingScreenState();
}

class _EndingScreenState extends State<EndingScreen>
    with SingleTickerProviderStateMixin {
  static const double _total = 20; // detik

  static const List<String> _story = [
    'Hutan, gurun, gunung es, dan dasar laut sudah kamu lewati...',
    'Kini kamu tiba di jantung Jumanji, kuil tempat harta terbesar disembunyikan.',
    'Penjaga kuil telah runtuh. Sebuah peti emas bergetar pelan... lalu terbuka.',
  ];

  late final AnimationController _c;
  bool _sfxPlayed = false;
  bool _bgmStarted = false;

  String _name = 'Penjelajah';
  String _avatarName = '';
  int _coins = 0;
  int _stars = 0;
  int _maxStars = 1;
  int _done = 0;
  int _count = 1;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 20))
      ..addListener(_onTick)
      ..forward();
    _load();
  }

  Future<void> _load() async {
    final data = await StorageService.loadGameState();
    if (!mounted) return;
    setState(() {
      _name = data.name;
      _avatarName = data.avatar.name;
      _coins = data.coins;
      _stars = data.stages.fold(0, (a, s) => a + s.stars);
      _maxStars = data.stages.length * 3;
      _done = data.stages.where((s) => s.isCompleted).length;
      _count = data.stages.length;
    });
  }

  double get _sec => _c.value * _total;

  /// Progres 0..1 dari detik [a] sampai [b].
  double _seg(double a, double b) => ((_sec - a) / (b - a)).clamp(0.0, 1.0);

  void _onTick() {
    if (!_sfxPlayed && _sec >= 11.2) {
      _sfxPlayed = true;
      AudioService.sfx('treasure');
      AudioService.haptic(heavy: true);
    }
    if (!_bgmStarted && _sec >= 15) {
      _bgmStarted = true;
      AudioService.playBgm();
    }
  }

  void _skip() {
    if (_sec < 10) _c.forward(from: 10 / _total);
  }

  String get _rank {
    final pct = _stars / _maxStars;
    if (pct >= 0.85) return 'LEGENDA JUMANJI';
    if (pct >= 0.6) return 'PEMBURU HARTA SEJATI';
    if (pct >= 0.35) return 'PETUALANG BERANI';
    return 'PENJELAJAH PEMULA';
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _storyText() {
    // Tiga baris cerita muncul bergantian, lalu semuanya memudar.
    final fadeOut = 1 - _seg(9, 10);
    return Opacity(
      opacity: fadeOut,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _story.length; i++)
              Opacity(
                opacity: _seg(0.5 + i * 2.8, 1.8 + i * 2.8),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Text(
                    _story[i],
                    textAlign: TextAlign.center,
                    style: AppTheme.titleStyle.copyWith(
                      fontSize: 17,
                      height: 1.6,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w600,
                      color: AppColors.sand,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.sand, fontSize: 13.5),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsCard() {
    final p = _seg(15, 16.5);
    return Opacity(
      opacity: p,
      child: Transform.translate(
        offset: Offset(0, (1 - p) * 24),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gold, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.35),
                blurRadius: 18,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$_name, sang $_rank',
                textAlign: TextAlign.center,
                style: AppTheme.titleStyle.copyWith(
                  fontSize: 15,
                  color: AppColors.gold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bersama $_avatarName, kamu menaklukkan Jumanji.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.sand,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const Divider(color: Colors.white24, height: 22),
              _statRow(Icons.monetization_on, 'Total koin', '$_coins'),
              _statRow(Icons.star, 'Bintang terkumpul', '$_stars / $_maxStars'),
              _statRow(Icons.flag, 'Pos diselesaikan', '$_done / $_count'),
              if (_stars < _maxStars) ...[
                const SizedBox(height: 8),
                const Text(
                  'Ulangi pos lama untuk mengejar 3 bintang dan semua pencapaian.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 11.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120A07),
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final reveal = _seg(11, 13);
          final chestIn = _seg(9.5, 10.8);
          final lid = Curves.easeOutBack.transform(_seg(11, 12.6));
          final titleP = _seg(13, 14.5);
          final btnP = _seg(16.5, 17.5);

          return Stack(
            children: [
              // Latar: gelap -> keemasan saat peti terbuka
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, 0.1),
                      radius: 1.1,
                      colors: [
                        Color.lerp(
                          const Color(0xFF2B1810),
                          const Color(0xFF8D5A00),
                          reveal,
                        )!,
                        const Color(0xFF120A07),
                      ],
                    ),
                  ),
                ),
              ),
              // Sinar emas berputar
              Positioned.fill(
                child: CustomPaint(
                  painter: _RaysPainter(time: _sec, intensity: reveal),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_sec < 10) _storyText(),
                        if (_sec >= 9.5) ...[
                          Opacity(
                            opacity: chestIn,
                            child: SizedBox(
                              width: 240,
                              height: 190,
                              child: CustomPaint(
                                painter: _ChestPainter(lid: lid, glow: reveal),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Opacity(
                            opacity: titleP,
                            child: Transform.scale(
                              scale: 0.85 + 0.15 * titleP,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Text(
                                  'HARTA KARUN JUMANJI\nDITEMUKAN!',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.titleStyle.copyWith(
                                    fontSize: 26,
                                    height: 1.3,
                                    color: AppColors.gold,
                                    shadows: [
                                      Shadow(
                                        color: AppColors.amber.withValues(
                                          alpha: 0.9,
                                        ),
                                        blurRadius: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _statsCard(),
                          const SizedBox(height: 18),
                          Opacity(
                            opacity: btnP,
                            child: SizedBox(
                              width: 240,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: btnP < 0.9
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.map),
                                label: const Text(
                                  'KEMBALI KE PETA',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.orange,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Hujan koin
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _CoinRainPainter(
                      t: max(0.0, _sec - 12.2),
                      active: _sec >= 12.2,
                    ),
                  ),
                ),
              ),
              if (_sec < 10)
                Positioned(
                  top: 8,
                  right: 8,
                  child: SafeArea(
                    child: TextButton(
                      onPressed: _skip,
                      child: const Text(
                        'LEWATI ▸',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Sinar emas yang berputar dari tengah layar.
class _RaysPainter extends CustomPainter {
  final double time;
  final double intensity;
  _RaysPainter({required this.time, required this.intensity});

  @override
  void paint(Canvas canvas, Size size) {
    if (intensity <= 0) return;
    final cx = size.width / 2;
    final cy = size.height * 0.36;
    final r = size.longestSide;
    const rays = 14;
    final paint = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.16 * intensity);
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(time * 0.18);
    for (var i = 0; i < rays; i++) {
      final a1 = i * 2 * pi / rays;
      final a2 = a1 + pi / rays;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(cos(a1) * r, sin(a1) * r)
        ..lineTo(cos(a2) * r, sin(a2) * r)
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RaysPainter old) =>
      old.time != time || old.intensity != intensity;
}

/// Peti harta: badan, tutup yang terbuka, cahaya, dan tumpukan koin.
class _ChestPainter extends CustomPainter {
  final double lid; // 0 = tertutup, 1 = terbuka
  final double glow;
  _ChestPainter({required this.lid, required this.glow});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 240;
    final sy = size.height / 190;
    canvas.scale(sx, sy);

    // Bayangan
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 176), width: 200, height: 18),
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );

    // Cahaya dari dalam peti
    if (glow > 0) {
      canvas.drawCircle(
        const Offset(120, 92),
        110 * glow,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  const Color(0xFFFFF59D).withValues(alpha: 0.85 * glow),
                  const Color(0xFFFFB300).withValues(alpha: 0.0),
                ],
              ).createShader(
                Rect.fromCircle(center: const Offset(120, 92), radius: 110),
              ),
      );
    }

    // Badan peti
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 90, 200, 82),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8D6E63), Color(0xFF4E342E)],
        ).createShader(body.outerRect),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF2E1B14),
    );
    final band = Paint()..color = const Color(0xFFFFC107);
    canvas.drawRect(const Rect.fromLTWH(44, 90, 14, 82), band);
    canvas.drawRect(const Rect.fromLTWH(182, 90, 14, 82), band);
    canvas.drawRect(const Rect.fromLTWH(20, 90, 200, 7), band);

    // Tumpukan koin yang terlihat saat tutup terbuka
    if (lid > 0.05) {
      final coin = Paint()
        ..color = const Color(0xFFFFD54F)
            .withValues(alpha: lid.clamp(0.0, 1.0));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(120, 92), width: 176, height: 24),
        coin,
      );
      final dot = Paint()
        ..color = const Color(0xFFFFF176)
            .withValues(alpha: lid.clamp(0.0, 1.0));
      const spots = [
        Offset(70, 86),
        Offset(92, 80),
        Offset(118, 78),
        Offset(144, 80),
        Offset(168, 86),
        Offset(105, 90),
        Offset(135, 90),
      ];
      for (final s in spots) {
        canvas.drawCircle(s, 8, dot);
      }
    }

    // Gembok (hilang saat peti terbuka)
    final lockA = (1 - lid * 3).clamp(0.0, 1.0);
    if (lockA > 0) {
      canvas.drawCircle(
        const Offset(120, 104),
        11,
        Paint()..color = const Color(0xFFFFD54F).withValues(alpha: lockA),
      );
      canvas.drawCircle(
        const Offset(120, 104),
        4,
        Paint()..color = const Color(0xFF3E2723).withValues(alpha: lockA),
      );
    }

    // Tutup peti, berputar di engsel kiri
    canvas.save();
    canvas.translate(20, 90);
    canvas.rotate(-lid * 1.15);
    final lidRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(0, -48, 200, 48),
      topLeft: const Radius.circular(48),
      topRight: const Radius.circular(48),
    );
    canvas.drawRRect(
      lidRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA1887F), Color(0xFF6D4C41)],
        ).createShader(lidRect.outerRect),
    );
    canvas.drawRRect(
      lidRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF2E1B14),
    );
    canvas.drawRect(const Rect.fromLTWH(24, -46, 14, 46), band);
    canvas.drawRect(const Rect.fromLTWH(162, -46, 14, 46), band);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChestPainter old) =>
      old.lid != lid || old.glow != glow;
}

/// Koin emas yang berjatuhan dan berputar.
class _CoinRainPainter extends CustomPainter {
  final double t;
  final bool active;
  _CoinRainPainter({required this.t, required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;
    final rng = Random(42);
    final fill = Paint()..color = const Color(0xFFFFD54F);
    final edge = Paint()
      ..color = const Color(0xFFB8860B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (var i = 0; i < 46; i++) {
      final x = rng.nextDouble() * size.width;
      final speed = 90 + rng.nextDouble() * 170;
      final delay = rng.nextDouble() * 5;
      final radius = 5 + rng.nextDouble() * 6;
      final tt = t - delay;
      if (tt < 0) continue;
      final y = (tt * speed) % (size.height + 40) - 20;
      final squash = 0.25 + 0.75 * cos(tt * 4 + i).abs();
      final rect = Rect.fromCenter(
        center: Offset(x, y),
        width: radius * 2 * squash,
        height: radius * 2,
      );
      canvas.drawOval(rect, fill);
      canvas.drawOval(rect, edge);
    }
  }

  @override
  bool shouldRepaint(covariant _CoinRainPainter old) =>
      old.t != t || old.active != active;
}
