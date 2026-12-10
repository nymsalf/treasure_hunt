import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/game_data.dart';
import '../models/avatar_model.dart';
import '../models/stage_model.dart';

class Inventory {
  int extraTime;
  int hint;
  int skip;
  Inventory({this.extraTime = 0, this.hint = 0, this.skip = 0});
}

class GameStats {
  int correct;
  int wrong;
  int seconds;
  Map<String, int> plays;
  GameStats({this.correct = 0, this.wrong = 0, this.seconds = 0, Map<String, int>? plays})
      : plays = plays ?? {};

  double get accuracy =>
      (correct + wrong) == 0 ? 0 : correct / (correct + wrong);

  String? get favoriteStageKey {
    String? best;
    var n = 0;
    plays.forEach((k, v) {
      if (v > n) {
        n = v;
        best = k;
      }
    });
    return best;
  }

  Map<String, dynamic> toJson() =>
      {'correct': correct, 'wrong': wrong, 'seconds': seconds, 'plays': plays};

  factory GameStats.fromJson(Map<String, dynamic> j) => GameStats(
        correct: (j['correct'] as num?)?.toInt() ?? 0,
        wrong: (j['wrong'] as num?)?.toInt() ?? 0,
        seconds: (j['seconds'] as num?)?.toInt() ?? 0,
        plays: ((j['plays'] as Map?) ?? {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
      );
}

class ScoreEntry {
  final String name;
  final String label;
  final int score;
  final String date;
  const ScoreEntry(this.name, this.label, this.score, this.date);
}

class StorageService {
  static const String _keyOwned = 'owned_avatars';
  static const String _keyXp = 'avatar_xp';
  static const String _keyStats = 'game_stats';
  static const String _keyAch = 'achievements';
  static const String _keyBoard = 'leaderboard';
  static const String _keyDaily = 'daily_done';
  static const String _keyMusic = 'music_on';

  static const String _keyStars = 'stage_stars';
  static const String _keyInvTime = 'inv_time';
  static const String _keyInvHint = 'inv_hint';
  static const String _keyInvSkip = 'inv_skip';
  static const String _keyFx = 'fx_on';
  static const String _keyPlayerName = 'player_name';
  static const String _keyAvatarId = 'avatar_id';
  static const String _keyCoins = 'player_coins';
  static const String _keyUnlockedIds = 'unlocked_ids';
  static const String _keyCompletedIds = 'completed_ids';

  static Future<bool> hasPlayerProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyPlayerName) && prefs.containsKey(_keyAvatarId);
  }

