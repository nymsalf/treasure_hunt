import 'package:flutter/material.dart';
import '../data/game_data.dart';
import '../logic/achievements.dart';
import '../logic/scoring.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  static const _icons = [
    Icons.flag,
    Icons.visibility_off,
    Icons.bolt,
    Icons.star,
    Icons.savings,
    Icons.shield,
    Icons.emoji_events,
    Icons.groups,
    Icons.event_available,
  ];

  bool _loading = true;
  Set<String> _unlocked = {};
  GameStats _stats = GameStats();
  List<ScoreEntry> _board = [];
  int _stars = 0;
  int _done = 0;
  int _total = 0;
  Map<String, int> _xp = {};
  String _favorite = '-';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await StorageService.loadGameState();
    final stats = await StorageService.loadStats();
    final ach = await StorageService.loadAchievements();
    final board = await StorageService.loadLeaderboard();
    var fav = '-';
    final key = stats.favoriteStageKey;
    if (key == 'daily') {
      fav = 'Tantangan Harian';
    } else if (key != null) {
      for (final s in data.stages) {
        if (s.id.toString() == key) fav = s.title;
      }
    }
    if (!mounted) return;
    setState(() {
      _unlocked = ach;
      _stats = stats;
      _board = board;
      _stars = data.stages.fold(0, (a, s) => a + s.stars);
      _done = data.stages.where((s) => s.isCompleted).length;
      _total = data.stages.length;
      _xp = data.xp;
      _favorite = fav;
      _loading = false;
    });
  }

  String _fmt(int sec) =>
      '${sec ~/ 60} mnt ${(sec % 60).toString().padLeft(2, '0')} dtk';

  Widget _statRow(IconData icon, String label, String value) => Card(
        color: AppColors.paper,
        child: ListTile(
          leading: Icon(icon, color: AppColors.orange),
          title: Text(label),
          trailing: Text(value,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('PENCAPAIAN'),
          bottom: const TabBar(
            labelColor: AppColors.gold,
            unselectedLabelColor: AppColors.sand,
            indicatorColor: AppColors.gold,
            tabs: [
              Tab(text: 'Badge'),
              Tab(text: 'Statistik'),
              Tab(text: 'Skor'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [
                ListView(
                  padding: const EdgeInsets.all(12),
                  children: allAchievements.map((a) {
                    final on = _unlocked.contains(a.id);
                    return Card(
                      color: on ? AppColors.paper : Colors.grey.shade300,
                      child: ListTile(
                        leading: Icon(_icons[a.iconCode],
                            size: 32,
                            color: on ? AppColors.amber : Colors.grey),
                        title: Text(a.title,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(a.desc),
                        trailing: Icon(on ? Icons.check_circle : Icons.lock,
                            color: on ? AppColors.green : Colors.grey),
                      ),
                    );
                  }).toList(),
                ),
                ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    _statRow(Icons.percent, 'Akurasi',
                        '${(_stats.accuracy * 100).round()}%'),
                    _statRow(Icons.timer, 'Total waktu main', _fmt(_stats.seconds)),
                    _statRow(Icons.favorite, 'Pos favorit', _favorite),
                    _statRow(Icons.check, 'Pos selesai', '$_done / $_total'),
                    _statRow(Icons.star, 'Total bintang', '$_stars'),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
                      child: Text('Level Avatar',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    ...GameData.avatars.map((a) {
                      final xp = _xp[a.id] ?? 0;
                      final lv = levelForXp(xp);
                      return _statRow(Icons.person, a.name,
                          lv >= maxAvatarLevel ? 'Lv $lv (MAX)' : 'Lv $lv • $xp XP');
                    }),
                  ],
                ),
                _board.isEmpty
                    ? const Center(child: Text('Belum ada skor. Selesaikan sebuah pos!'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _board.length,
                        itemBuilder: (_, i) {
                          final e = _board[i];
                          return Card(
                            color: AppColors.paper,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: i == 0
                                    ? AppColors.amber
                                    : AppColors.brown,
                                foregroundColor: Colors.white,
                                child: Text('${i + 1}'),
                              ),
                              title: Text('${e.name} • ${e.label}'),
                              subtitle: Text(e.date),
                              trailing: Text('${e.score}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          );
                        },
                      ),
              ]),
      ),
    );
  }
}
