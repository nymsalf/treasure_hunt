class Achievement {
  final String id;
  final String title;
  final String desc;
  final int iconCode; // codePoint Icons (material)
  const Achievement(this.id, this.title, this.desc, this.iconCode);
}

// codePoint ikon Material (dipetakan di layar pencapaian)
const List<Achievement> allAchievements = [
  Achievement('first_clear', 'Langkah Pertama', 'Selesaikan pos pertamamu.', 0),
  Achievement(
    'no_hint',
    'Tanpa Petunjuk',
    'Selesaikan pos tanpa petunjuk dan tanpa salah.',
    1,
  ),
  Achievement('speed', 'Kilat 10 Detik', 'Selesaikan pos dalam 10 detik.', 2),
  Achievement(
    'three_star',
    'Bintang Tiga',
    'Raih 3 bintang di 3 pos berbeda.',
    3,
  ),
  Achievement('rich', 'Kantong Penuh', 'Kumpulkan 1000 koin.', 4),
  Achievement('boss', 'Pemburu Bos', 'Kalahkan bos pertamamu.', 5),
  Achievement(
    'champion',
    'Juara Jumanji',
    'Kalahkan Penjaga Harta dan temukan harta karun Jumanji.',
    6,
  ),
  Achievement('collector', 'Kolektor', 'Miliki 3 avatar.', 7),
  Achievement('daily', 'Rajin Harian', 'Selesaikan tantangan harian.', 8),
];

Achievement? achievementById(String id) {
  for (final a in allAchievements) {
    if (a.id == id) return a;
  }
  return null;
}

/// Pencapaian yang memenuhi syarat setelah satu pos/tantangan selesai.
/// (Yang sudah dimiliki disaring oleh penyimpanan.)
List<String> candidateAchievements({
  required int completedCount,
  required int threeStarCount,
  required int totalCoins,
  required bool isBoss,
  required bool isFinal,
  required int mistakes,
  required int hints,
  required int elapsed,
  required bool skipped,
  required bool daily,
}) {
  final out = <String>[];
  if (!daily && completedCount >= 1) out.add('first_clear');
  if (!skipped && mistakes == 0 && hints == 0) out.add('no_hint');
  if (!skipped && elapsed <= 10) out.add('speed');
  if (threeStarCount >= 3) out.add('three_star');
  if (totalCoins >= 1000) out.add('rich');
  if (isBoss && !isFinal) out.add('boss');
  if (isFinal) out.add('champion');
  if (daily) out.add('daily');
  return out;
}
