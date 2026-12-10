import 'package:flutter/material.dart';

/// Info & aturan khusus tiap dunia.
/// Dunia 1 dan 2 memakai aturan standar (semua nilai bonus = 0).
class WorldInfo {
  final int id;
  final String name;
  final String chipLabel;
  final String unlockHint;

  /// Banner aturan di layar permainan (kosong = tidak ditampilkan).
  final String ruleTitle;
  final String ruleText;
  final Color ruleColor;
  final Color timerColor;

  /// Pengurangan waktu tiap jawaban salah (detik).
  final int wrongPenalty;

  /// Setelah salah, tombol KIRIM terkunci selama N detik (0 = tidak ada).
  final int freezeSeconds;

  /// Di bos: tiap jawaban benar (selain yang terakhir) menambah N detik.
  final int bossBonusSeconds;

  /// Tombol "Gelembung O2": tambah N detik, sebanyak [oxygenCharges] kali per pos.
  final int oxygenSeconds;
  final int oxygenCharges;

  /// Ikon & kata untuk efek kunci tombol KIRIM setelah salah (Es: ❄ MEMBEKU).
  final String lockIcon;
  final String lockWord;

  const WorldInfo({
    required this.id,
    required this.name,
    required this.chipLabel,
    required this.unlockHint,
    this.ruleTitle = '',
    this.ruleText = '',
    this.ruleColor = const Color(0xFF5D4037),
    this.timerColor = const Color(0xFFFFD54F),
    this.wrongPenalty = 5,
    this.freezeSeconds = 0,
    this.bossBonusSeconds = 0,
    this.oxygenSeconds = 0,
    this.oxygenCharges = 0,
    this.lockIcon = '❄',
    this.lockWord = 'MEMBEKU',
  });
}

const List<WorldInfo> allWorlds = [
  WorldInfo(id: 1, name: 'Hutan', chipLabel: 'Dunia 1: Hutan', unlockHint: ''),
  WorldInfo(
    id: 2,
    name: 'Gurun',
    chipLabel: 'Dunia 2: Gurun',
    unlockHint: 'Kalahkan Van Pelt (Pos 8) untuk membuka Dunia 2!',
  ),
  WorldInfo(
    id: 3,
    name: 'Gunung Es',
    chipLabel: 'Dunia 3: Es',
    unlockHint: 'Kalahkan Hutan yang Hidup (Pos G4) untuk membuka Dunia 3!',
    ruleTitle: '❄ ATURAN ES: MEMBEKU',
    ruleText: 'Jawaban salah membekukan tombol KIRIM selama 3 detik. Di bos, tiap jawaban benar mencairkan es (+8 detik).',
    ruleColor: Color(0xFF0277BD),
    timerColor: Color(0xFF81D4FA),
    freezeSeconds: 3,
    bossBonusSeconds: 8,
  ),
  WorldInfo(
    id: 4,
    name: 'Dasar Laut',
    chipLabel: 'Dunia 4: Laut',
    unlockHint: 'Kalahkan Raksasa Es (Pos E4) untuk membuka Dunia 4!',
    ruleTitle: '🫧 ATURAN LAUT: OKSIGEN',
    ruleText: 'Waktu adalah oksigenmu. Salah jawab memotong 8 detik (tekanan air). Pakai Gelembung O₂ untuk mengisi ulang.',
    ruleColor: Color(0xFF00695C),
    timerColor: Color(0xFF4DD0E1),
    wrongPenalty: 8,
    oxygenSeconds: 12,
    oxygenCharges: 1,
  ),
  WorldInfo(
    id: 5,
    name: 'Kuil Harta',
    chipLabel: 'Dunia 5: Kuil',
    unlockHint:
        'Kalahkan Kraken (Pos L4) untuk membuka Dunia 5, Kuil Harta Karun!',
    ruleTitle: '🗿 ATURAN KUIL: JEBAKAN',
    ruleText: 'Lantai kuil penuh jebakan. Salah jawab memotong 10 detik dan mengunci tombol KIRIM 2 detik. Di bos, tiap jawaban benar menambah +10 detik.',
    ruleColor: Color(0xFF8D6E00),
    timerColor: Color(0xFFFFCA28),
    wrongPenalty: 10,
    freezeSeconds: 2,
    bossBonusSeconds: 10,
    lockIcon: '🗿',
    lockWord: 'TERJEBAK',
  ),
];

WorldInfo worldInfoFor(int id) =>
    allWorlds.firstWhere((w) => w.id == id, orElse: () => allWorlds.first);
