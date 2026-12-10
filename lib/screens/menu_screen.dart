import 'dart:math';

import 'package:flutter/material.dart';

import '../data/game_data.dart';
import '../logic/scoring.dart';
import '../models/stage_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../services/exit_service.dart';
import '../theme/app_theme.dart';
import '../widgets/sparkle_background.dart';
import 'achievements_screen.dart';
import 'gameplay_screen.dart';
import 'settings_screen.dart';
import 'world_map_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow;
  String _name = '';
  bool _dailyDone = false;

  @override
  void initState() {
    super.initState();
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _load();
    AudioService.init().then((_) => AudioService.playBgm());
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await StorageService.loadGameState();
    final done = await StorageService.isDailyDone();
    if (!mounted) return;
    setState(() {
      _name = data.name;
      _dailyDone = done;
    });
  }

  Future<void> _go(Widget page) async {
    AudioService.sfx('click');
    await Navigator.of(context).push(fadeRoute(page));
    await _load();
    AudioService.playBgm();
  }

  Future<void> _startDaily() async {
    if (_dailyDone) return;
    AudioService.sfx('click');
    final data = await StorageService.loadGameState();
    final all = GameData.getInitialStages().expand((s) => s.pool).toList();
    final d = DateTime.now();
    final q =
        all[Random(d.year * 10000 + d.month * 100 + d.day).nextInt(all.length)];
    final stage = StageModel(
      id: 0,
      label: 'Harian',
      title: 'Tantangan Harian',
      subtitle: 'Soal baru setiap hari',
      mapX: 0,
      mapY: 0,
      npc: 'Papan Jumanji berdengung: "Satu soal untuk hari ini, penjelajah."',
      rewardCoins: 150,
      pool: [q],
    );
    if (!mounted) return;
    await Navigator.of(context).push(
      fadeRoute(
        GameplayScreen(
          stage: stage,
          avatar: data.avatar,
          currentCoins: data.coins,
          allStages: <StageModel>[],
          avatarLevel: levelForXp(data.xp[data.avatar.id] ?? 0),
          daily: true,
        ),
      ),
    );
    await _load();
  }

  Widget _btn(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: 260,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? AppColors.brown,
            foregroundColor: Colors.white,
            elevation: 6,
            shadowColor: (color ?? AppColors.brown).withValues(alpha: 0.7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: AppColors.gold.withValues(alpha: 0.55),
                width: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        ExitService.exitConfirmation(context);
      },
    child: Scaffold(
      backgroundColor: AppColors.darkBrown,
      body: SparkleBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _glow,
                    builder: (context, child) => Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(
                              alpha: 0.18 + 0.30 * _glow.value,
                            ),
                            blurRadius: 24 + 22 * _glow.value,
                            spreadRadius: 2 + 6 * _glow.value,
                          ),
                        ],
                      ),
                      child: child,
                    ),
                    child: const Icon(
                      Icons.explore,
                      size: 80,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'JUMANJI',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      color: AppColors.sand,
                      shadows: [
                        Shadow(
                          color: AppColors.amber.withValues(alpha: 0.8),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'TREASURE HUNT',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 5,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Selamat datang, $_name!',
                    style: const TextStyle(color: AppColors.sand),
                  ),
                  const SizedBox(height: 28),
                  _btn(
                    Icons.play_arrow,
                    'LANJUTKAN PETUALANGAN',
                    () => _go(const WorldMapScreen()),
                    color: AppColors.orange,
                  ),
                  _btn(
                    Icons.today,
                    _dailyDone ? 'HARIAN SELESAI ✓' : 'TANTANGAN HARIAN',
                    _dailyDone ? null : _startDaily,
                  ),
                  _btn(
                    Icons.emoji_events,
                    'PENCAPAIAN & STATISTIK',
                    () => _go(const AchievementsScreen()),
                  ),
                  _btn(
                    Icons.settings,
                    'PENGATURAN',
                    () => _go(const SettingsScreen()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      )
    );
  }
}
