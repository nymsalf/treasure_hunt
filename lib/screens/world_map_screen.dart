import 'package:flutter/material.dart';

import '../data/game_data.dart';
import '../data/world_data.dart';
import '../models/avatar_model.dart';
import '../models/stage_model.dart';
import '../services/storage_service.dart';
import '../widgets/avatar_portrait.dart';
import '../widgets/parchment_map_painter.dart';
import '../logic/scoring.dart';
import '../theme/app_theme.dart';
import 'gameplay_screen.dart';
import 'shop_screen.dart';
import 'onboarding_screen.dart';
import 'ending_screen.dart';

class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key});

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  String _playerName = '';
  AvatarModel _avatar = GameData.avatars.first;
  int _coins = 0;
  List<StageModel> _stages = [];
  bool _isLoading = true;
  int _world = 1;
  List<String> _owned = [];
  Map<String, int> _xp = {};

  int get _avatarLevel => levelForXp(_xp[_avatar.id] ?? 0);

  int get _totalStars => _stages.fold(0, (sum, s) => sum + s.stars);

  bool _isOpen(StageModel s) => s.isUnlocked && _totalStars >= s.requiredStars;

  Future<void> _openShop() async {
    await Navigator.of(context).push(fadeRoute(const ShopScreen()));
    await _refreshGameState();
  }

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _refreshGameState();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// Warna tema tiap dunia (header, chip, kartu pos).
  static Color _worldColor(int w) {
    switch (w) {
      case 2:
        return const Color(0xFFE65100);
      case 3:
        return const Color(0xFF0277BD);
      case 4:
        return const Color(0xFF00695C);
      case 5:
        return const Color(0xFF8D6E00);
      default:
        return const Color(0xFF2E7D32);
    }
  }

  Future<void> _refreshGameState() async {
    final data = await StorageService.loadGameState();
    if (!mounted) return;
    setState(() {
      _playerName = data.name;
      _avatar = data.avatar;
      _coins = data.coins;
      _stages = data.stages;
      _owned = data.owned;
      _xp = data.xp;
      _isLoading = false;
    });
  }

  Future<void> _openAvatarSwitcher() async {
    String tempSelectedId = _avatar.id;

    final chosenId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF4E7CE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Ganti Avatar Penjelajah',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Progres pos dan koin tetap aman. Pilih skill yang cocok untuk pos berikutnya!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFF5D4037)),
                    ),
                    const SizedBox(height: 14),
                    ...GameData.avatars.where((a) => _owned.contains(a.id)).map(
                      (av) {
                        final active = av.id == tempSelectedId;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () =>
                                setModalState(() => tempSelectedId = av.id),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFFFFF8E1)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: active
                                      ? const Color(0xFFD84315)
                                      : const Color(0xFFBCAAA4),
                                  width: active ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  AvatarPortrait(
                                    type: av.visualType,
                                    primaryColor: av.primaryColor,
                                    accentColor: av.accentColor,
                                    size: 46,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${av.name} • ${av.skillName}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                            color: Color(0xFF3E2723),
                                          ),
                                        ),
                                        Text(
                                          av.skillDescription,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFF5D4037),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    active
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: active
                                        ? const Color(0xFFD84315)
                                        : Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, tempSelectedId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3E2723),
                        foregroundColor: const Color(0xFFFFECB3),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'SIMPAN AVATAR',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (chosenId != null && chosenId != _avatar.id) {
      await StorageService.saveProfile(_playerName, chosenId);
      await _refreshGameState();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Avatar berganti menjadi ${_avatar.name}!'),
          backgroundColor: _avatar.primaryColor,
        ),
      );
    }
  }

  Future<void> _resetProgress() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Petualangan?'),
        content: const Text(
          'Semua progres pos, koin, dan profil penjelajah akan diulang dari awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.resetAllProgress();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushAndRemoveUntil(fadeRoute(const OnboardingScreen()), (_) => false);
    }
  }

  void _onStageTap(StageModel stage) async {
    if (!_isOpen(stage)) {
      final needStars = stage.isUnlocked && stage.requiredStars > _totalStars;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            needStars
                ? 'Butuh ${stage.requiredStars} bintang total (kamu punya $_totalStars). Ulangi pos lama untuk 3 bintang!'
                : 'Selesaikan pos sebelumnya terlebih dahulu!',
          ),
          backgroundColor: const Color(0xFF5D4037),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    await Navigator.of(context).push<bool>(
      fadeRoute(
        GameplayScreen(
          stage: stage,
          avatar: _avatar,
          currentCoins: _coins,
          allStages: _stages,
          avatarLevel: _avatarLevel,
        ),
      ),
    );

    // Selalu muat ulang: koin & item bisa berubah walau pos tidak selesai.
    await _refreshGameState();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final completedCount = _stages.where((s) => s.isCompleted).length;
    final isAllFinished = _stages.any((s) => s.isFinal && s.isCompleted);
    final worldStages = _stages.where((s) => s.world == _world).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PETA HARTA KARUN'),
        actions: [
          IconButton(
            tooltip: 'Toko',
            onPressed: _openShop,
            icon: const Icon(Icons.storefront),
          ),
          IconButton(
            tooltip: 'Ganti Avatar',
            onPressed: _openAvatarSwitcher,
            icon: const Icon(Icons.switch_account),
          ),
          IconButton(
            tooltip: 'Reset Progres',
            onPressed: _resetProgress,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Profil + Tombol Ganti Avatar + Koin
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF3E2723),
                  Color.lerp(
                    const Color(0xFF3E2723),
                    _worldColor(_world),
                    0.45,
                  )!,
                ],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _openAvatarSwitcher,
                  child: AvatarPortrait(
                    type: _avatar.visualType,
                    primaryColor: _avatar.primaryColor,
                    accentColor: _avatar.accentColor,
                    size: 48,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _playerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${_avatar.name} Lv$_avatarLevel • ${_avatar.skillName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFFFECB3),
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: _openAvatarSwitcher,
                            child: const Text(
                              '[Ganti]',
                              style: TextStyle(
                                color: Color(0xFFFFCC80),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF271815),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFFD54F)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.monetization_on,
                        color: Color(0xFFFFD54F),
                        size: 17,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$_coins',
                        style: const TextStyle(
                          color: Color(0xFFFFD54F),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isAllFinished)
            InkWell(
              onTap: () =>
                  Navigator.of(context).push(fadeRoute(const EndingScreen())),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(9),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF2E7D32),
                      Color(0xFFFFB300),
                      Color(0xFF2E7D32),
                    ],
                  ),
                ),
                child: const Text(
                  '🏆 TAMAT! Harta karun Jumanji milikmu. Ketuk untuk menonton ending lagi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 0,
              children: [
                for (final w in allWorlds)
                  Builder(
                    builder: (context) {
                      final open =
                          w.id == 1 ||
                          _stages.any((s) => s.world == w.id && s.isUnlocked);
                      return ChoiceChip(
                        selectedColor: _worldColor(w.id)
                            .withValues(alpha: 0.35),
                        side: BorderSide(
                          color: _worldColor(w.id).withValues(alpha: 0.8),
                        ),
                        avatar: open
                            ? (w.id <= 4 &&
                                      _stages.any(
                                        (s) =>
                                            s.world == w.id &&
                                            s.isBoss &&
                                            s.isCompleted,
                                      )
                                  ? const Icon(Icons.check, size: 14)
                                  : null)
                            : const Icon(Icons.lock, size: 14),
                        label: Text(w.chipLabel),
                        selected: _world == w.id,
                        onSelected: (_) {
                          if (!open) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(w.unlockHint)),
                            );
                            return;
                          }
                          setState(() => _world = w.id);
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF5D4037),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final mapW = constraints.maxWidth;
                      final mapH = constraints.maxHeight;

                      return InteractiveViewer(
                        minScale: 1.0,
                        maxScale: 2.5,
                        child: Stack(
                          children: [
                            CustomPaint(
                              size: Size(mapW, mapH),
                              painter: ParchmentMapPainter(
                                stages: worldStages,
                                world: _world,
                              ),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF0D7)
                                      .withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF5D4037),
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.explore,
                                  color: Color(0xFF3E2723),
                                  size: 26,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3E2723)
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Progres: $completedCount / ${_stages.length} Pos • ★ $_totalStars',
                                  style: const TextStyle(
                                    color: Color(0xFFFFECB3),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            ...worldStages.map((stage) {
                              final posX = (stage.mapX * mapW) - 24;
                              final posY = (stage.mapY * mapH) - 24;

                              Color nodeColor;
                              IconData nodeIcon;
                              if (stage.isCompleted) {
                                nodeColor = const Color(0xFF2E7D32);
                                nodeIcon = Icons.check;
                              } else if (_isOpen(stage)) {
                                nodeColor = const Color(0xFFD84315);
                                nodeIcon = stage.isBoss
                                    ? Icons.close
                                    : Icons.location_on;
                              } else {
                                nodeColor = const Color(0xFF616161);
                                nodeIcon = Icons.lock;
                              }

                              final pulsing =
                                  _isOpen(stage) && !stage.isCompleted;
                              return Positioned(
                                left: posX.clamp(8.0, mapW - 64),
                                top: posY.clamp(48.0, mapH - 72),
                                child: GestureDetector(
                                  onTap: () => _onStageTap(stage),
                                  child: Column(
                                    children: [
                                      AnimatedBuilder(
                                        animation: _pulse,
                                        builder: (context, child) {
                                          final g = pulsing
                                              ? _pulse.value
                                              : 0.0;
                                          return Container(
                                            width: stage.isBoss ? 48 : 42,
                                            height: stage.isBoss ? 48 : 42,
                                            decoration: BoxDecoration(
                                              color: nodeColor,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: stage.isBoss
                                                    ? const Color(0xFFFFD54F)
                                                    : Colors.white,
                                                width: 2.5,
                                              ),
                                              boxShadow: [
                                                const BoxShadow(
                                                  color: Colors.black38,
                                                  blurRadius: 5,
                                                  offset: Offset(0, 2),
                                                ),
                                                if (pulsing)
                                                  BoxShadow(
                                                    color:
                                                        const Color(
                                                          0xFFFFD54F,
                                                        ).withValues(
                                                          alpha: 0.35 + 0.4 * g,
                                                        ),
                                                    blurRadius: 8 + 14 * g,
                                                    spreadRadius: 1 + 4 * g,
                                                  ),
                                              ],
                                            ),
                                            child: child,
                                          );
                                        },
                                        child:
                                            (_isOpen(stage) &&
                                                !stage.isCompleted)
                                            ? Padding(
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                child: Image.asset(
                                                  stage.iconAsset,
                                                  errorBuilder: (_, __, ___) =>
                                                      Icon(
                                                        nodeIcon,
                                                        color: Colors.white,
                                                        size: 22,
                                                      ),
                                                ),
                                              )
                                            : Icon(
                                                nodeIcon,
                                                color: Colors.white,
                                                size: 22,
                                              ),
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF3E2723)
                                              .withValues(alpha: 0.9),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          stage.isCompleted
                                              ? '${stage.label} ${'★' * stage.stars}'
                                              : stage.label,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 112,
            padding: const EdgeInsets.only(bottom: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: worldStages.length,
              itemBuilder: (context, index) {
                final stage = worldStages[index];
                return GestureDetector(
                  onTap: () => _onStageTap(stage),
                  child: Container(
                    width: 205,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: stage.isUnlocked
                          ? Colors.white
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: stage.isCompleted
                            ? const Color(0xFF2E7D32)
                            : (stage.isUnlocked
                                  ? const Color(0xFFD84315)
                                  : Colors.grey),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                stage.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF3E2723),
                                ),
                              ),
                            ),
                            Icon(
                              stage.isCompleted
                                  ? Icons.verified
                                  : (stage.isUnlocked
                                        ? Icons.play_circle_fill
                                        : Icons.lock),
                              size: 18,
                              color: stage.isCompleted
                                  ? const Color(0xFF2E7D32)
                                  : (stage.isUnlocked
                                        ? const Color(0xFFD84315)
                                        : Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          stage.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Hadiah: +${stage.rewardCoins} Koin',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEF6C00),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
