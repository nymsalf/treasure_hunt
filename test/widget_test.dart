import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treasure_hunt/data/game_data.dart';
import 'package:treasure_hunt/logic/achievements.dart';
import 'package:treasure_hunt/logic/scoring.dart';
import 'package:treasure_hunt/main.dart';
import 'package:treasure_hunt/models/stage_model.dart';
import 'package:treasure_hunt/services/audio_service.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    AudioService.disabled = true;
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const JumanjiTreasureApp());
    expect(find.text('JUMANJI'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
  });

  group('scoring', () {
    test('jawaban dibandingkan tanpa peduli huruf besar/kecil & spasi', () {
      expect(isAnswerCorrect('  peta ', 'Peta'), isTrue);
      expect(isAnswerCorrect('Cermin', 'Peta'), isFalse);
    });

    test('bintang berkurang karena salah, petunjuk, dan waktu mepet', () {
      expect(calcStars(secondsLeft: 40, totalSeconds: 45, mistakes: 0, hintsUsed: 0), 3);
      expect(calcStars(secondsLeft: 40, totalSeconds: 45, mistakes: 1, hintsUsed: 0), 2);
      expect(calcStars(secondsLeft: 5, totalSeconds: 45, mistakes: 1, hintsUsed: 1), 1);
    });

    test('mengulang pos hanya memberi selisih koin', () {
      expect(coinsEarned(baseCoins: 100, newStars: 3, oldStars: 0), 125);
      expect(coinsEarned(baseCoins: 100, newStars: 3, oldStars: 2), 25);
      expect(coinsEarned(baseCoins: 100, newStars: 1, oldStars: 3), 0);
    });

    test('level avatar naik tiap 100 XP sampai maksimal', () {
      expect(levelForXp(0), 1);
      expect(levelForXp(99), 1);
      expect(levelForXp(100), 2);
      expect(levelForXp(9999), maxAvatarLevel);
      expect(bonusCoinPercent(1), 25);
      expect(bonusCoinPercent(5), 41);
      expect(skillChargesFor(3), 3);
    });
  });

  group('achievements', () {
    test('syarat pencapaian terpenuhi', () {
      final ids = candidateAchievements(
        completedCount: 1,
        threeStarCount: 0,
        totalCoins: 50,
        isBoss: false,
        isFinal: false,
        mistakes: 0,
        hints: 0,
        elapsed: 8,
        skipped: false,
        daily: false,
      );
      expect(ids, containsAll(['first_clear', 'no_hint', 'speed']));
      expect(ids.contains('rich'), isFalse);
    });
  });

  group('data game', () {
    final stages = GameData.getInitialStages();
    final ids = stages.map((s) => s.id).toSet();

    test('id pos unik dan syarat buka merujuk pos yang ada', () {
      expect(ids.length, stages.length);
      for (final s in stages) {
        for (final p in s.unlockedBy) {
          expect(ids.contains(p), isTrue, reason: 'pos ${s.id} merujuk $p');
        }
      }
    });

    test('setiap soal punya jawaban yang valid', () {
      for (final s in stages) {
        expect(s.pool, isNotEmpty);
        for (final q in s.pool) {
          if (q.type == QuestionType.multipleChoice) {
            expect(q.options.contains(q.correctAnswer), isTrue,
                reason: q.question);
          }
          if (q.type == QuestionType.dial) {
            expect(RegExp(r'^\d{3}$').hasMatch(q.correctAnswer), isTrue);
          }
        }
      }
    });

    test('ada tepat satu bos akhir dan bos punya >= 3 soal', () {
      expect(stages.where((s) => s.isFinal).length, 1);
      for (final s in stages.where((s) => s.isBoss)) {
        expect(s.pool.length, greaterThanOrEqualTo(3));
      }
    });

    test('pos biasa dimainkan dengan 3 soal dan ada Dunia 5 dengan bos akhir', () {
      for (final s in stages.where((s) => !s.isBoss)) {
        expect(GameData.regularSet(s).length, 3, reason: 'pos ${s.id}');
      }
      expect(stages.where((s) => s.world == 5).length, greaterThanOrEqualTo(6));
      final last = stages.firstWhere((s) => s.isFinal);
      expect(last.world, 5);
      expect(last.pool.length, greaterThanOrEqualTo(5));
    });
  });
}
