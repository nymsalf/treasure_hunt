/// Logika inti permainan (dipisah dari UI supaya mudah diuji).

bool isAnswerCorrect(String userAnswer, String correctAnswer) {
  return userAnswer.trim().toLowerCase() == correctAnswer.trim().toLowerCase();
}

/// Bintang 1-3 dari sisa waktu, jumlah salah, dan pemakaian petunjuk.
int calcStars({
  required int secondsLeft,
  required int totalSeconds,
  required int mistakes,
  required int hintsUsed,
}) {
  var stars = 3;
  if (mistakes > 0) stars--;
  if (hintsUsed > 0) stars--;
  if (secondsLeft < totalSeconds * 0.25) stars--;
  return stars.clamp(1, 3);
}

/// Hadiah koin menurut bintang: 1★ = 75%, 2★ = 100%, 3★ = 125%.
int rewardForStars(int baseCoins, int stars) {
  return (baseCoins * (0.5 + 0.25 * stars)).round();
}

/// Koin yang didapat sekarang. Mengulang pos hanya memberi selisih
/// jika bintang membaik, jadi tidak bisa di-farm.
int coinsEarned({
  required int baseCoins,
  required int newStars,
  required int oldStars,
}) {
  final newReward = rewardForStars(baseCoins, newStars);
  final oldReward = oldStars > 0 ? rewardForStars(baseCoins, oldStars) : 0;
  return newReward > oldReward ? newReward - oldReward : 0;
}

// ---------- Level avatar ----------
const int maxAvatarLevel = 5;

int levelForXp(int xp) => (1 + xp ~/ 100).clamp(1, maxAvatarLevel);

int xpForResult({required int stars, required bool isBoss}) =>
    20 + 10 * stars + (isBoss ? 40 : 0);

/// Bonus koin Finbar: 25% di Lv1 sampai 41% di Lv5.
int bonusCoinPercent(int level) => 25 + 4 * (level - 1);

/// Tambahan waktu skill Ruby: 15 dtk di Lv1, +3 tiap level.
int extraTimeSeconds(int level) => 15 + 3 * (level - 1);

/// Jatah pakai skill per pos: 2x, jadi 3x mulai Lv3.
int skillChargesFor(int level) => level >= 3 ? 3 : 2;

/// Jumlah opsi yang dihapus skill Bravestone: 1, jadi 2 mulai Lv3.
int eliminateCountFor(int level) => level >= 3 ? 2 : 1;

/// Skor papan skor lokal.
int scoreFor({required int stars, required int secondsLeft}) =>
    stars * 100 + secondsLeft * 2;
