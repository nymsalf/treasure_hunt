import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/game_data.dart';
import 'ending_screen.dart';
import '../data/world_data.dart';
import '../logic/achievements.dart';
import '../logic/scoring.dart';
import '../models/avatar_model.dart';
import '../models/stage_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_portrait.dart';

class GameplayScreen extends StatefulWidget {
  final StageModel stage;
  final AvatarModel avatar;
  final int currentCoins;
  final List<StageModel> allStages;
  final int avatarLevel;
  final bool daily;

  const GameplayScreen({
    super.key,
    required this.stage,
    required this.avatar,
    required this.currentCoins,
    required this.allStages,
    this.avatarLevel = 1,
    this.daily = false,
  });

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin {
  static const int _hintPrice = 30;
  static const int _revivePrice = 50;
  static const int _maxLives = 3;

  final TextEditingController _inputController = TextEditingController();
  late final AnimationController _shake;
  late final List<QuestionModel> _questions;
  int _qIndex = 0;
  QuestionModel get _q => _questions[_qIndex];
  int get _level => widget.avatarLevel;
  final Stopwatch _watch = Stopwatch();
  Timer? _timer;

  int _coins = 0;
  Inventory _inv = Inventory();

  late int _maxSeconds;
  late int _secondsLeft;
  int _lives = _maxLives;
  int _mistakes = 0;
  int _hintsUsed = 0;
  int _skillCharges = 2;
  bool _showHint = false;
  bool _finished = false;
  late final WorldInfo _rules = worldInfoFor(widget.stage.world);
  int _freezeLeft = 0;
  Timer? _freezeTimer;
  int _oxygenLeft = 0;
  List<String> _visibleOptions = [];
  String? _selectedOption;
  final List<int> _dial = [0, 0, 0];

  @override
  void initState() {
    super.initState();
    if (widget.daily) {
      _questions = List.of(widget.stage.pool);
    } else if (widget.stage.isBoss) {
      _questions = List.of(widget.stage.pool)..shuffle();
    } else {
      // Pos biasa: 3 soal berurutan (2 milik pos + 1 dari bank dunia).
      _questions = GameData.regularSet(widget.stage);
    }
    _coins = widget.currentCoins;
    _visibleOptions = List.from(_q.options);
    _skillCharges = skillChargesFor(_level);
    _oxygenLeft =
        _rules.oxygenCharges + (widget.stage.isBoss ? _rules.oxygenCharges : 0);
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _secondsLeft = widget.stage.timeLimit;
    if (!widget.stage.isBoss && !widget.daily && _questions.length > 1) {
      _secondsLeft += 20 * (_questions.length - 1);
    }
    if (widget.avatar.skillType == SkillType.extraTime) {
      _secondsLeft += extraTimeSeconds(_level);
    }
    _maxSeconds = _secondsLeft;

    _watch.start();
    AudioService.stopBgm();
    _loadExtras();
    _startTimer();
  }

  Future<void> _loadExtras() async {
    final data = await StorageService.loadGameState();
    if (!mounted) return;
    setState(() => _inv = data.inventory);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        _onTimeUp();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _addSeconds(int s) {
    _secondsLeft += s;
    if (_secondsLeft > _maxSeconds) _maxSeconds = _secondsLeft;
  }

  void _startFreeze() {
    _freezeTimer?.cancel();
    setState(() => _freezeLeft = _rules.freezeSeconds);
    _freezeTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _freezeLeft <= 1) {
        t.cancel();
        if (mounted) setState(() => _freezeLeft = 0);
      } else {
        setState(() => _freezeLeft--);
      }
    });
  }

  void _useOxygen() {
    if (_finished || _oxygenLeft <= 0) return;
    setState(() {
      _oxygenLeft--;
      _addSeconds(_rules.oxygenSeconds);
    });
    _snack(
      '🫧 Oksigen terisi +${_rules.oxygenSeconds} detik!',
      color: _rules.ruleColor,
    );
  }

  void _snack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _click() {
    AudioService.sfx('click');
  }

  void _onTimeUp() {
    if (_finished || !mounted) return;
    _finished = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('⏳ Waktu Habis!'),
        content: const Text(
          'Waktu habis sebelum jawaban terkirim. Coba lagi di pos ini!',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, true);
            },
            child: const Text('Kembali ke Peta'),
          ),
        ],
      ),
    );
  }

  void _onNoLives() {
    _timer?.cancel();
    final canRevive = _coins >= _revivePrice;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('💔 Nyawa Habis!'),
        content: Text(
          'Kamu kehabisan nyawa. Pulihkan $_maxLives nyawa seharga $_revivePrice koin, atau mundur ke peta.\n\nKoinmu: $_coins',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, true);
            },
            child: const Text('Mundur ke Peta'),
          ),
          ElevatedButton(
            onPressed: canRevive
                ? () async {
                    Navigator.pop(ctx);
                    setState(() {
                      _coins -= _revivePrice;
                      _lives = _maxLives;
                    });
                    await StorageService.setCoins(_coins);
                    _startTimer();
                  }
                : null,
            child: const Text('Pulihkan ($_revivePrice koin)'),
          ),
        ],
      ),
    );
  }

  void _activateAvatarSkill() {
    if (_skillCharges <= 0 || _finished) return;
    var used = true;

    setState(() {
      switch (widget.avatar.skillType) {
        case SkillType.eliminateOption:
          if (_q.type == QuestionType.multipleChoice &&
              _visibleOptions.length > 2) {
            for (
              var n = 0;
              n < eliminateCountFor(_level) && _visibleOptions.length > 2;
              n++
            ) {
              final wrong = _visibleOptions.firstWhere(
                (o) => o != _q.correctAnswer,
              );
              _visibleOptions.remove(wrong);
              if (_selectedOption == wrong) _selectedOption = null;
            }
          } else {
            _showHint = true; // skill gratis, tidak mengurangi bintang
          }
          break;
        case SkillType.extraTime:
          _addSeconds(extraTimeSeconds(_level));
          break;
        case SkillType.freeHint:
          _showHint = true;
          break;
        case SkillType.bonusCoins:
          used = false; // pasif, tidak perlu diaktifkan
          break;
      }
      if (used) _skillCharges--;
    });

    _snack(
      used
          ? 'Skill "${widget.avatar.skillName}" diaktifkan! Sisa $_skillCharges kali.'
          : 'Skill ini aktif otomatis saat pos selesai.',
      color: widget.avatar.primaryColor,
    );
  }

  Future<void> _buyHint() async {
    if (_showHint || _finished) return;
    if (_inv.hint > 0) {
      setState(() {
        _inv.hint--;
        _showHint = true;
        _hintsUsed++;
      });
      await StorageService.saveInventory(_inv);
    } else if (_coins >= _hintPrice) {
      setState(() {
        _coins -= _hintPrice;
        _showHint = true;
        _hintsUsed++;
      });
      await StorageService.setCoins(_coins);
    } else {
      _snack('Koin tidak cukup untuk petunjuk ($_hintPrice koin).');
    }
  }

  Future<void> _useTimeItem() async {
    if (_inv.extraTime <= 0) {
      _snack('Kamu belum punya item Waktu +10. Beli di toko!');
      return;
    }
    setState(() {
      _inv.extraTime--;
      _addSeconds(10);
    });
    await StorageService.saveInventory(_inv);
  }

  Future<void> _useSkip() async {
    if (_finished) return;
    if (_inv.skip <= 0) {
      _snack('Kamu belum punya item Lewati Soal. Beli di toko!');
      return;
    }
    setState(() => _inv.skip--);
    await StorageService.saveInventory(_inv);
    await _finishStage(stars: 1, skipped: true);
  }

  String _currentAnswer() {
    switch (_q.type) {
      case QuestionType.multipleChoice:
        return _selectedOption ?? '';
      case QuestionType.dial:
        return _dial.join();
      default:
        return _inputController.text.trim();
    }
  }

  Future<void> _submitAnswer() async {
    if (_finished || _freezeLeft > 0) return;
    final userAnswer = _currentAnswer();

    if (userAnswer.isEmpty) {
      _snack('Pilih atau ketik jawabanmu dulu!');
      return;
    }

    if (!isAnswerCorrect(userAnswer, _q.correctAnswer)) {
      setState(() {
        _lives--;
        _mistakes++;
        _secondsLeft = (_secondsLeft - _rules.wrongPenalty).clamp(1, 999);
      });
      _shake.forward(from: 0);
      AudioService.sfx('wrong');
      AudioService.haptic(heavy: true);
      if (_lives <= 0) {
        _onNoLives();
      } else {
        if (_rules.freezeSeconds > 0) _startFreeze();
        _snack(
          _rules.freezeSeconds > 0
              ? '${_rules.lockIcon} Salah! Nyawa -1, waktu -${_rules.wrongPenalty} dtk, tombol terkunci ${_rules.freezeSeconds} dtk.'
              : '❌ Salah! Nyawa -1 dan waktu -${_rules.wrongPenalty} detik.',
          color: AppColors.red,
        );
      }
      return;
    }

    AudioService.sfx('correct');
    AudioService.haptic();

    // Bos: soal beruntun, nyawa dipakai bersama.
    if (_qIndex < _questions.length - 1) {
      setState(() {
        _qIndex++;
        _selectedOption = null;
        _inputController.clear();
        _dial.setAll(0, [0, 0, 0]);
        _visibleOptions = List.from(_q.options);
        _showHint = false;
        if (widget.stage.isBoss && _rules.bossBonusSeconds > 0) {
          _addSeconds(_rules.bossBonusSeconds);
        }
      });
      if (widget.stage.isBoss) {
        _snack(
          _rules.bossBonusSeconds > 0
              ? '💥 Serangan tepat! +${_rules.bossBonusSeconds} dtk. ${widget.stage.bossName} masih berdiri...'
              : '💥 Serangan tepat! ${widget.stage.bossName} masih berdiri...',
          color: AppColors.green,
        );
      } else {
        _snack(
          '✅ Benar! Lanjut ke soal ${_qIndex + 1} dari ${_questions.length}.',
          color: AppColors.green,
        );
      }
      return;
    }

    final stars = calcStars(
      secondsLeft: _secondsLeft,
      totalSeconds: _maxSeconds,
      mistakes: _mistakes,
      hintsUsed: _hintsUsed,
    );
    await _finishStage(stars: stars);
  }

  Future<void> _finishStage({required int stars, bool skipped = false}) async {
    _finished = true;
    _timer?.cancel();
    _watch.stop();
    final elapsed = _watch.elapsed.inSeconds;
    final stage = widget.stage;

    var earned = skipped
        ? 0
        : coinsEarned(
            baseCoins: stage.rewardCoins,
            newStars: stars,
            oldStars: stage.stars,
          );
    if (widget.avatar.skillType == SkillType.bonusCoins) {
      earned = (earned * (100 + bonusCoinPercent(_level)) / 100).round();
    }
    final total = _coins + earned;

    final unlockedNow = <String>[];
    if (widget.daily) {
      await StorageService.markDailyDone(total);
    } else {
      stage.isCompleted = true;
      if (stars > stage.stars) stage.stars = stars;
      for (final s in widget.allStages) {
        if (s.unlockedBy.contains(stage.id) && !s.isUnlocked) {
          s.isUnlocked = true;
          unlockedNow.add(s.title);
        }
      }
      await StorageService.completeStage(
        stageId: stage.id,
        totalCoins: total,
        allStages: widget.allStages,
      );
    }
    final shownStars = widget.daily ? stars : stage.stars;

    final candidates = candidateAchievements(
      completedCount: widget.allStages.where((s) => s.isCompleted).length,
      threeStarCount: widget.allStages.where((s) => s.stars >= 3).length,
      totalCoins: total,
      isBoss: stage.isBoss,
      isFinal: stage.isFinal,
      mistakes: _mistakes,
      hints: _hintsUsed,
      elapsed: elapsed,
      skipped: skipped,
      daily: widget.daily,
    );
    final result = await StorageService.recordResult(
      avatarId: widget.avatar.id,
      xpGain: xpForResult(stars: stars, isBoss: stage.isBoss),
      stageKey: widget.daily ? 'daily' : '${stage.id}',
      label: stage.label.isEmpty ? stage.title : stage.label,
      elapsed: elapsed,
      mistakes: _mistakes,
      score: scoreFor(stars: stars, secondsLeft: _secondsLeft),
      candidateAchievements: candidates,
    );
    if (!mounted) return;

    final leveledUp = levelForXp(result.newXp) > _level;
    final achTitles = result.newAchievements
        .map((id) => achievementById(id)?.title ?? id)
        .toList();
    AudioService.sfx('win');

    String heading = 'POS SELESAI!';
    if (widget.daily) heading = 'TANTANGAN SELESAI!';
    if (stage.isBoss) heading = '${stage.bossName.toUpperCase()} KALAH!';
    String? epilog;
    if (stage.epilog.isNotEmpty) {
      epilog = stage.epilog;
    } else if (stage.isFinal) {
      epilog = 'Arca penjaga runtuh. Di balik debu emas, peti harta Jumanji terbuka perlahan...';
    } else if (stage.isBoss) {
      epilog = '${stage.bossName} tumbang. Gerbang menuju Dunia 2 terbuka!';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.brown, width: 2),
        ),
        title: Column(
          children: [
            Text(
              heading,
              textAlign: TextAlign.center,
              style: AppTheme.titleStyle.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final on = i < shownStars;
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: on ? 1 : 0.6),
                  duration: Duration(milliseconds: 350 + i * 250),
                  curve: Curves.elasticOut,
                  builder: (_, v, __) => Transform.scale(
                    scale: v,
                    child: Icon(
                      on ? Icons.star : Icons.star_border,
                      size: 44,
                      color: on ? AppColors.amber : Colors.brown.shade300,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                skipped
                    ? 'Pos dilewati dengan item.'
                    : 'Sisa waktu $_secondsLeft dtk • salah $_mistakes • petunjuk $_hintsUsed',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.midBrown,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: earned),
                  duration: const Duration(milliseconds: 900),
                  builder: (_, v, __) => Text(
                    'Hadiah: +$v Koin',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${widget.avatar.name}: +${xpForResult(stars: stars, isBoss: stage.isBoss)} XP',
                style: const TextStyle(fontSize: 12.5),
              ),
              if (leveledUp)
                Text(
                  '⬆ LEVEL NAIK! Lv ${levelForXp(result.newXp)}',
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ...unlockedNow.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '🔓 $t terbuka!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              ...achTitles.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '🏆 Pencapaian: $t',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              if (epilog != null) ...[
                const SizedBox(height: 10),
                Text(
                  epilog,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                if (stage.isFinal && !widget.daily) {
                  await Navigator.of(context)
                      .push(fadeRoute(const EndingScreen()));
                }
                if (!mounted) return;
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: stage.isFinal
                    ? AppColors.orange
                    : AppColors.green,
                foregroundColor: Colors.white,
              ),
              child: Text(
                widget.daily
                    ? 'KEMBALI KE MENU'
                    : (stage.isFinal
                          ? 'BUKA PETI HARTA KARUN ✨'
                          : 'LANJUT KE PETA'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _freezeTimer?.cancel();
    _watch.stop();
    AudioService.playBgm();
    _shake.dispose();
    _inputController.dispose();
    super.dispose();
  }

  Widget _miniButton(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    Color? color,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.brown,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildTimer() {
    final urgent = _secondsLeft <= 10;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              value: (_secondsLeft / _maxSeconds).clamp(0.0, 1.0),
              strokeWidth: 5,
              color: urgent ? const Color(0xFFFF5252) : _rules.timerColor,
              backgroundColor: AppColors.midBrown,
            ),
          ),
          Text(
            '$_secondsLeft',
            style: TextStyle(
              color: urgent ? const Color(0xFFFF5252) : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: urgent ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDial() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              IconButton(
                onPressed: () {
                  _click();
                  setState(() => _dial[i] = (_dial[i] + 1) % 10);
                },
                icon: const Icon(Icons.keyboard_arrow_up, size: 32),
              ),
              Container(
                width: 58,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.darkBrown,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                child: Text(
                  '${_dial[i]}',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  _click();
                  setState(() => _dial[i] = (_dial[i] + 9) % 10);
                },
                icon: const Icon(Icons.keyboard_arrow_down, size: 32),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildAnswerArea() {
    switch (_q.type) {
      case QuestionType.multipleChoice:
        return Column(
          children: _visibleOptions.map((option) {
            final isSelected = _selectedOption == option;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () {
                  _click();
                  setState(() => _selectedOption = option);
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.midBrown : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.orange
                          : const Color(0xFFBCAAA4),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.check_circle : Icons.circle_outlined,
                        color: isSelected ? AppColors.gold : AppColors.brown,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          option,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.darkBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      case QuestionType.dial:
        return _buildDial();
      case QuestionType.scramble:
      case QuestionType.logicInput:
        final isScramble = _q.type == QuestionType.scramble;
        return TextField(
          controller: _inputController,
          textCapitalization: isScramble
              ? TextCapitalization.characters
              : TextCapitalization.none,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            labelText: isScramble
                ? 'Ketik kata yang benar'
                : 'Ketik Jawaban Kode / Angka',
            hintText: 'Masukkan jawaban di sini...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final skillLabel = widget.avatar.skillType == SkillType.bonusCoins
        ? 'Skill pasif: ${widget.avatar.skillName}'
        : 'Skill: ${widget.avatar.skillName} ($_skillCharges)';

    return Scaffold(
      appBar: AppBar(title: Text(widget.stage.title)),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.parchment,
              Color.lerp(AppColors.parchment, _rules.ruleColor, 0.22)!,
            ],
          ),
        ),
        child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Karakter, nyawa, timer
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.darkBrown,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    AvatarPortrait(
                      type: widget.avatar.visualType,
                      primaryColor: widget.avatar.primaryColor,
                      accentColor: widget.avatar.accentColor,
                      size: 44,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.avatar.name} • Lv $_level',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: List.generate(
                              _maxLives,
                              (i) => Icon(
                                i < _lives
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: const Color(0xFFFF5252),
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildTimer(),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _miniButton(
                    Icons.auto_awesome,
                    skillLabel,
                    (_skillCharges <= 0 ||
                            widget.avatar.skillType == SkillType.bonusCoins)
                        ? null
                        : _activateAvatarSkill,
                    color: widget.avatar.primaryColor,
                  ),
                  _miniButton(
                    Icons.hourglass_bottom,
                    '+10 dtk (${_inv.extraTime})',
                    _useTimeItem,
                  ),
                  _miniButton(
                    Icons.skip_next,
                    'Lewati (${_inv.skip})',
                    _useSkip,
                  ),
                  if (_rules.oxygenSeconds > 0)
                    _miniButton(
                      Icons.bubble_chart,
                      'Gelembung O₂ ($_oxygenLeft)',
                      _oxygenLeft > 0 ? _useOxygen : null,
                      color: _rules.ruleColor,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_rules.ruleText.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _rules.ruleColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _rules.ruleColor, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _rules.ruleTitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _rules.ruleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _rules.ruleText,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.darkBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (widget.stage.isBoss) ...[
                Text(
                  '👹 ${widget.stage.bossName}  •  Serangan ${_qIndex + 1}/${_questions.length}',
                  textAlign: TextAlign.center,
                  style: AppTheme.titleStyle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: 1 - _qIndex / _questions.length,
                    minHeight: 12,
                    color: AppColors.red,
                    backgroundColor: Colors.brown.shade200,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (!widget.stage.isBoss && _questions.length > 1) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'SOAL ${_qIndex + 1} / ${_questions.length}',
                      style: AppTheme.titleStyle.copyWith(
                        fontSize: 13,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(width: 10),
                    for (var i = 0; i < _questions.length; i++)
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _qIndex
                              ? AppColors.green
                              : (i == _qIndex
                                    ? AppColors.gold
                                    : Colors.transparent),
                          border: Border.all(
                            color: AppColors.brown,
                            width: 1.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              // Kartu soal
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  image: parchmentTexture,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF6D4C41), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '“${widget.stage.npc}”',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.brown,
                      ),
                    ),
                    const Divider(height: 20),
                    Text(
                      widget.stage.subtitle.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                        color: AppColors.orange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _q.question,
                      style: const TextStyle(
                        fontSize: 15.5,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              if (!_showHint)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _buyHint,
                    icon: const Icon(
                      Icons.lightbulb_outline,
                      color: Color(0xFFEF6C00),
                    ),
                    label: Text(
                      _inv.hint > 0
                          ? 'Petunjuk (punya ${_inv.hint})'
                          : 'Petunjuk ($_hintPrice koin)',
                      style: const TextStyle(color: Color(0xFFEF6C00)),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.sand,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.amber),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb, color: Color(0xFFEF6C00)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Petunjuk: ${_q.hint}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                            color: AppColors.midBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),

              AnimatedBuilder(
                animation: _shake,
                builder: (_, child) {
                  final t = _shake.value;
                  final dx = sin(t * pi * 6) * 10 * (1 - t);
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: _buildAnswerArea(),
              ),

              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _freezeLeft > 0 ? null : _submitAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _freezeLeft > 0
                        ? '${_rules.lockIcon} ${_rules.lockWord} ($_freezeLeft)'
                        : 'KIRIM JAWABAN',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
