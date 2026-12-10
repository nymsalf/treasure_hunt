import 'dart:math';

enum QuestionType { multipleChoice, logicInput, scramble, dial }

class QuestionModel {
  final QuestionType type;
  final String question;
  final String hint;
  final List<String> options;
  final String correctAnswer;

  const QuestionModel({
    required this.type,
    required this.question,
    required this.hint,
    required this.correctAnswer,
    this.options = const [],
  });
}

class StageModel {
  final int id;
  final String title;
  final String subtitle;
  final double mapX;
  final double mapY;
  final String npc;
  final List<QuestionModel> pool;
  final int rewardCoins;
  final int requiredStars;
  final int world;
  final String label;
  final List<int> unlockedBy;
  final bool isBoss;
  final bool isFinal;
  final String bossName;
  final int timeLimit;
  final String icon;
  final String epilog;
  bool isUnlocked;
  bool isCompleted;
  int stars;

  StageModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.mapX,
    required this.mapY,
    required this.npc,
    required this.pool,
    required this.rewardCoins,
    this.requiredStars = 0,
    this.world = 1,
    this.label = '',
    this.unlockedBy = const [],
    this.isBoss = false,
    this.isFinal = false,
    this.bossName = '',
    this.timeLimit = 45,
    this.icon = 'tree',
    this.epilog = '',
    this.isUnlocked = false,
    this.isCompleted = false,
    this.stars = 0,
  });

  String get iconAsset => 'assets/images/icon_$icon.png';

  /// Soal diacak tiap kali pos dimainkan.
  QuestionModel pickQuestion([Random? rng]) =>
      pool[(rng ?? Random()).nextInt(pool.length)];
}