  static Future<void> saveProfile(String name, String avatarId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPlayerName, name);
    await prefs.setString(_keyAvatarId, avatarId);
    final owned = prefs.getStringList(_keyOwned) ?? [];
    if (!owned.contains(avatarId)) {
      owned.add(avatarId);
      await prefs.setStringList(_keyOwned, owned);
    }
    if (!prefs.containsKey(_keyCoins)) {
      await prefs.setInt(_keyCoins, 0);
    }
    if (!prefs.containsKey(_keyUnlockedIds)) {
      await prefs.setStringList(_keyUnlockedIds, ['1']);
    }
    if (!prefs.containsKey(_keyCompletedIds)) {
      await prefs.setStringList(_keyCompletedIds, []);
    }
  }

  static Future<
      ({
        String name,
        AvatarModel avatar,
        int coins,
        List<StageModel> stages,
        Inventory inventory,
        List<String> owned,
        Map<String, int> xp
      })> loadGameState() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_keyPlayerName) ?? 'Penjelajah';
    final avatarId = prefs.getString(_keyAvatarId) ?? 'bravestone';
    final coins = prefs.getInt(_keyCoins) ?? 0;
    final unlockedIds = prefs.getStringList(_keyUnlockedIds) ?? ['1'];
    final completedIds = prefs.getStringList(_keyCompletedIds) ?? [];

    final avatar = GameData.avatars.firstWhere(
      (a) => a.id == avatarId,
      orElse: () => GameData.avatars.first,
    );

    final stages = GameData.getInitialStages();
    for (var s in stages) {
      s.isUnlocked = unlockedIds.contains(s.id.toString());
      s.isCompleted = completedIds.contains(s.id.toString());
    }

    // Buka pos yang seharusnya terbuka dari pos yang sudah selesai (juga untuk save lama).
    for (final done in stages.where((x) => x.isCompleted)) {
      for (final nx in stages) {
        if (nx.unlockedBy.contains(done.id)) nx.isUnlocked = true;
      }
    }

    final starEntries = prefs.getStringList(_keyStars) ?? [];
    for (final e in starEntries) {
      final parts = e.split(':');
      if (parts.length != 2) continue;
      final id = int.tryParse(parts[0]);
      final st = int.tryParse(parts[1]) ?? 0;
      for (final s in stages) {
        if (s.id == id) s.stars = st;
      }
    }

    final inventory = Inventory(
      extraTime: prefs.getInt(_keyInvTime) ?? 0,
      hint: prefs.getInt(_keyInvHint) ?? 0,
      skip: prefs.getInt(_keyInvSkip) ?? 0,
    );

    return (
      name: name,
      avatar: avatar,
      coins: coins,
      stages: stages,
      inventory: inventory,
      owned: prefs.getStringList(_keyOwned) ??
          GameData.avatars.map((a) => a.id).toList(),
      xp: _parseXp(prefs.getStringList(_keyXp) ?? []),
    );
  }

  static Future<void> completeStage({
    required int stageId,
    required int totalCoins,
    required List<StageModel> allStages,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCoins, totalCoins);

    final unlockedIds = allStages
        .where((s) => s.isUnlocked)
        .map((s) => s.id.toString())
        .toList();
    final completedIds = allStages
        .where((s) => s.isCompleted)
        .map((s) => s.id.toString())
        .toList();

    await prefs.setStringList(_keyUnlockedIds, unlockedIds);
    await prefs.setStringList(_keyCompletedIds, completedIds);
    await prefs.setStringList(
      _keyStars,
      allStages.where((s) => s.stars > 0).map((s) => '${s.id}:${s.stars}').toList(),
    );
  }

  static Future<int> getCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCoins) ?? 0;
  }

  static Future<void> setCoins(int coins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCoins, coins < 0 ? 0 : coins);
  }

  static Future<void> saveInventory(Inventory inv) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyInvTime, inv.extraTime);
    await prefs.setInt(_keyInvHint, inv.hint);
    await prefs.setInt(_keyInvSkip, inv.skip);
  }

  static Future<bool> getFxOn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyFx) ?? true;
  }

  static Future<void> setFxOn(bool on) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFx, on);
  }

  static Future<void> resetAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ---------- XP, avatar ----------
  static Map<String, int> _parseXp(List<String> raw) {
    final m = <String, int>{};
    for (final e in raw) {
      final p = e.split(':');
      if (p.length == 2) m[p[0]] = int.tryParse(p[1]) ?? 0;
    }
    return m;
  }

  static Future<void> addOwnedAvatar(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final owned = prefs.getStringList(_keyOwned) ??
        GameData.avatars.map((a) => a.id).toList();
    if (!owned.contains(id)) owned.add(id);
    await prefs.setStringList(_keyOwned, owned);
  }

  // ---------- Musik ----------
  static Future<bool> getMusicOn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyMusic) ?? true;
  }

  static Future<void> setMusicOn(bool on) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMusic, on);
  }

  // ---------- Statistik, pencapaian, skor ----------
  static String todayKey() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static Future<GameStats> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyStats);
    if (raw == null) return GameStats();
    try {
      return GameStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return GameStats();
    }
  }

  static Future<Set<String>> loadAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_keyAch) ?? []).toSet();
  }

  /// Menyimpan pencapaian baru, mengembalikan id yang benar-benar baru.
  static Future<List<String>> unlockAchievements(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final have = (prefs.getStringList(_keyAch) ?? []).toSet();
    final fresh = ids.toSet().difference(have).toList();
    if (fresh.isNotEmpty) {
      await prefs.setStringList(_keyAch, {...have, ...fresh}.toList());
    }
    return fresh;
  }

  static Future<List<ScoreEntry>> loadLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final out = <ScoreEntry>[];
    for (final e in prefs.getStringList(_keyBoard) ?? []) {
      final p = e.split('|');
      if (p.length < 4) continue;
      out.add(ScoreEntry(p[0], p[1], int.tryParse(p[2]) ?? 0, p[3]));
    }
    out.sort((a, b) => b.score.compareTo(a.score));
    return out.take(10).toList();
  }

  /// Dipanggil setiap pos/tantangan selesai: statistik, XP, papan skor, pencapaian.
  static Future<({List<String> newAchievements, int newXp})> recordResult({
    required String avatarId,
    required int xpGain,
    required String stageKey,
    required String label,
    required int elapsed,
    required int mistakes,
    required int score,
    required List<String> candidateAchievements,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final stats = await loadStats();
    stats.correct += 1;
    stats.wrong += mistakes;
    stats.seconds += elapsed;
    stats.plays[stageKey] = (stats.plays[stageKey] ?? 0) + 1;
    await prefs.setString(_keyStats, jsonEncode(stats.toJson()));

    final xp = _parseXp(prefs.getStringList(_keyXp) ?? []);
    xp[avatarId] = (xp[avatarId] ?? 0) + xpGain;
    await prefs.setStringList(
        _keyXp, xp.entries.map((e) => '${e.key}:${e.value}').toList());

    final name = prefs.getString(_keyPlayerName) ?? 'Penjelajah';
    final board = prefs.getStringList(_keyBoard) ?? [];
    board.add('${name.replaceAll('|', '')}|$label|$score|${todayKey()}');
    await prefs.setStringList(_keyBoard, board);

    final fresh = await unlockAchievements(candidateAchievements);
    return (newAchievements: fresh, newXp: xp[avatarId] ?? 0);
  }

  // ---------- Tantangan harian ----------
  static Future<bool> isDailyDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDaily) == todayKey();
  }

  static Future<void> markDailyDone(int totalCoins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCoins, totalCoins);
    await prefs.setString(_keyDaily, todayKey());
  }
}
